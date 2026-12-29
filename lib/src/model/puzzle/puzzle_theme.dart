import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/localizations.dart';
import 'package:lichess_mobile/src/styles/puzzle_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

part 'puzzle_theme.freezed.dart';

@freezed
sealed class PuzzleThemeData with _$PuzzleThemeData {
  const factory({
    required int count,
    required String? desc,
    required PuzzleThemeKey key,
    required String name,
  }) = _PuzzleThemeData;
}

enum PuzzleThemeKey(final IconData icon) {
  mix(PuzzleIcons.mix),
  advantage(PuzzleIcons.advantage),
  crushing(PuzzleIcons.crushing),
  equality(PuzzleIcons.equality),
  opening(PuzzleIcons.opening),
  middlegame(PuzzleIcons.middlegame),
  endgame(PuzzleIcons.endgame),
  oneMove(PuzzleIcons.oneMove),
  short(PuzzleIcons.short),
  long(PuzzleIcons.long),
  veryLong(Symbols.rocket_launch),
  fork(PuzzleIcons.fork),
  pin(PuzzleIcons.pin),
  sacrifice(PuzzleIcons.sacrifice),
  strikingPawn(PuzzleIcons.strikingPawn),
  joiningPawn(PuzzleIcons.joiningPawn),
  edgeAttack(Symbols.align_horizontal_right),
  tsume(PuzzleIcons.tsume),
  mate(PuzzleIcons.mate),
  mateIn1(PuzzleIcons.mate),
  mateIn3(PuzzleIcons.mate),
  mateIn5(PuzzleIcons.mate),
  mateIn7(PuzzleIcons.mate),
  mateIn9(PuzzleIcons.mate),
  lishogiGames(PuzzleIcons.playerGames),
  otherSources(Symbols.database),

  // used internally to filter out unsupported keys
  unsupported(PuzzleIcons.mix);

  PuzzleThemeL10n l10n(AppLocalizations l10n) => switch (this) {
    mix || unsupported => PuzzleThemeL10n(
      // The website calls it "Healthy mix".
      name: 'All themes',
      description: l10n.puzzleThemeHealthyMixDescription,
    ),
    advantage => PuzzleThemeL10n(
      name: l10n.puzzleThemeAdvantage,
      description: l10n.puzzleThemeAdvantageDescription,
    ),
    crushing => PuzzleThemeL10n(
      name: l10n.puzzleThemeCrushing,
      description: l10n.puzzleThemeCrushingDescription,
    ),
    equality => PuzzleThemeL10n(
      name: l10n.puzzleThemeEquality,
      description: l10n.puzzleThemeEqualityDescription,
    ),
    opening => PuzzleThemeL10n(
      name: l10n.puzzleThemeOpening,
      description: l10n.puzzleThemeOpeningDescription,
    ),
    middlegame => PuzzleThemeL10n(
      name: l10n.puzzleThemeMiddlegame,
      description: l10n.puzzleThemeMiddlegameDescription,
    ),
    endgame => PuzzleThemeL10n(
      name: l10n.puzzleThemeEndgame,
      description: l10n.puzzleThemeEndgameDescription,
    ),
    oneMove => PuzzleThemeL10n(
      name: l10n.puzzleThemeOneMove,
      description: l10n.puzzleThemeOneMoveDescription,
    ),
    short => PuzzleThemeL10n(
      name: l10n.puzzleThemeShort,
      description: l10n.puzzleThemeShortDescription,
    ),
    long => PuzzleThemeL10n(
      name: l10n.puzzleThemeLong,
      description: l10n.puzzleThemeLongDescription,
    ),
    veryLong => PuzzleThemeL10n(
      name: l10n.puzzleThemeVeryLong,
      description: l10n.puzzleThemeVeryLongDescription,
    ),
    fork => PuzzleThemeL10n(
      name: l10n.puzzleThemeFork,
      description: l10n.puzzleThemeForkDescription,
    ),
    pin => PuzzleThemeL10n(name: l10n.puzzleThemePin, description: l10n.puzzleThemePinDescription),
    sacrifice => PuzzleThemeL10n(
      name: l10n.puzzleThemeSacrifice,
      description: l10n.puzzleThemeSacrificeDescription,
    ),
    strikingPawn => PuzzleThemeL10n(
      name: l10n.puzzleThemeStrikingPawn,
      description: l10n.puzzleThemeStrikingPawnDescription,
    ),
    joiningPawn => PuzzleThemeL10n(
      name: l10n.puzzleThemeJoiningPawn,
      description: l10n.puzzleThemeJoiningPawnDescription,
    ),
    edgeAttack => PuzzleThemeL10n(
      name: l10n.puzzleThemeEdgeAttack,
      description: l10n.puzzleThemeEdgeAttackDescription,
    ),
    tsume => PuzzleThemeL10n(
      name: l10n.puzzleThemeTsume,
      description: l10n.puzzleThemeTsumeDescription,
    ),
    mate => PuzzleThemeL10n(
      name: l10n.puzzleThemeMate,
      description: l10n.puzzleThemeMateDescription,
    ),
    mateIn1 => PuzzleThemeL10n(
      name: l10n.puzzleThemeMateIn1,
      description: l10n.puzzleThemeMateIn1Description,
    ),
    mateIn3 => PuzzleThemeL10n(
      name: l10n.puzzleThemeMateIn3,
      description: l10n.puzzleThemeMateIn3Description,
    ),
    mateIn5 => PuzzleThemeL10n(
      name: l10n.puzzleThemeMateIn5,
      description: l10n.puzzleThemeMateIn5Description,
    ),
    mateIn7 => PuzzleThemeL10n(
      name: l10n.puzzleThemeMateIn7,
      description: l10n.puzzleThemeMateIn7Description,
    ),
    mateIn9 => PuzzleThemeL10n(
      name: l10n.puzzleThemeMateIn9,
      description: l10n.puzzleThemeMateIn9Description,
    ),
    lishogiGames => PuzzleThemeL10n(
      name: l10n.puzzleThemeLishogiGames,
      description: l10n.puzzleThemeLishogiGamesDescription,
    ),
    otherSources => PuzzleThemeL10n(
      name: l10n.puzzleThemeOtherSources,
      description: l10n.puzzleThemeOtherSourcesDescription,
    ),
  };
}

final IMap<String, PuzzleThemeKey> puzzleThemeNameMap = IMap(PuzzleThemeKey.values.asNameMap());

typedef PuzzleThemeCategory = (String, List<PuzzleThemeKey>);

final puzzleThemeCategoriesProvider = Provider<IList<PuzzleThemeCategory>>((Ref ref) {
  final l10n = ref.watch(localizationsProvider);

  return IList([
    (l10n.strings.puzzleRecommended, [.mix]),
    (l10n.strings.puzzlePhases, [.opening, .middlegame, .endgame]),
    (
      l10n.strings.puzzleMotifs,
      [.tsume, .fork, .pin, .sacrifice, .strikingPawn, .joiningPawn, .edgeAttack],
    ),
    (l10n.strings.puzzleMates, [.mate, .mateIn1, .mateIn3, .mateIn5, .mateIn7, .mateIn9]),
    (l10n.strings.puzzleGoals, [.equality, .advantage, .crushing, .mate]),
    (l10n.strings.puzzleLengths, [.oneMove, .short, .long, .veryLong]),
    (l10n.strings.puzzleOrigin, [.lishogiGames, .otherSources]),
  ]);
}, name: 'PuzzleThemeCategoriesProvider');

class const PuzzleThemeL10n({required final String name, required final String description});
