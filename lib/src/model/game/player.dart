import 'package:deep_pick/deep_pick.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart' show AppLocalizations;
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/shogi_l10n.dart';

part 'player.freezed.dart';
part 'player.g.dart';

@Freezed(fromJson: true, toJson: true)
sealed class const Player._() with _$Player {
  const factory({
    LightUser? user,
    String? name,
    int? aiLevel,

    /// The code of the engine that plays on the server, see [engineName].
    String? aiCode,
    int? rating,
    int? ratingDiff,

    /// if true, the rating is not definitive yet
    bool? provisional,

    /// Whether the player is connected to the game websocket
    bool? onGame,

    /// Is true if the player is disconnected from the game long enough that the
    /// opponent can claim a win
    bool? isGone,
    bool? offeringDraw,
    bool? offeringRematch,
    bool? proposingTakeback,

    /// Whether the player offers to adjourn the game.
    bool? offeringPause,

    /// Whether the player offers to go on with an adjourned game.
    bool? offeringResume,

    /// Post game player analysis summary
    PlayerAnalysis? analysis,

    /// If in a tournament, whether the player has berserked or not. Null otherwise.
    bool? berserk,
  }) = _Player;

  factory fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);

  bool get isAI => aiLevel != null;

  /// The name of the engine, for a player that [isAI].
  String get engineName => aiCode == 'fs' ? 'Fairy-Stockfish' : 'YaneuraOu';

  /// Returns the name of the player, including title if available
  String fullName(AppLocalizations l10n) {
    final displayName = this.displayName(l10n);
    return user?.title != null ? '${user!.title} $displayName' : displayName;
  }

  /// Returns the name of the player, without title
  String displayName(AppLocalizations l10n) =>
      user?.name ??
      name ??
      (aiLevel != null ? l10n.engineName(engineName, aiLevel!) : l10n.anonymous);

  Player setOnGame(bool onGame) {
    final isOnGame = onGame || isAI;
    return copyWith(onGame: isOnGame, isGone: isOnGame ? false : isGone);
  }

  Player setGone(bool isGone) {
    final goneButNoAI = isGone && !isAI;
    return copyWith(isGone: goneButNoAI, onGame: goneButNoAI ? false : onGame);
  }
}

/// What the computer analysis says about the moves of a player.
@Freezed(fromJson: true, toJson: true)
sealed class const PlayerAnalysis._() with _$PlayerAnalysis {
  const factory({
    required int inaccuracies,
    required int mistakes,
    required int blunders,

    /// Average loss in hundredths of a pawn by move.
    int? acpl,
  }) = _PlayerAnalysis;

  factory fromJson(Map<String, dynamic> json) => _$PlayerAnalysisFromJson(json);

  factory fromPick(RequiredPick pick) => PlayerAnalysis(
    inaccuracies: pick('inaccuracy').asIntOrNull() ?? 0,
    mistakes: pick('mistake').asIntOrNull() ?? 0,
    blunders: pick('blunder').asIntOrNull() ?? 0,
    acpl: pick('acpl').asIntOrNull(),
  );
}

typedef PlayersAnalysis = ({PlayerAnalysis sente, PlayerAnalysis gote});
