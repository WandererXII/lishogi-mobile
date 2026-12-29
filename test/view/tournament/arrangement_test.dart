import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_challenge_screen.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_screen.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/arrangement_tile.dart';
import 'package:lichess_mobile/src/view/tournament/arrangement/crosstable.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import 'arrangement_example_data.dart';

AuthUser _authUser(String name) => AuthUser(
  user: LightUser(id: UserId.fromUserName(name), name: name),
  token: 'test-token',
);

/// Shows the tournament [json] to [user], and records what is sent to the server.
Future<({List<http.Request> requests, List<Map<String, dynamic>> messages})> _pump(
  WidgetTester tester,
  Map<String, dynamic> json, {
  String? user,
  Future<http.Response>? Function(http.Request request)? onRequest,
}) async {
  final requests = <http.Request>[];
  final messages = <Map<String, dynamic>>[];
  final id = TournamentId(json['id'] as String);
  final client = MockClient((request) {
    requests.add(request);
    if (onRequest?.call(request) case final answer?) return answer;
    return request.url.path == '/tournament/$id'
        ? mockResponse(jsonEncode(json), 200, headers: _json)
        : mockResponse('', 404);
  });
  final app = await makeTestProviderScopeApp(
    tester,
    authUser: user != null ? _authUser(user) : null,
    home: TournamentScreen(id: id),
    overrides: {
      lichessClientProvider: lichessClientProvider.overrideWith(
        (ref) => LichessClient(client, ref),
      ),
      webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
        (ref) => FakeWebSocketChannelFactory((uri) {
          final channel = FakeWebSocketChannel(uri);
          channel.sentMessagesExceptPing.listen(
            (message) => messages.add(jsonDecode(message as String) as Map<String, dynamic>),
          );
          return channel;
        }),
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return (requests: requests, messages: messages);
}

/// The names in the tiles of the games, from the top.
List<String> _tileNames(WidgetTester tester) => [
  for (final tile in tester.widgetList<ArrangementTile>(find.byType(ArrangementTile)))
    '${tile.arrangement.user1}-${tile.arrangement.user2}',
];

Finder _tile(String user1, String user2) => find.byWidgetPredicate(
  (widget) =>
      widget is ArrangementTile &&
      widget.arrangement.user1?.value == user1 &&
      widget.arrangement.user2?.value == user2,
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

const _json = {'content-type': 'application/json; charset=utf-8'};

void main() {
  group('Games', () {
    testWidgets('puts the games of the user first, with what comes next', (tester) async {
      await _pump(
        tester,
        makeRobinJson(
          extra: {
            'me': {'rank': 1, 'withdraw': false, 'gameId': null, 'username': 'Akira'},
          },
        ),
        user: 'Akira',
      );

      expect(find.text('Your games'), findsOneWidget);
      // The one being played, the one nothing happened to, then those of the others.
      expect(_tileNames(tester), ['akira-daigo', 'akira-chika', 'botan-chika', 'akira-botan']);
      expect(
        find.descendant(of: _tile('akira', 'daigo'), matching: find.text('You are playing!')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _tile('akira', 'chika'), matching: find.text('Challenge to a game')),
        findsOneWidget,
      );
      // The points of the default scoring.
      expect(
        find.descendant(of: _tile('akira', 'botan'), matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _tile('akira', 'botan'), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('of an organized tournament have a name and their own points', (tester) async {
      await _pump(tester, makeOrganizedJson(), user: 'Botan');
      await tester.tap(find.text('Games'));
      await _settle(tester);

      expect(_tileNames(tester), ['akira-botan', 'chika-null', 'daigo-chika']);
      expect(find.text('Semi-final 1'), findsOneWidget);
      expect(
        find.descendant(of: _tile('daigo', 'chika'), matching: find.text('5')),
        findsOneWidget,
      );
    });

    testWidgets('a finished game opens on the analysis board', (tester) async {
      await _pump(tester, makeRobinJson());
      await tester.tap(find.text('Games'));
      await _settle(tester);
      expect(find.text('Your games'), findsNothing);

      await tester.tap(_tile('akira', 'botan'));
      await _settle(tester);
      expect(find.byType(AnalysisScreen), findsOneWidget);
    });
  });

  group('Crosstable', () {
    testWidgets('has the results of everyone, and opens the games of the user', (tester) async {
      await _pump(tester, makeRobinJson(), user: 'Akira');
      await tester.tap(find.text('Standing'));
      await _settle(tester);

      expect(find.byType(RobinCrosstable), findsOneWidget);
      expect(find.bySemanticsLabel('Akira vs Botan, Victory'), findsOneWidget);
      expect(find.bySemanticsLabel('Botan vs Akira, Defeat'), findsOneWidget);
      expect(find.bySemanticsLabel('Botan vs Chika, Scheduled'), findsOneWidget);
      // Nothing to see between two others who did not even agree on a time.
      expect(find.bySemanticsLabel('Chika vs Daigo'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Akira vs Chika'));
      await _settle(tester);
      expect(find.byType(ArrangementScreen), findsOneWidget);
    });
  });

  group('Arrangement', () {
    Map<String, dynamic> suggestion(DateTime time, {String by = 'chika'}) => {
      'id': 'robin001/akira;chika',
      'user1': {'id': 'akira', if (by == 'akira') 'scheduledAt': time.millisecondsSinceEpoch},
      'user2': {'id': 'chika', if (by == 'chika') 'scheduledAt': time.millisecondsSinceEpoch},
    };
    final time = DateTime.now().add(const Duration(days: 1));

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('Games'));
      await _settle(tester);
      await tester.tap(_tile('akira', 'chika'));
      await _settle(tester);
      expect(find.byType(ArrangementScreen), findsOneWidget);
    }

    testWidgets('the players agree on a time', (tester) async {
      final (requests: _, :messages) = await _pump(
        tester,
        makeRobinJson(moreArrangements: [suggestion(time)]),
        user: 'Akira',
      );
      await open(tester);

      expect(find.text('Suggested by Chika'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await tester.pump();
      expect(messages, contains(containsPair('t', 'arrangement-time')));
      expect(messages.last['d'], {'id': 'robin001/akira;chika', 't': time.millisecondsSinceEpoch});

      sendServerSocketMessages(TournamentController.socketUri(const TournamentId('robin001')), [
        jsonEncode({
          't': 'arrangement',
          'd': {...suggestion(time), 'scheduledAt': time.millisecondsSinceEpoch},
        }),
      ]);
      await _settle(tester);
      expect(find.text('Scheduled at'), findsOneWidget);
      expect(find.text('Suggested by Chika'), findsNothing);
      expect(find.text('Suggest different time'), findsOneWidget);
    });

    testWidgets('the user takes a suggestion back', (tester) async {
      final (requests: _, :messages) = await _pump(
        tester,
        makeRobinJson(moreArrangements: [suggestion(time, by: 'akira')]),
        user: 'Akira',
      );
      await open(tester);

      expect(find.text('Suggested by you'), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pump();
      expect(messages.last, {
        't': 'arrangement-time',
        'd': {'id': 'robin001/akira;chika'},
      });
    });

    testWidgets('no challenge while the user plays another game', (tester) async {
      await _pump(tester, makeRobinJson(), user: 'Akira');
      await open(tester);

      expect(find.text('Finish your other game first.'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Challenge to a game'),
      );
      expect(button.onPressed, isNull);
    });

    /// The server when Akira wants to play Chika, with the challenge of [from].
    Future<http.Response>? serve(
      http.Request request, {
      required String from,
      required String status,
    }) {
      final path = Uri.decodeComponent(request.url.path);
      return switch ((request.method, path)) {
        ('POST', '/challenge/tournament/robin001/akira;chika') => mockResponse(
          '{"redirect": "/challenge/chal0001"}',
          200,
        ),
        ('GET', '/challenge/chal0001') => mockResponse(
          jsonEncode({
            'challenge': makeArrangementChallengeJson(
              from: from,
              to: from == 'Akira' ? 'Chika' : 'Akira',
              tournamentId: 'robin001',
              arrangementId: 'robin001/akira;chika',
              direction: from == 'Akira' ? 'out' : 'in',
              status: status,
            ),
            'socketVersion': 0,
          }),
          200,
        ),
        ('POST', '/challenge/chal0001/accept') => mockResponse(
          '{"game": {"id": "chal0001"}, "player": {"id": "abcd", "color": "sente"}}',
          200,
        ),
        ('GET', '/chal0001') => mockResponse(
          '{"game": {"id": "chal0001"}, "player": {"id": "abcd", "color": "sente"}}',
          200,
        ),
        _ => null,
      };
    }

    testWidgets('waits for the opponent, then opens the game', (tester) async {
      var status = 'created';
      await _pump(
        tester,
        makeRobinJson(isAkiraPlaying: false),
        user: 'Akira',
        onRequest: (request) => serve(request, from: 'Akira', status: status),
      );
      await open(tester);

      await tester.tap(find.text('Challenge to a game'));
      await _settle(tester);
      expect(find.byType(ArrangementChallengeScreen), findsOneWidget);
      expect(find.text('Waiting for opponent'), findsOneWidget);

      status = 'accepted';
      sendServerSocketMessages(Uri(path: '/challenge/chal0001/socket/v5'), [
        '{"t":"reload","v":1,"d":null}',
      ]);
      await _settle(tester);
      expect(find.byType(GameScreen), findsOneWidget);
      expect(find.byType(ArrangementChallengeScreen), findsNothing);
    });

    testWidgets('begins at once if the opponent challenged first', (tester) async {
      final (:requests, messages: _) = await _pump(
        tester,
        makeRobinJson(isAkiraPlaying: false),
        user: 'Akira',
        onRequest: (request) => serve(request, from: 'Chika', status: 'created'),
      );
      await open(tester);

      await tester.tap(find.text('Challenge to a game'));
      await _settle(tester);
      expect(requests.map((request) => request.url.path), contains('/challenge/chal0001/accept'));
      expect(find.byType(GameScreen), findsOneWidget);
    });

    testWidgets('a challenge by correspondence stays, and can be cancelled', (tester) async {
      var isSent = true;
      final (:requests, messages: _) = await _pump(
        tester,
        makeOrganizedJson(),
        user: 'Akira',
        onRequest: (request) {
          if (request.url.path == '/challenge') {
            return mockResponse(
              jsonEncode({
                'in': <Object>[],
                'out': [
                  if (isSent)
                    makeArrangementChallengeJson(
                      from: 'Akira',
                      to: 'Botan',
                      tournamentId: 'orga0001',
                      arrangementId: 'arr00001',
                      direction: 'out',
                      isCorrespondence: true,
                    ),
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/challenge/chal0001/cancel') {
            isSent = false;
            return mockResponse('', 200);
          }
          return null;
        },
      );
      await tester.tap(find.text('Games'));
      await _settle(tester);
      await tester.tap(_tile('akira', 'botan'));
      await _settle(tester);

      expect(find.text('Waiting for opponent'), findsOneWidget);
      expect(find.text('Challenge to a game'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await _settle(tester);
      expect(requests.map((request) => request.url.path), contains('/challenge/chal0001/cancel'));
      expect(find.text('Challenge to a game'), findsOneWidget);
    });
  });

  group('Organizer', () {
    final json = makeOrganizedJson(
      extra: {
        'candidates': [
          {'id': 'emi', 'name': 'Emi'},
        ],
        'denied': [
          {'id': 'fumio', 'name': 'Fumio'},
        ],
      },
    );

    testWidgets('answers the candidates and closes the tournament', (tester) async {
      final (requests: _, :messages) = await _pump(tester, json, user: 'Daigo');
      await tester.tap(find.text('Info'));
      await _settle(tester);

      final emi = find.widgetWithText(ListTile, 'Emi');
      await tester.tap(find.descendant(of: emi, matching: find.byTooltip('Accept')));
      await tester.pump();
      expect(messages.last, {
        't': 'process-candidate',
        'd': {'u': 'emi', 'v': true},
      });
      await tester.tap(find.descendant(of: emi, matching: find.byTooltip('Decline')));
      await tester.pump();
      expect(messages.last['d'], {'u': 'emi', 'v': false});

      await tester.ensureVisible(find.text('Close joining'));
      await tester.tap(find.text('Close joining'));
      await tester.pump();
      expect(messages.last, {
        't': 'close-joining',
        'd': {'v': true},
      });
    });

    testWidgets('annuls a result, after a question', (tester) async {
      final (requests: _, :messages) = await _pump(tester, json, user: 'Daigo');
      await tester.tap(find.text('Games'));
      await _settle(tester);
      await tester.tap(_tile('daigo', 'chika'));
      await _settle(tester);

      final sent = messages.length;
      await tester.ensureVisible(find.text('Annul results'));
      await tester.tap(find.text('Annul results'));
      await _settle(tester);
      expect(messages, hasLength(sent));
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextButton)).last,
      );
      await _settle(tester);
      expect(messages.last, {
        't': 'arrangement-annul',
        'd': {'id': 'arr00002', 'gid': 'game0003'},
      });
    });

    testWidgets('is not anyone else', (tester) async {
      await _pump(tester, json, user: 'Akira');
      await tester.tap(find.text('Info'));
      await _settle(tester);
      expect(find.text('Close joining'), findsNothing);
      expect(find.text('Emi'), findsNothing);
    });
  });
}
