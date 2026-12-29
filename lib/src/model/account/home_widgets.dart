import 'package:lichess_mobile/l10n/l10n.dart';

/// Enum representing the editable widgets on the home screen.
enum HomeEditableWidget(
  /// True if the widget should always be enabled and cannot be disabled.
  final bool alwaysEnabled,
) {
  /// No longer shown (the greeting is in the app bar): kept so that stored preferences listing it
  /// as disabled can still be read.
  hello(false),
  perfCards(false),
  friends(false),
  ongoingGames(true),

  /// The presets of the lobby, under the name they were first stored with.
  quickPairing(true),
  offlinePlay(false),
  training(false),
  featuredTournaments(false),
  recentGames(false);

  /// The widgets that can be shown, in the order of the home screen.
  static const shown = [
    quickPairing,
    ongoingGames,
    perfCards,
    friends,
    offlinePlay,
    training,
    featuredTournaments,
    recentGames,
  ];

  String label(AppLocalizations l10n) => switch (this) {
    HomeEditableWidget.ongoingGames => l10n.currentGames,
    HomeEditableWidget.hello => l10n.mobileHello,
    HomeEditableWidget.perfCards => l10n.yourRating,
    HomeEditableWidget.friends => l10n.friends,
    HomeEditableWidget.quickPairing => l10n.presets,
    HomeEditableWidget.offlinePlay => 'Play offline',
    HomeEditableWidget.training => 'Training',
    HomeEditableWidget.featuredTournaments => l10n.openTournaments,
    HomeEditableWidget.recentGames => l10n.mobileRecentGames,
  };
}
