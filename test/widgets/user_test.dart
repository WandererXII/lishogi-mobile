import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

const _user = LightUser(
  id: UserId('sora'),
  name: 'Sora',
  title: 'PRO',
  countryCode: 'JP',
  isPatron: true,
);

const _flag = '🇯🇵';

/// The texts of the row, from left to right.
List<String?> _texts(WidgetTester tester) =>
    tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).toList();

void main() {
  group('UserFullNameWidget', () {
    Future<void> pumpName(
      WidgetTester tester,
      Widget name, {
      Map<String, Object>? defaultPreferences,
    }) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: Scaffold(body: name),
          defaultPreferences: defaultPreferences,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the rank, the name, the flag, then the rating', (tester) async {
      await pumpName(tester, const UserFullNameWidget(user: _user, rating: 1600));
      expect(_texts(tester), ['1-Dan', 'Sora', _flag, '1600']);
    });

    testWidgets('shows no rank for a provisional rating', (tester) async {
      await pumpName(
        tester,
        const UserFullNameWidget(user: _user, rating: 1600, provisional: true),
      );
      expect(_texts(tester), ['Sora', _flag, '1600?']);
    });

    testWidgets('shows BOT instead of the rank of a bot', (tester) async {
      await pumpName(
        tester,
        UserFullNameWidget(user: _user.copyWith(title: 'BOT', countryCode: null), rating: 1600),
      );
      expect(_texts(tester), ['BOT', 'Sora', '1600']);
    });

    testWidgets('can show the rank without the rating, and the reverse', (tester) async {
      await pumpName(
        tester,
        const Column(
          children: [
            UserFullNameWidget(user: _user, rating: 1600, showRating: false),
            UserFullNameWidget(user: _user, rating: 1600, showRank: false),
          ],
        ),
      );
      expect(_texts(tester), ['1-Dan', 'Sora', _flag, 'Sora', _flag, '1600']);
    });

    testWidgets('hides the ranks and the flags the user does not want', (tester) async {
      await pumpName(
        tester,
        const UserFullNameWidget(user: _user, rating: 1600),
        defaultPreferences: {
          PrefCategory.account.storageKey: jsonEncode(
            defaultAccountPreferences
                .copyWith(noRanks: const BooleanPref(true), noFlags: const BooleanPref(true))
                .toJson(),
          ),
        },
      );
      expect(_texts(tester), ['Sora', '1600']);
    });

    testWidgets('displays fallback name when user is null', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: UserFullNameWidget.player(user: null, name: 'Kasparov, Garry', aiLevel: null),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Kasparov, Garry'), findsOneWidget);
    });

    testWidgets('displays Anonymous when neither user nor name is available', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: UserFullNameWidget.player(user: null, name: null, aiLevel: null),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Anonymous'), findsOneWidget);
    });
  });
}
