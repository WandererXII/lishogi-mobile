import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'analysis_player.freezed.dart';

/// A player of the game in the chapter of a study, or of a game played on this device.
///
/// Unlike `Player` from `package:lichess_mobile/src/model/game/player.dart`,
/// this doesn't require user accounts or full game context.
@freezed
sealed class const AnalysisPlayer._() with _$AnalysisPlayer {
  const factory({required String name, required Side side, String? title, int? rating}) =
      _AnalysisPlayer;

  /// Reads the player of the given side from the tags of a chapter.
  ///
  /// Returns null if the player name is not available or is just a placeholder.
  static AnalysisPlayer? fromTags(IMap<String, String> tags, Side side) {
    final nameKey = side == .sente ? 'Sente' : 'Gote';
    final titleKey = side == .sente ? 'SenteTitle' : 'GoteTitle';
    final eloKey = side == .sente ? 'SenteElo' : 'GoteElo';

    final name = tags.get(nameKey);
    if (name == null || name == '?') return null;

    final title = tags.get(titleKey);
    final eloStr = tags.get(eloKey);
    final rating = eloStr != null ? int.tryParse(eloStr) : null;

    return AnalysisPlayer(name: name, side: side, title: title, rating: rating);
  }
}
