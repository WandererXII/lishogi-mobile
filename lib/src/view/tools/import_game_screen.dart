import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_player.dart';
import 'package:lichess_mobile/src/model/common/game_import.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/game_file_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// What can be imported besides KIF and CSA: moves and a position.
const kImportExamples = [
  '7g7f 3c3d 8h2b+ 3a2b',
  'lnsgkg1nl/1r5s1/pppppp1pp/6p2/9/2P6/PP1PPPPPP/7R1/LNSGKGSNL b Bb 5',
];

/// Opens a position or a game, given as text or as a file, on the analysis board.
class const ImportGameScreen({super.key}) extends StatefulWidget {
  static const title = 'Import game or position';

  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const ImportGameScreen());

  /// Opens the analysis board with the game or position in [text].
  ///
  /// Shows an error if there is none.
  static void handleText(BuildContext context, String text) {
    switch (GameImport.parse(text)) {
      case final ImportedGame game:
        _open(context, game);
      case final ImportFailure failure:
        showSnackBar(context, _errorText(context, failure), type: SnackBarType.error);
    }
  }

  static void _open(BuildContext context, ImportedGame game) {
    AnalysisPlayer? playerOf(Side side) => switch (game.playerName(side)) {
      final name? => AnalysisPlayer(name: name, side: side),
      null => null,
    };

    if (game.illegalMoveNumber case final number?) {
      showSnackBar(context, 'Move $number is illegal: the game is cut before it.');
    }
    Navigator.of(context).pushHidingTabBar(
      AnalysisScreen.buildRoute(
        AnalysisOptions.line(
          id: const StringId('import'),
          orientation: .sente,
          usiLine: game.line.toString(),
          variant: game.variant,
          isComputerAnalysisAllowed: true,
          initialMoveCursor: game.line.moves.isEmpty ? null : 1,
          record: game.record,
          clocks: game.clocks,
          clockConfig: game.clocks != null ? game.clockConfig : null,
          moveTimes: game.moveTimes,
          sente: playerOf(.sente),
          gote: playerOf(.gote),
          result: AnalysisGameResult.ofRecord(game.record),
        ),
      ),
    );
  }

  static String _errorText(BuildContext context, ImportFailure failure) => switch (failure.error) {
    .unknown => context.l10n.mobileInvalidGame,
    .ki2 => 'KI2 cannot be imported. Use KIF or CSA.',
    .position => 'The start position is not valid.',
    .line => 'This line cannot be read: ${failure.source}',
  };

  @override
  State<ImportGameScreen> createState() => _ImportGameScreenState();
}

class _ImportGameScreenState() extends State<ImportGameScreen> {
  final _controller = TextEditingController();

  /// The text that [_import] was read from: the field also notifies of changes of its selection.
  String _text = '';

  /// What the field has, null if it is empty.
  GameImport? _import;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_parse);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _parse() {
    final text = _controller.text.trim();
    if (text == _text) return;
    setState(() {
      _text = text;
      _import = text.isEmpty ? null : GameImport.parse(text);
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text case final text? when mounted) {
      _controller.text = text.trim();
    }
  }

  Future<void> _openFile() async {
    try {
      final text = await openGameFile();
      if (text != null && mounted) _controller.text = text.trim();
    } on PlatformException {
      if (mounted) {
        showSnackBar(context, 'Could not read the file', type: SnackBarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final import = _import;
    return PlatformScaffold(
      appBar: const PlatformAppBar(title: Text(ImportGameScreen.title)),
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
              hintText:
                  'Paste a game in KIF, CSA or USI, or a position in SFEN.\n\n'
                  '${kImportExamples.join('\n\n')}',
              hintMaxLines: 9,
              helperText: switch (import) {
                ImportedGame(:final format, :final line) =>
                  line.moves.isEmpty
                      ? format.label
                      : '${format.label} • ${context.l10n.nbMoves(line.moves.length)}',
                _ => null,
              },
              errorText: import is ImportFailure
                  ? ImportGameScreen._errorText(context, import)
                  : null,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 16.0),
          OutlinedButton.icon(
            onPressed: _paste,
            icon: const Icon(Icons.paste),
            label: Text(context.l10n.mobilePasteFromClipboard),
          ),
          if (canOpenGameFile) ...[
            const SizedBox(height: 8.0),
            OutlinedButton.icon(
              onPressed: _openFile,
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Open a file'),
            ),
          ],
          const SizedBox(height: 8.0),
          FilledButton.icon(
            onPressed: import is ImportedGame
                ? () => ImportGameScreen._open(context, import)
                : null,
            icon: const Icon(Icons.biotech),
            label: Text(context.l10n.mobileAnalyseImport),
          ),
        ],
      ),
    );
  }
}
