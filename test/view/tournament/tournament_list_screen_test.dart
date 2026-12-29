import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_list_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('Tournament list screen', () {
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/tournament') {
        return mockResponse(kTournamentApiResponse, 200);
      }
      return mockResponse('', 404);
    });

    testWidgets('Displays tournament list', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
        },
      );
      await tester.pumpWidget(app);

      // Wait for tournament list to load
      await tester.pump();

      // Should display ongoing tournaments by default
      expect(find.text('<=2000 Arena'), findsOneWidget);

      // Should display team battle tournaments
      expect(find.text('Team Battle Arena'), findsOneWidget);

      await tester.tap(find.text('Completed'));
      // Wait for tab switch animation
      await tester.pumpAndSettle();
      expect(find.text('Daily Arena'), findsOneWidget);

      await tester.tap(find.text('Upcoming'));
      // Wait for tab switch animation
      await tester.pumpAndSettle();
      expect(find.text('Weekly Arena'), findsOneWidget);
    });

    testWidgets('shows the format of the tournaments, and filters by it', (tester) async {
      final json = jsonDecode(kTournamentApiResponse) as Map<String, dynamic>;
      final featured = json['featured'] as List<dynamic>;
      final arena = featured.first as Map<String, dynamic>;
      featured.add({
        ...arena,
        'id': 'robin001',
        'system': 'robin',
        'fullName': 'Autumn League',
        'minutes': 14400,
        'schedule': null,
      });
      final mockClient = MockClient(
        (request) => request.url.path == '/api/tournament'
            ? mockResponse(jsonEncode(json), 200)
            : mockResponse('', 404),
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(mockClient, ref),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Autumn League'),
          matching: find.textContaining('Round-robin • '),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Team battle • '), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Round-robin'));
      await tester.pumpAndSettle();
      expect(find.text('Autumn League'), findsOneWidget);
      expect(find.text('<=2000 Arena'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Round-robin'));
      await tester.pumpAndSettle();
      expect(find.text('<=2000 Arena'), findsOneWidget);
    });

    testWidgets('has no filter when there are only arenas', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(mockClient, ref),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNothing);
    });
  });
}

/// The tournaments the server features, whatever their status.
const kTournamentApiResponse = '''
{
  "featured": [
    {
      "id": "JX6S5Xjz",
      "createdBy": "lishogi",
      "system": "arena",
      "minutes": 57,
      "clock": {
        "limit": 180,
        "increment": 0,
        "byoyomi": 10,
        "periods": 1
      },
      "rated": true,
      "fullName": "<=2000 Arena",
      "nbPlayers": 252,
      "variant": {
        "key": "standard",
        "name": "Standard"
      },
      "startsAt": 1741593600000,
      "finishesAt": 1741597020000,
      "status": 20,
      "perf": {
        "icon": "C",
        "key": "realTime",
        "name": "Real time"
      },
      "hasMaxRating": true,
      "schedule": {
        "freq": "hourly",
        "speed": "blitz"
      }
    },
    {
      "clock": {
        "increment": 0,
        "limit": 60,
        "byoyomi": 10,
        "periods": 1
      },
      "createdBy": "lishogi",
      "startsAt": 1741593602500,
      "finishesAt": 1741595222500,
      "fullName": "Team Battle Arena",
      "id": "aG14a2eI",
      "minutes": 27,
      "nbPlayers": 0,
      "perf": {
        "icon": "C",
        "key": "realTime",
        "name": "Real time"
      },
      "rated": true,
      "status": 20,
      "system": "arena",
      "teamBattle": {
        "teams": [
          "teamId1",
          "teamId2"
        ],
        "nbLeaders": 2
      },
      "variant": {
        "key": "standard",
        "name": "Standard"
      }
    },
    {
      "id": "xpUhjARA",
      "createdBy": "lishogi",
      "system": "arena",
      "minutes": 27,
      "clock": {
        "limit": 15,
        "increment": 0,
        "byoyomi": 10,
        "periods": 1
      },
      "rated": true,
      "fullName": "Weekly Arena",
      "nbPlayers": 1,
      "variant": {
        "key": "standard",
        "name": "Standard"
      },
      "startsAt": 1741595400000,
      "finishesAt": 1741597020000,
      "status": 10,
      "perf": {
        "icon": "C",
        "key": "realTime",
        "name": "Real time"
      },
      "secondsToStart": 1075,
      "schedule": {
        "freq": "hourly",
        "speed": "blitz"
      }
    },
    {
      "id": "cQMTzBpL",
      "createdBy": "lishogi",
      "system": "arena",
      "minutes": 27,
      "clock": {
        "limit": 60,
        "increment": 0,
        "byoyomi": 10,
        "periods": 1
      },
      "rated": true,
      "fullName": "Daily Arena",
      "nbPlayers": 216,
      "variant": {
        "key": "standard",
        "name": "Standard"
      },
      "startsAt": 1741591820000,
      "finishesAt": 1741593440000,
      "status": 30,
      "perf": {
        "icon": "C",
        "key": "realTime",
        "name": "Real time"
      },
      "schedule": {
        "freq": "hourly",
        "speed": "blitz"
      },
      "winner": {
        "id": "kurald_galain",
        "name": "Kurald_Galain",
        "title": null
      }
    }
  ]
}
''';
