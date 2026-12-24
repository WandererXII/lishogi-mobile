import 'dart:math' as math;

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/side_indicator.dart';
import 'package:material_ui/material_ui.dart';

/// A reusable table displaying game summary with player names, result, and analysis statistics.
///
/// Shows player names, game result, inaccuracies, mistakes, blunders, and ACPL
/// in a formatted table layout.
class const GameSummaryTable({
  required final AnalysisGameResult? result,

  /// The names of the players, if they are not users.
  final String? senteName,
  final String? goteName,

  /// The analysis summary of both players
  required final PlayersAnalysis playersAnalysis,

  /// The user playing sente, when known
  final LightUser? senteUser,

  /// The user playing gote, when known
  final LightUser? goteUser,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final senteAnalysis = playersAnalysis.sente;
    final goteAnalysis = playersAnalysis.gote;

    final bool usingCustomBackground = ref.watch(
      generalPreferencesProvider.select(
        (prefs) => prefs.backgroundImage != null || prefs.backgroundColor != null,
      ),
    );

    Color? errorCountColor(String text, Color color) {
      if (text == '0') return textShade(context, Styles.subtitleOpacity);
      return usingCustomBackground ? null : color;
    }

    return Center(
      child: SizedBox(
        width: math.min(MediaQuery.widthOf(context), 500),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Table(
            defaultVerticalAlignment: .middle,
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
            },
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                children: [
                  _SummaryPlayerName(side: .sente, name: senteName, user: senteUser),
                  Center(
                    child: Text(switch (result) {
                      .senteWins => '1-0',
                      .goteWins => '0-1',
                      .draw => '½-½',
                      .other || null => '',
                    }, style: const TextStyle(fontWeight: .bold)),
                  ),
                  _SummaryPlayerName(side: .gote, name: goteName, user: goteUser),
                ],
              ),

              for (final (senteText, label, goteText, color) in [
                (
                  senteAnalysis.inaccuracies.toString(),
                  context.l10n.inaccuracies,
                  goteAnalysis.inaccuracies.toString(),
                  LichessColors.inaccuracy,
                ),
                (
                  senteAnalysis.mistakes.toString(),
                  context.l10n.mistakes,
                  goteAnalysis.mistakes.toString(),
                  LichessColors.mistake,
                ),
                (
                  senteAnalysis.blunders.toString(),
                  context.l10n.blunders,
                  goteAnalysis.blunders.toString(),
                  LichessColors.blunder,
                ),
              ])
                TableRow(
                  children: [
                    _SummaryNumber(senteText, color: errorCountColor(senteText, color)),
                    Center(heightFactor: 1.2, child: Text(label, softWrap: true)),
                    _SummaryNumber(goteText, color: errorCountColor(goteText, color)),
                  ],
                ),
              if (senteAnalysis.acpl != null && goteAnalysis.acpl != null)
                TableRow(
                  children: [
                    _SummaryNumber(senteAnalysis.acpl.toString()),
                    Center(
                      heightFactor: 1.5,
                      child: Text(
                        context.l10n.averageCentipawnLoss,
                        softWrap: true,
                        textAlign: .center,
                      ),
                    ),
                    _SummaryNumber(goteAnalysis.acpl.toString()),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _SummaryNumber(final String data, {final Color? color}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(data, softWrap: true, style: TextStyle(color: color)),
    );
  }
}

class const _SummaryPlayerName({
  required final Side side,
  required final String? name,
  required final LightUser? user,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final title = user?.title;
    final nameText = Text.rich(
      TextSpan(
        children: [
          if (title != null)
            TextSpan(
              text: '$title ',
              style: TextStyle(
                fontWeight: .bold,
                color: title == 'BOT' ? context.lichessColors.fancy : context.lichessColors.brag,
              ),
            ),
          TextSpan(
            text: user?.name ?? name ?? context.l10n.sideName(side),
            style: const TextStyle(fontWeight: .bold),
          ),
        ],
      ),
      textAlign: .center,
      softWrap: true,
    );

    return TableCell(
      verticalAlignment: .top,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Column(
            children: [
              SideIndicator(side: side, size: 14),
              if (user != null)
                TapRipple(
                  onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(user!)),
                  child: nameText,
                )
              else
                nameText,
            ],
          ),
        ),
      ),
    );
  }
}
