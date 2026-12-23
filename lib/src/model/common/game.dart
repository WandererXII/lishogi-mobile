import 'package:lichess_mobile/l10n/l10n.dart';

/// Represents the choice of a side as a player: sente, gote or random.
enum SideChoice() {
  sente,
  random,
  gote;

  String label(AppLocalizations l10n) => switch (this) {
    SideChoice.sente => l10n.sente,
    SideChoice.random => l10n.randomColor,
    SideChoice.gote => l10n.gote,
  };
}
