import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/user/countries.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The flag and the name of the [country], or "None" for null and for a code lishogi dropped.
String countryLabel(BuildContext context, String? country) {
  final name = countries[country];
  if (name == null) return context.l10n.none;
  return [?countryFlagEmoji(country), name].join(' ');
}

/// A list of all [countries] to choose the flag of the user from, with a search field.
///
/// Pops with the choice, whose code is null for no country, or with null if none was made.
class const CountryPickerScreen({required final String? selected, super.key})
    extends StatefulWidget {
  static Route<({String? code})> buildRoute({required String? selected}) {
    return buildScreenRoute(screen: CountryPickerScreen(selected: selected));
  }

  @override
  State<CountryPickerScreen> createState() => _CountryPickerScreenState();
}

class _CountryPickerScreenState() extends State<CountryPickerScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = _searchController.text.trim().toLowerCase();
    final codes = [
      if (search.isEmpty) null,
      for (final MapEntry(key: code, value: name) in countries.entries)
        if (name.toLowerCase().contains(search)) code,
    ];

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.country)),
      body: Column(
        children: [
          Padding(
            padding: Styles.bodyPadding,
            child: PlatformSearchBar(
              controller: _searchController,
              hintText: context.l10n.searchSearch,
              onChanged: (_) => setState(() {}),
              onClear: () => setState(_searchController.clear),
            ),
          ),
          Expanded(
            child: ListView.builder(
              keyboardDismissBehavior: .onDrag,
              itemCount: codes.length,
              itemBuilder: (context, index) {
                final code = codes[index];
                final flag = countryFlagEmoji(code);
                return ListTile(
                  leading: SizedBox(
                    width: 28.0,
                    child: flag != null
                        ? ExcludeSemantics(child: Text(flag, style: const TextStyle(fontSize: 22)))
                        : null,
                  ),
                  title: Text(countries[code] ?? context.l10n.none),
                  selected: code == widget.selected,
                  trailing: code == widget.selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(context).pop((code: code)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A form field showing the [country], which opens the [CountryPickerScreen].
class const CountryField({
  required final String? country,
  required final ValueChanged<String?> onChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(4.0)),
      onTap: () async {
        final choice = await Navigator.of(context)
            .push(CountryPickerScreen.buildRoute(selected: country));
        if (choice != null) onChanged(choice.code);
      },
      child: InputDecorator(
        decoration: const InputDecoration(suffixIcon: Icon(Icons.arrow_drop_down)),
        child: Text(countryLabel(context, country)),
      ),
    );
  }
}
