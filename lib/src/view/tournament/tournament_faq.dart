import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the arena tournaments FAQ in a full height bottom sheet.
Future<void> showTournamentFaqSheet(BuildContext context) {
  return showAdaptiveNavigationSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (context) => PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.mobileTournamentFAQ)),
      body: const _TournamentFaq(),
    ),
  );
}

class const _TournamentFaq() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: Styles.horizontalBodyPadding.add(MediaQuery.paddingOf(context)),
      children: [
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaIsItRated, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaSomeRated),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaHowAreScoresCalculated, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaHowAreScoresCalculatedAnswer),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaBerserk, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaBerserkAnswer),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaHowIsTheWinnerDecided, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaHowIsTheWinnerDecidedAnswer),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaHowDoesPairingWork, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaHowDoesPairingWorkAnswer),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaHowDoesItEnd, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaHowDoesItEndAnswer),
            ],
          ),
        ),
        Padding(
          padding: Styles.verticalBodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.arenaOtherRules, style: Styles.sectionTitle),
              const SizedBox(height: 10),
              Text(context.l10n.arenaThereIsACountdown),
              const SizedBox(height: 6),
              Text(context.l10n.arenaDrawingWithinNbMoves(10)),
              const SizedBox(height: 6),
              Text(context.l10n.arenaDrawStreak('30')),
            ],
          ),
        ),
      ],
    );
  }
}
