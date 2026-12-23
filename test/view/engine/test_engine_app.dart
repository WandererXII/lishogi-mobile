import 'dart:convert';
import 'dart:math' show max;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';

import '../../binding.dart';
import '../../model/engine/fake_engine.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

/// Creates a test app to test engine evaluation.
Future<void> makeEngineTestApp(
  WidgetTester tester, {
  GameId? gameId,

  /// The initial position of the analysed line, if it is not the usual one.
  String? sfen,

  /// The moves of the analysed line, after the initial position.
  String usiMoves = '',
  int numEvalLines = 1,

  /// Whether the computer analysis is allowed (only for analysis screen)
  bool isComputerAnalysisAllowed = true,
  bool isServerAnalysisEnabled = true,
  bool isEngineEnabled = true,
  bool isCloudEvalEnabled = true,
  bool showBestMoveArrow = true,
  bool showEngineLines = false,
  Duration connectionLag = kFakeWebSocketConnectionLag,

  /// Custom engine for tests that need to control when evals are emitted.
  /// Note: If provided, it will be reset to a default [FakeEngine] after the test.
  FakeEngine? engine,
}) async {
  // Ensure the binding is initialized before accessing it
  TestLichessBinding.ensureInitialized();

  if (engine != null) {
    fakeEngine = engine;
    // Reset to default after test to not affect other tests
    addTearDown(() {
      fakeEngine = FakeEngine();
    });
  }

  final app = await makeTestProviderScopeApp(
    tester,
    defaultPreferences: {
      PrefCategory.engineEvaluation.storageKey: jsonEncode(
        EngineEvaluationPrefState.defaults
            .copyWith(numEvalLines: numEvalLines, isEnabled: isEngineEnabled)
            .toJson(),
      ),
      PrefCategory.analysis.storageKey: jsonEncode(
        AnalysisPrefs.defaults
            .copyWith(
              enableServerAnalysis: isServerAnalysisEnabled,
              showBestMoveArrow: showBestMoveArrow,
              showEngineLines: showEngineLines,
            )
            .toJson(),
      ),
    },
    overrides: {
      if (gameId != null)
        lichessClientProvider: lichessClientProvider.overrideWith((ref) {
          final client = MockClient((request) {
            if (request.url.path == '/game/export/$gameId' && gameResponses.containsKey(gameId)) {
              return mockResponse(gameResponses[gameId]!, 200);
            }
            return mockResponse('', 404);
          });

          return LichessClient(client, ref);
        }),
      webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
        (_) => FakeWebSocketChannelFactory(
          (uri) => FakeWebSocketChannel(
            uri,
            connectionLag: connectionLag,
            serverHandlers: {
              if (isCloudEvalEnabled)
                'evalGet': (json) {
                  final data = json['d'] as Map<String, dynamic>;
                  return {
                    't': 'evalHit',
                    'd': {
                      'sfen': data['sfen'],
                      'path': data['path'],
                      'knodes': 119234,
                      'depth': 36,
                      'pvs': [
                        for (var i = 0; i < max(1, numEvalLines); i++)
                          {'moves': '7g7f 3c3d 2g2f 8c8d 2f2e 8d8e', 'cp': 23},
                      ],
                    },
                  };
                },
            },
          ),
        ),
      ),
    },
    home: AnalysisScreen(
      options: gameId != null
          ? AnalysisOptions.archivedGame(orientation: Side.sente, gameId: gameId)
          : AnalysisOptions.line(
              id: const StringId('standalone'),
              orientation: Side.sente,
              usiLine: '${sfen != null ? 'sfen $sfen' : 'startpos'} moves $usiMoves',
              isComputerAnalysisAllowed: isComputerAnalysisAllowed,
              variant: Variant.standard,
            ),
    ),
  );

  await tester.pumpWidget(app);
}

final Map<GameId, String> gameResponses = {
  const GameId('xze7RH66'): analysedGameResponse,
  kResignedGameId: _resignedGameResponse(),
};

/// The game of [analysedGameResponse], in which gote resigns before the mate.
///
/// The engine has something to say of its last position.
const kResignedGameId = GameId('rEs1gned');

String _resignedGameResponse() {
  final game = jsonDecode(analysedGameResponse) as Map<String, dynamic>;
  final moves = (game['moves'] as String).split(' ')..removeLast();
  return jsonEncode({
    ...game,
    'id': kResignedGameId.value,
    'status': 'resign',
    'moves': moves.join(' '),
    for (final key in ['clocks', 'analysis'])
      key: (game[key] as List<dynamic>).take(moves.length).toList(),
  });
}

/// The export of a game that sente wins by mate, with the analysis of the server.
const analysedGameResponse = '''
{"id":"xze7RH66","rated":true,"variant":"standard","perf":"realTime","createdAt":1740763258922,"lastMoveAt":1740763308900,"status":"mate","source":"lobby","players":{"sente":{"user":{"name":"Senkaku","id":"senkaku"},"rating":1921,"ratingDiff":6,"analysis":{"inaccuracy":2,"mistake":2,"blunder":1,"acpl":46}},"gote":{"user":{"name":"Ryuo_fan","id":"ryuo_fan"},"rating":1850,"ratingDiff":-5,"analysis":{"inaccuracy":2,"mistake":4,"blunder":2,"acpl":75}}},"winner":"sente","moves":"7i7h 3a4b 8g8f 7a7b 7h8g 6c6d 2h6h 7c7d 8h7i 4a3b 6h9h 8a7c 8g7f 3c3d 1g1f 2b3c 7i8h 8c8d 3i2h 8b8c 4i3h 4b3a 5g5f 9c9d 4g4f 7b6c 2h1g 2c2d 3g3f 1a1b 2g2f 9d9e 4f4e 6c7b 7f8g 7c6e 1g2h 6e5g+ 3h3g 5g6g 8h7i 3a2b 1i1g 7b8a 1f1e 8c7c 3g2g 6g6f 9h7h 6f5f 6i5h 6a7a 5h6h 8a8b 2i3g 7c6c 7i8h 6c6b 8g9h 3b2c 2h3i 6b3b 7h7i 8b8c 2g2h 9a9d 7i6i 7a6a 2h1h 3b6b 3i4h 7d7e 1g1f 6b6c 1h1i 6c6b 9h8g 8c7d 6h5h 5f5e 8g7h 6b9b 6i6d 9b9a 6d7d 5e6f 7d7c+ 3c5e 7c5c P*5b S*4b","clocks":[60000,60000,59763,59318,58796,58397,57914,58233,57553,58013,56946,57134,56386,56551,55619,56063,54712,55749,54516,55150,54387,54136,53432,53637,52889,52915,52009,52030,51907,51218,51351,50846,50513,49925,50179,49220,49112,49016,48089,48591,47958,48469,47832,47704,47178,47595,46117,46593,45627,45791,45306,44699,44774,43856,44645,43216,44318,42334,43770,41273,43163,40607,42825,40154,42489,39361,42165,38482,41595,37407,41199,36359,41077,35833,40120,34795,39451,33751,38694,33549,38404,32805,37563,31825,37160,31602,36300,31162,35283,30324,34187],"analysis":[{"eval":51},{"eval":51},{"eval":39},{"eval":48},{"eval":35},{"eval":32},{"eval":43},{"eval":33},{"eval":44},{"eval":52},{"eval":52},{"eval":51},{"eval":-190,"best":"9h4h","variation":"9h4h 3b3a 6i5h 7d7e","judgment":{"name":"mistake","comment":"Mistake. Best move was 9h4h","glyph":{"name":"Mistake","symbol":"?"}}},{"eval":240,"best":"9a9b","variation":"9a9b 9h5h 1a1b 7f6e","judgment":{"name":"blunder","comment":"Blunder. Best move was 9a9b","glyph":{"name":"Blunder","symbol":"??"}}},{"eval":250},{"eval":252},{"eval":263},{"eval":278},{"eval":292},{"eval":294},{"eval":304},{"eval":150,"best":"3c2d","variation":"3c2d 3h3i 8c8a 1f1e","judgment":{"name":"inaccuracy","comment":"Inaccuracy. Best move was 3c2d","glyph":{"name":"Dubious move","symbol":"?!"}}},{"eval":139},{"eval":135},{"eval":131},{"eval":146},{"eval":30,"best":"1f1e","variation":"1f1e 6c7b 8h7i 3c5e","judgment":{"name":"inaccuracy","comment":"Inaccuracy. Best move was 1f1e","glyph":{"name":"Dubious move","symbol":"?!"}}},{"eval":34},{"eval":48},{"eval":41},{"eval":47},{"eval":62},{"eval":54},{"eval":330,"best":"5a4a","variation":"5a4a 7f6e 6c5d 3f3e","judgment":{"name":"mistake","comment":"Mistake. Best move was 5a4a","glyph":{"name":"Mistake","symbol":"?"}}},{"eval":329},{"eval":326},{"eval":334},{"eval":345},{"eval":330},{"eval":325},{"eval":313},{"eval":304},{"eval":300},{"eval":302},{"eval":-120,"best":"2f2e","variation":"2f2e 5a4a 5f5e 3b4b","judgment":{"name":"blunder","comment":"Blunder. Best move was 2f2e","glyph":{"name":"Blunder","symbol":"??"}}},{"eval":160,"best":"8a9b","variation":"8a9b 5f5e 8d8e 4e4d","judgment":{"name":"mistake","comment":"Mistake. Best move was 8a9b","glyph":{"name":"Mistake","symbol":"?"}}},{"eval":174},{"eval":180},{"eval":190},{"eval":177},{"eval":186},{"eval":198},{"eval":60,"best":"7h8h","variation":"7h8h 7a6b 7i6h 5f5e","judgment":{"name":"inaccuracy","comment":"Inaccuracy. Best move was 7h8h","glyph":{"name":"Dubious move","symbol":"?!"}}},{"eval":67},{"eval":71},{"eval":62},{"eval":76},{"eval":79},{"eval":66},{"eval":420,"best":"5f6g","variation":"5f6g 2h1i 3c4d 1i1h","judgment":{"name":"mistake","comment":"Mistake. Best move was 5f6g","glyph":{"name":"Mistake","symbol":"?"}}},{"eval":415},{"eval":402},{"eval":414},{"eval":424},{"eval":429},{"eval":428},{"eval":431},{"eval":434},{"eval":120,"best":"6h5g","variation":"6h5g 3c4b 2f2e 8d8e","judgment":{"name":"mistake","comment":"Mistake. Best move was 6h5g","glyph":{"name":"Mistake","symbol":"?"}}},{"eval":121},{"eval":132},{"eval":900,"best":"6b6c","variation":"6b6c 9h8g 6a7b 3f3e","judgment":{"name":"blunder","comment":"Blunder. Best move was 6b6c","glyph":{"name":"Blunder","symbol":"??"}}},{"eval":906},{"eval":908},{"eval":916},{"eval":929},{"eval":924},{"eval":925},{"eval":914},{"eval":1300,"best":"5f4g","variation":"5f4g 1e1d 7d8e 8g9f","judgment":{"name":"inaccuracy","comment":"Inaccuracy. Best move was 5f4g","glyph":{"name":"Dubious move","symbol":"?!"}}},{"eval":1314},{"eval":1315},{"eval":1326},{"eval":1311},{"eval":1312},{"eval":1321},{"eval":1310},{"mate":2,"best":"2b3a","variation":"2b3a 8h7i 5a4b 7i5g","judgment":{"name":"mistake","comment":"Checkmate is now unavoidable. Best move was 2b3a","glyph":{"name":"Mistake","symbol":"?"}}},{"mate":1},{"mate":1}],"clock":{"initial":600,"increment":0,"byoyomi":30,"periods":1,"totalTime":1500},"division":{"middle":43,"end":71}}
''';
