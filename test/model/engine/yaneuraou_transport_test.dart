import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/yaneuraou_transport.dart';

/// An engine that repeats what it reads, after its process id.
///
/// [onReady] is what it does on `isready`, [onQuit] what it does on `quit`.
String _script({String onReady = 'echo readyok', String onQuit = 'exit 0'}) =>
    '''
echo "pid \$\$"
while read -r line; do
  echo "got \$line"
  case "\$line" in
    usi) echo usiok ;;
    isready) $onReady ;;
    crash) echo "Error! no network" >&2; exit 3 ;;
    quit) $onQuit ;;
  esac
done
''';

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('yaneuraou'));
  tearDown(() => directory.deleteSync(recursive: true));

  Future<YaneuraOuTransport> start(String script) =>
      YaneuraOuTransport.start('/bin/sh', evalDirectory: directory.path, arguments: ['-c', script]);

  int pidOf(List<String> lines) => int.parse(lines.first.split(' ').last);

  bool isRunning(int pid) => Directory('/proc/$pid').existsSync();

  test('is ready once it has its options, before the network is read', () async {
    final transport = await start(_script());
    final lines = <String>[];
    transport.lines.listen(lines.add);
    await pumpEventQueue();

    expect(lines.sublist(1), [
      'got usi',
      'usiok',
      'got setoption name EvalDir value ${directory.path}',
      'got setoption name BookFile value no_book',
      'got setoption name EnteringKingRule value CSARule27H',
      'got setoption name Threads value 1',
      'got setoption name USI_Hash value 16',
      'got isready',
      'readyok',
    ]);
    await transport.dispose();
  });

  test('leaves no process behind, not even a zombie', () async {
    final transport = await start(_script());
    final lines = <String>[];
    transport.lines.listen(lines.add);
    await pumpEventQueue();
    final pid = pidOf(lines);
    expect(isRunning(pid), isTrue);

    await transport.dispose();
    expect(transport.isDead, isTrue);
    expect(await transport.death, isNull);
    expect(isRunning(pid), isFalse);
  });

  test('kills an engine that does not quit', () async {
    final transport = await start(_script(onQuit: 'while :; do sleep 0.1; done'));
    final lines = <String>[];
    transport.lines.listen(lines.add);
    await pumpEventQueue();

    await transport.dispose();
    expect(isRunning(pidOf(lines)), isFalse);
  });

  test('reports an engine that exits by itself, with its last words', () async {
    final transport = await start(_script());
    transport.send('crash');

    final failure = await transport.death;
    expect(failure?.kind, EngineFailureKind.runtime);
    expect(failure?.isUnrecoverable, isFalse);
    expect(failure?.message, allOf(contains('code 3'), contains('Error! no network')));
    transport.send('isready');
    await transport.dispose();
  });

  test('fails to start if the engine exits before it is ready', () async {
    await expectLater(start(_script(onReady: 'exit 1')), throwsStateError);
  });

  test('fails to start if there is no such program', () async {
    await expectLater(
      YaneuraOuTransport.start('${directory.path}/missing', evalDirectory: directory.path),
      throwsA(isA<ProcessException>()),
    );
  });

  test('reads what the engine writes on both outputs, however much it is', () async {
    final transport = await start(
      _script(
        onReady:
            'i=0; while [ \$i -lt 3000 ]; do echo "info string a long enough line of output"; '
            'echo "and another one for the errors of the engine" >&2; i=\$((i+1)); done; echo readyok',
      ),
    );
    await transport.dispose();
  });
}
