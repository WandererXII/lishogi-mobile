import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/game/game.dart' show TournamentFormat;
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the tournaments FAQ in a full height bottom sheet, with a tab for each format.
Future<void> showTournamentFaqSheet(BuildContext context) {
  return showAdaptiveNavigationSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (context) => DefaultTabController(
      length: TournamentFormat.values.length,
      child: PlatformScaffold(
        appBar: PlatformAppBar(
          title: Text(context.l10n.mobileTournamentFAQ),
          bottom: PlatformTabBar(
            tabs: [for (final format in TournamentFormat.values) format.label],
          ),
        ),
        body: TabBarView(
          children: [
            for (final format in TournamentFormat.values)
              ListView(
                padding: Styles.horizontalBodyPadding.add(MediaQuery.paddingOf(context)),
                children: [TournamentFaq(format: format)],
              ),
          ],
        ),
      ),
    ),
  );
}

/// The rules of a tournament format, or those of [tournament] only.
class const TournamentFaq({
  super.key,
  required final TournamentFormat format,
  final Tournament? tournament,
}) extends StatelessWidget {
  // The strings of the formats that are not arenas are in the tourArrangements module of the site.
  List<(String, String)> _entries(AppLocalizations l10n) => switch (format) {
    .arena => [
      (
        l10n.arenaIsItRated,
        switch (tournament?.meta.rated) {
          null => l10n.arenaSomeRated,
          true => l10n.arenaIsRated,
          false => l10n.arenaIsNotRated,
        },
      ),
      (l10n.arenaHowAreScoresCalculated, l10n.arenaHowAreScoresCalculatedAnswer),
      if (tournament?.berserkable != false) (l10n.arenaBerserk, l10n.arenaBerserkAnswer),
      (l10n.arenaHowIsTheWinnerDecided, l10n.arenaHowIsTheWinnerDecidedAnswer),
      (l10n.arenaHowDoesPairingWork, l10n.arenaHowDoesPairingWorkAnswer),
      (l10n.arenaHowDoesItEnd, l10n.arenaHowDoesItEndAnswer),
      (
        l10n.arenaOtherRules,
        [
          l10n.arenaThereIsACountdown,
          l10n.arenaDrawingWithinNbMoves(10),
          l10n.arenaDrawStreak('30'),
        ].join('\n\n'),
      ),
    ],
    .robin => [
      (
        'How does round-robin work?',
        'In a round-robin tournament, each player can play one game against every other player.',
      ),
      (
        'How do I play a game?',
        'Tap a game. Agree on a time with your opponent, or start right away by sending a '
            'challenge.',
      ),
      (
        'How are points given?',
        'You get 3 points for a win, 2 for a draw, and 1 for a loss. Every match counts toward '
            'your total score.',
      ),
      (
        'How is the winner decided?',
        'The player with the most points at the end wins. If players have the same number of '
            'points, the one who joined the tournament earlier is ranked higher.',
      ),
      (l10n.arenaHowDoesItEnd, l10n.arenaHowDoesItEndAnswer),
    ],
    .organized => [
      (
        'How do organized tournaments work?',
        'In organized tournaments, only the tournament organizer can create matches between '
            'players.',
      ),
      (
        'Who starts the match?',
        'The match starts once a challenge is issued and accepted. Organizer cannot start a '
            'game.',
      ),
      (
        'How are points given?',
        'The organizer decides how many points are awarded for a win, draw, or loss.',
      ),
      (l10n.arenaHowDoesItEnd, l10n.arenaHowDoesItEndAnswer),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        for (final (question, answer) in _entries(context.l10n))
          Padding(
            padding: Styles.verticalBodyPadding,
            child: Column(
              crossAxisAlignment: .start,
              spacing: 8.0,
              children: [
                Text(question, style: Styles.sectionTitle),
                Text(answer),
              ],
            ),
          ),
      ],
    );
  }
}

/// What to read before an arena starts: a saying about shogi, and the rules.
class const TournamentHelp({super.key, required final Tournament tournament})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Styles.bodySectionPadding,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (tournament.proverb case (:final japanese, :final english)?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisSize: .min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(color: Theme.of(context).dividerColor),
                      ),
                    ),
                    child: Text(japanese, style: const TextStyle(fontStyle: .italic)),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: .centerRight,
                    child: Text(english, style: Styles.bold),
                  ),
                ],
              ),
            ),
          TournamentFaq(format: tournament.meta.format, tournament: tournament),
        ],
      ),
    );
  }
}
