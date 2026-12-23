import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';

void main() {
  test('every language of the app has a name of its own', () {
    final names = {
      for (final locale in AppLocalizations.supportedLocales) locale: localeToLocalizedName(locale),
    };

    expect(names.values.toSet(), hasLength(names.length));
    for (final MapEntry(key: locale, value: name) in names.entries) {
      expect(name, isNot(locale.toString()));
    }
  });
}
