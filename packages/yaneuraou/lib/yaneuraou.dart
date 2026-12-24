import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _channel = MethodChannel('org.lishogi/yaneuraou');

/// The network in `assets/eval`. The name changes with it, as it names the directory it is copied to.
const _network = 'tsuyouraou-11-mini';

const _networkFiles = ['nn.bin', 'progress.bin'];

/// Whether there is an engine for this device: it is only built for 64-bit Android.
bool get isYaneuraOuSupported => switch (Abi.current()) {
  Abi.androidArm64 || Abi.androidX64 => true,
  _ => false,
};

class const YaneuraOuInstallation({
  required final String executable,

  /// The directory of its network, for the option `EvalDir`.
  required final String evalDirectory,
});

/// Finds the engine, and copies its network out of the assets the first time: the engine only reads
/// files.
///
/// Throws if either is not possible.
Future<YaneuraOuInstallation> installYaneuraOu() async {
  final executable = await _channel.invokeMethod<String>('executablePath');
  if (executable == null) throw StateError('YaneuraOu is not installed with the app');

  final root = Directory(p.join((await getApplicationSupportDirectory()).path, 'yaneuraou'));
  final directory = Directory(p.join(root.path, _network));
  if (!directory.existsSync()) {
    // The directory only gets its name once it is complete.
    if (root.existsSync()) await root.delete(recursive: true);
    final partial = Directory('${directory.path}.partial');
    await partial.create(recursive: true);
    for (final name in _networkFiles) {
      final key = 'packages/yaneuraou/assets/eval/$name';
      final data = await rootBundle.load(key);
      await File(p.join(partial.path, name)).writeAsBytes(Uint8List.sublistView(data));
    }
    await partial.rename(directory.path);
  }

  return YaneuraOuInstallation(executable: executable, evalDirectory: directory.path);
}
