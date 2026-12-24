import 'package:flutter/services.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// What can be imported: moves and a position.
const kImportExamples = [
  '7g7f 3c3d 8h2b+ 3a2b',
  'lnsgkg1nl/1r5s1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/7R1/LNSGKGSNL b Bb 5',
];

/// Opens a position or a game, given as text, on the analysis board.
class const ImportGameScreen({super.key}) extends StatefulWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const ImportGameScreen());

  /// Opens the analysis board with the SFEN or the USI moves in [text].
  ///
  /// Shows an error if the text is neither.
  static void handleText(BuildContext context, String text) {
    final line = UsiLine.tryParse(text);
    if (line == null) {
      showSnackBar(context, context.l10n.mobileInvalidGame, type: SnackBarType.error);
      return;
    }
    Navigator.of(context).pushHidingTabBar(
      AnalysisScreen.buildRoute(
        AnalysisOptions.line(
          id: const StringId('import'),
          orientation: .sente,
          usiLine: line.toString(),
          variant: Variant.standard,
          isComputerAnalysisAllowed: true,
          initialMoveCursor: line.moves.isEmpty ? null : 1,
        ),
      ),
    );
  }

  @override
  State<ImportGameScreen> createState() => _ImportGameScreenState();
}

class _ImportGameScreenState() extends State<ImportGameScreen> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_validate);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate() {
    final text = _controller.text.trim();
    setState(() {
      _errorText = text.isEmpty || UsiLine.tryParse(text) != null
          ? null
          : context.l10n.mobileInvalidGame;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text case final text? when mounted) {
      _controller.text = text.trim();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canImport = _controller.text.trim().isNotEmpty && _errorText == null;
    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.importGame)),
      body: ListView(
        padding: Styles.bodyPadding.add(MediaQuery.paddingOf(context)),
        children: [
          TextField(
            controller: _controller,
            minLines: 9,
            maxLines: 12,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: .multiline,
            decoration: InputDecoration(
              hintText: '${context.l10n.mobilePasteGameHere}\n\n${kImportExamples.join('\n\n')}',
              hintMaxLines: 9,
              errorText: _errorText,
            ),
          ),
          const SizedBox(height: 16.0),
          OutlinedButton.icon(
            onPressed: _paste,
            icon: const Icon(Icons.paste),
            label: Text(context.l10n.mobilePasteFromClipboard),
          ),
          const SizedBox(height: 8.0),
          FilledButton.icon(
            onPressed: canImport
                ? () => ImportGameScreen.handleText(context, _controller.text)
                : null,
            icon: const Icon(Icons.biotech),
            label: Text(context.l10n.mobileAnalyseImport),
          ),
        ],
      ),
    );
  }
}
