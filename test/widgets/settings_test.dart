import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SettingsListTile is announced with its label and value', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsListTile(
            settingsLabel: const Text('Sound'),
            settingsValue: 'Shogi',
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Sound: Shogi'), findsOneWidget);
  });
}
