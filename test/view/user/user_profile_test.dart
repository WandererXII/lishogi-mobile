import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/user/profile.dart';
import 'package:lichess_mobile/src/view/user/user_profile.dart';

void main() {
  Future<void> pumpLocation(WidgetTester tester, Profile profile) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Location(profile: profile),
    ),
  );

  testWidgets('shows the flag of a country', (tester) async {
    await pumpLocation(tester, const Profile(country: 'JP'));

    expect(find.text('🇯🇵'), findsOneWidget);
    expect(find.text('Japan (日本)'), findsOneWidget);
  });

  testWidgets('shows the name alone when there is no such flag', (tester) async {
    await pumpLocation(tester, const Profile(country: 'GB-NIR'));

    expect(find.byType(Text), findsOneWidget);
    expect(find.text('Northern Ireland'), findsOneWidget);
  });

  testWidgets('shows nothing for a country that lishogi does not have', (tester) async {
    await pumpLocation(tester, const Profile(country: '_earth'));

    expect(find.byType(Text), findsNothing);
  });
}
