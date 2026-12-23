import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';

import '../network/fake_websocket_channel.dart';
import '../test_container.dart';

const _source = ServerAnalysisSource.game(gameId: GameId('H9fIRZUk'));

const _studySource = ServerAnalysisSource.studyChapter(
  studyId: StudyId('study123'),
  chapterId: StudyChapterId('chapter1'),
);

final _studySocketUri = Uri(path: '/study/study123/socket/v6');

/// The progress of the analysis of a chapter, in which 7g7f 3c3d was played.
String _studyProgress({required String chapterId, required bool done}) =>
    '''
{"t": "analysisProgress", "d": {
  "ch": "$chapterId",
  "analysis": {"id": "$chapterId", "sente": {"inaccuracy": 0, "mistake": 0, "blunder": 0, "acpl": 3},
    "gote": {"inaccuracy": 0, "mistake": 0, "blunder": 0, "acpl": 3}},
  "tree": {"ply": 0, "sfen": "lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1",
    "children": [{"ply": 1, "usi": "7g7f", "sfen": "", "children": [
      {"ply": 2, "usi": "3c3d", "sfen": "", "children": []}]}]},
  "serverEval": {"done": $done, "path": ""}
}}''';

/// A [ServerAnalysisService] whose analysis request is answered with [statusCode] and [body].
///
/// [Analyse.requestAnalysis] forwards the analyser's error string verbatim, so a refusal body is
/// plain text rather than JSON.
Future<ServerAnalysisService> _makeService(int statusCode, String body) async {
  final container = await lichessClientContainer(
    MockClient((request) async {
      if (request.url.path == '/H9fIRZUk/request-analysis') {
        return http.Response(body, statusCode);
      }
      return http.Response('', 404);
    }),
  );
  final ServerAnalysisService service = container.read(serverAnalysisServiceProvider);
  return service;
}

void main() {
  group('ServerAnalysisService.requestAnalysis', () {
    test('starts listening when the server accepts the request', () async {
      final service = await _makeService(204, '');

      await service.requestAnalysis(_source);

      expect(service.currentAnalysis.value, _source);
    });

    test('keeps listening when the game is already analysed', () async {
      final service = await _makeService(409, 'This game is already analysed');

      await service.requestAnalysis(_source);

      expect(service.currentAnalysis.value, _source);
    });
    test('keeps listening for ten minutes, then stops if analysis is incomplete', () {
      fakeAsync((async) {
        late ServerAnalysisService service;
        _makeService(204, '').then((s) {
          service = s;
          s.requestAnalysis(_source);
        });
        async.flushMicrotasks();
        expect(service.currentAnalysis.value, _source);

        async.elapse(const Duration(minutes: 9, seconds: 59));
        expect(service.currentAnalysis.value, _source);

        async.elapse(const Duration(seconds: 1));
        async.flushMicrotasks();
        expect(service.currentAnalysis.value, isNull);
      });
    });

    for (final (statusCode, body, error) in const [
      (429, 'You have reached the analysis limit', ServerAnalysisRequestError.limitReached),
      (400, 'This game is not analysable', ServerAnalysisRequestError.notAnalysable),
    ]) {
      test('stops and reports ${error.name} when the server answers $statusCode', () async {
        final service = await _makeService(statusCode, body);

        await expectLater(
          service.requestAnalysis(_source),
          throwsA(
            isA<ServerAnalysisRequestException>()
                .having((e) => e.error, 'error', error)
                .having((e) => e.message, 'message', endsWith(body)),
          ),
        );
        expect(service.currentAnalysis.value, isNull);
      });
    }

    for (final (description, statusCode, body) in const [
      ('a server error', 500, 'Something went wrong'),
      ('a missing game', 404, ''),
    ]) {
      test('stops and rethrows the ServerException on $description', () async {
        final service = await _makeService(statusCode, body);

        await expectLater(
          service.requestAnalysis(_source),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', statusCode)),
        );
        expect(service.currentAnalysis.value, isNull);
      });
    }
  });

  group('ServerAnalysisService.requestAnalysis of a chapter', () {
    const socketLag = Duration(milliseconds: 20);

    test('goes on until the server says it is done, whatever the other chapters', () async {
      final service = await _makeService(204, '');
      await service.requestAnalysis(_studySource);
      await Future<void>.delayed(socketLag);
      expect(service.currentAnalysis.value, _studySource);

      sendServerSocketMessages(_studySocketUri, [
        _studyProgress(chapterId: 'chapter2', done: true),
      ]);
      await Future<void>.delayed(socketLag);
      expect(service.lastAnalysisEvent.value, isNull);
      expect(service.currentAnalysis.value, _studySource);

      sendServerSocketMessages(_studySocketUri, [
        _studyProgress(chapterId: 'chapter1', done: false),
      ]);
      await Future<void>.delayed(socketLag);
      expect(service.lastAnalysisEvent.value?.$2.isAnalysisComplete, isFalse);
      expect(service.currentAnalysis.value, _studySource);

      // Some moves have no eval, like those added since the request.
      sendServerSocketMessages(_studySocketUri, [
        _studyProgress(chapterId: 'chapter1', done: true),
      ]);
      await Future<void>.delayed(socketLag);
      expect(service.lastAnalysisEvent.value?.$2.isAnalysisComplete, isTrue);
      expect(service.currentAnalysis.value, isNull);
    });

    test('stops with an error when the server declines it', () async {
      final container = await makeContainer();
      final service = container.read(serverAnalysisServiceProvider);
      final errors = <UiEvent>[];
      final subscription = container.read(uiEventBusProvider).stream.listen(errors.add);
      addTearDown(subscription.cancel);

      await service.requestAnalysis(_studySource);
      await Future<void>.delayed(socketLag);
      sendServerSocketMessages(_studySocketUri, [
        '{"t": "serverEvalDeclined", "d": {"chapterId": "chapter1"}}',
      ]);
      await Future<void>.delayed(socketLag);
      expect(service.currentAnalysis.value, isNull);
      expect(errors, [isA<ShowErrorEvent>()]);
    });
  });

  test('The time limit of an analysis does not stop the one requested after it', () {
    fakeAsync((async) {
      late ServerAnalysisService service;
      _makeService(204, '').then((s) {
        service = s;
        s.requestAnalysis(_source);
      });
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 5));
      service.requestAnalysis(_studySource);
      async.elapse(const Duration(minutes: 6));
      expect(service.currentAnalysis.value, _studySource);
    });
  });
}
