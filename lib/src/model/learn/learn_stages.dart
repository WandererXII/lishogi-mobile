import 'package:collection/collection.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/learn/learn_assert.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_shapes.dart';
import 'package:meta/meta.dart';

/// The learn stages, ported from `ui/learn/src/stages/*.ts` of lishogi.
///
/// Keep the order and the content in sync with the website: progress is stored per stage key and
/// level id there too, see [LearnStage.levelId]. The introduction has another order and one more level,
/// which is why its levels have explicit ids.

/// All the categories, in display order.
final IList<LearnCategory> learnCategories = IList([
  LearnCategory(
    key: 'theIntroduction',
    name: (l10n) => l10n.learnTheIntroduction,
    stages: IList([_introduction]),
  ),
  LearnCategory(
    key: 'shogiPieces',
    name: (l10n) => l10n.learnShogiPieces,
    stages: IList([_king, _gold, _silver, _knight, _lance, _bishop, _rook, _pawn]),
  ),
  LearnCategory(
    key: 'fundamentals',
    name: (l10n) => l10n.learnFundamentals,
    stages: IList([_capture, _drop, _protection, _checkInOne, _outOfCheck, _mateInOne]),
  ),
  LearnCategory(
    key: 'intermediate',
    name: (l10n) => l10n.learnIntermediate,
    stages: IList([_setup, _repetition]),
  ),
  LearnCategory(key: 'advanced', name: (l10n) => l10n.learnAdvanced, stages: IList([_value])),
]);

/// All the stages, in display order.
final IList<LearnStage> learnStages = learnCategories.expand((c) => c.stages).toIList();

/// The stage with the given [key], if any.
@visibleForTesting
LearnStage? learnStageByKey(String key) => learnStages.firstWhereOrNull((s) => s.key == key);

final _introduction = LearnStage(
  key: 'introduction',
  title: (l10n) => l10n.learnTheIntroduction,
  subtitle: (l10n) => l10n.learnIntroBasics,
  intro: (l10n) => l10n.learnIntroIntro,
  complete: (l10n) => l10n.learnIntroCompleteTwo,
  levels: IList([
    LearnLevel(
      id: 1,
      isPieceChoice: true,
      // The rest of the text says where the setting is on the website.
      goal: (l10n) => l10n.learnChoosePieceDesign.split('\n').first,
      sfen: '9/9/9/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b -',
      nbMoves: 1,
      success: always,
    ),
    LearnLevel(
      id: kFirstLocalLearnLevelId,
      isGuided: true,
      goal: (l10n) =>
          'Players take turns, and black (sente) begins. Your pieces point up, those of your opponent '
          'point down. Tap your pawn, then the square in front of it.',
      nextGoals: [
        (l10n) => 'Your turn again. Move onto a piece of your opponent to capture it.',
        (l10n) =>
            'Captured pieces are yours to drop back on the board. Drop the gold in front of the king: '
            'it cannot escape. This is checkmate, and it wins the game!',
      ].lock,
      sfen: '4k4/9/4P1p2/2g6/9/9/2P6/9/4K4 b -',
      nbMoves: 3,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: all([
        onPly(0, [arrow('7g', '7f')]),
        onPly(2, [arrow('7f', '7e')]),
        onPly(4, [handArrow(.gold, '5b')]),
      ]),
      scenario: scenario(['7g7f', '7d7e', '7f7e', '3c3d', 'G*5b'], first: .sente),
    ),
    LearnLevel(
      id: 3,
      goal: (l10n) =>
          'This is how every game begins. The first player is called sente, or black, and the second '
          'one gote, or white. Make any move as sente to continue.',
      sfen: 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b -',
      nbMoves: 1,
      success: always,
    ),
    LearnLevel(
      id: 2,
      goal: (l10n) =>
          'The three rows farthest from you are the promotion zone. Most pieces can promote there: they '
          'flip over and become stronger. Move the pawn and promote it.',
      sfen: '9/9/9/4P4/9/9/9/9/9 b -',
      nbMoves: 1,
      success: always,
      shapes: initial([arrow('5d', '5c')]),
      highlights: promotionZoneSquares,
    ),
  ]),
);

final _king = LearnStage(
  key: 'king',
  title: (l10n) => l10n.learnTheKing,
  subtitle: (l10n) => l10n.learnTheMostImportantPiece,
  intro: (l10n) => l10n.learnKingIntro,
  complete: (l10n) => l10n.learnKingComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnTheKingIsSlow,
      sfen: '9/9/9/9/9/9/3K5/9/9 b -',
      nbMoves: 3,
      success: obstaclesCaptured,
      shapes: initial([arrow('6g', '6f'), arrow('6f', '6e'), arrow('6e', '5d')]),
      obstacles: '5d',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStars,
      sfen: '9/9/9/5K3/9/9/9/9/9 b -',
      nbMoves: 4,
      success: obstaclesCaptured,
      obstacles: '6c 5b 4c 4b',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnKingSummary,
      sfen: '9/9/9/9/4K4/9/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5c',
      highlights: initial(pieceMoves(.king, '5e')),
    ),
  ]),
);

final _gold = LearnStage(
  key: 'gold',
  title: (l10n) => l10n.learnTheGold,
  subtitle: (l10n) => l10n.learnItMovesInAnyDirectionExceptDiagonallyBack,
  intro: (l10n) => l10n.learnGoldIntro,
  complete: (l10n) => l10n.learnGoldComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStars,
      sfen: '9/9/9/9/9/4G4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '4d',
      shapes: initial([arrow('5f', '5e'), arrow('5e', '4d')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheFewerMoves,
      sfen: '9/9/9/9/1G7/9/9/9/9 b -',
      nbMoves: 4,
      success: obstaclesCaptured,
      obstacles: '8g 8f 7g 6f',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheFewerMoves,
      sfen: '9/9/9/9/9/9/9/9/3G5 b -',
      nbMoves: 8,
      success: obstaclesCaptured,
      obstacles: '6h 7g 8f 8e 7d 6c 6d 5d',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGoldDoesntPromote,
      sfen: '9/9/9/6G2/9/9/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '2c 3b',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGoldSummary,
      sfen: '9/9/9/9/9/4G4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.gold, '5f')),
    ),
  ]),
);

final _silver = LearnStage(
  key: 'silver',
  title: (l10n) => l10n.learnTheSilver,
  subtitle: (l10n) => l10n.learnItMovesEitherForwardOrDiagonallyBack,
  intro: (l10n) => l10n.learnSilverIntro,
  complete: (l10n) => l10n.learnSilverComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStars,
      sfen: '9/9/9/9/9/4S4/9/9/9 b -',
      nbMoves: 4,
      success: obstaclesCaptured,
      obstacles: '5e 6d 8f',
      shapes: initial([arrow('5f', '5e'), arrow('5e', '6d'), arrow('6d', '7e'), arrow('7e', '8f')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStars,
      sfen: '9/9/9/4S4/9/9/9/9/9 b -',
      nbMoves: 5,
      success: obstaclesCaptured,
      obstacles: '4e 5f 6g 5h 4i',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheFewerMoves,
      sfen: '9/9/9/9/3S5/6S2/9/9/9 b -',
      nbMoves: 5,
      success: obstaclesCaptured,
      obstacles: '6f 6g 5f 3e 2f',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnSilverPromotion,
      sfen: '9/9/9/6S2/9/9/9/9/9 b -',
      nbMoves: 3,
      success: obstaclesCaptured,
      obstacles: '5d 4d 4c',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnSilverSummary,
      sfen: '9/9/9/9/9/4S4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.silver, '5f')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPsilverSummary,
      sfen: '9/9/9/9/9/4+S4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.promotedsilver, '5f')),
    ),
  ]),
);

final _knight = LearnStage(
  key: 'knight',
  title: (l10n) => l10n.learnTheKnight,
  subtitle: (l10n) => l10n.learnItMovesInAnLShape,
  intro: (l10n) => l10n.learnKnightIntro,
  complete: (l10n) => l10n.learnKnightComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnKnightsHaveAFancyWay,
      sfen: '9/9/9/9/9/9/9/9/1N7 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '7g 8e',
      shapes: initial([arrow('8i', '7g'), arrow('7g', '8e')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnKnightPromotion,
      sfen: '9/9/9/9/9/9/9/1N7/9 b -',
      nbMoves: 5,
      success: obstaclesCaptured,
      obstacles: '7f 8d 7b 6b 6c',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnKnightSummary,
      sfen: '9/9/9/9/9/4N4/9/9/9 b -',
      nbMoves: 1,
      success: obstaclesCaptured,
      obstacles: '4d',
      highlights: initial(pieceMoves(.knight, '5f')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPknightSummary,
      sfen: '9/9/9/9/9/4+N4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.promotedknight, '5f')),
    ),
  ]),
);

final _lance = LearnStage(
  key: 'lance',
  title: (l10n) => l10n.learnTheLance,
  subtitle: (l10n) => l10n.learnItMovesStraightForward,
  intro: (l10n) => l10n.learnLanceIntro,
  complete: (l10n) => l10n.learnLanceComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnLancesAreStraighforward,
      sfen: '9/9/9/9/9/9/9/9/4L4 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5g 5d',
      shapes: initial([arrow('5i', '5g'), arrow('5g', '5d')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnLancePromotion,
      sfen: '9/9/9/9/9/9/9/9/L7L b -',
      nbMoves: 4,
      success: obstaclesCaptured,
      obstacles: '9b 8a 1b 2a',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnLanceSummary,
      sfen: '9/9/9/9/9/4L4/9/9/9 b -',
      nbMoves: 1,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.lance, '5f')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPlanceSummaryTwo,
      sfen: '9/9/9/9/9/4+L4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.promotedlance, '5f')),
    ),
  ]),
);

final _bishop = LearnStage(
  key: 'bishop',
  title: (l10n) => l10n.learnTheBishop,
  subtitle: (l10n) => l10n.learnItMovesDiagonally,
  intro: (l10n) => l10n.learnBishopIntro,
  complete: (l10n) => l10n.learnBishopComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStars,
      sfen: '9/9/9/9/9/9/6B2/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '6d 8f',
      shapes: initial([arrow('3g', '6d'), arrow('6d', '8f')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnEhThereIsNoPiece,
      sfen: '9/9/9/9/9/9/9/9/9 b B',
      nbMoves: 7,
      success: obstaclesCaptured,
      obstacles: '8h 7i 7e 5i 5g 4h',
      shapes: initial([handCircle(.bishop), circle('5e'), arrow('5e', '8h')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnBishopPromotion,
      sfen: '9/9/9/9/9/9/2B6/9/9 b -',
      nbMoves: 3,
      success: obstaclesCaptured,
      obstacles: '2b 3b 8g',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnBishopSummary,
      sfen: '9/9/9/9/4B4/9/9/9/9 b -',
      nbMoves: 1,
      success: obstaclesCaptured,
      obstacles: '9i',
      highlights: initial(pieceMoves(.bishop, '5e')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnHorseSummary,
      sfen: '9/9/9/9/4+B4/9/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '8b 8c',
      highlights: initial(pieceMoves(.horse, '5e')),
    ),
  ]),
);

final _rook = LearnStage(
  key: 'rook',
  title: (l10n) => l10n.learnTheRook,
  subtitle: (l10n) => l10n.learnItMovesInStraightLines,
  intro: (l10n) => l10n.learnRookIntro,
  complete: (l10n) => l10n.learnRookComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnRookGoal,
      sfen: '9/9/9/9/9/9/9/4R4/9 b -',
      nbMoves: 1,
      success: obstaclesCaptured,
      obstacles: '5d',
      shapes: initial([arrow('5h', '5d')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGrabAllTheStarsRemember,
      sfen: '9/9/9/9/9/9/9/9/9 b R',
      nbMoves: 3,
      success: obstaclesCaptured,
      obstacles: '7g 3g',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnRookPromotion,
      sfen: '9/7R1/9/9/9/9/9/9/9 b -',
      nbMoves: 4,
      success: obstaclesCaptured,
      obstacles: '2h 3i 3b 4c',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnRookSummary,
      sfen: '9/9/9/9/4R4/9/9/9/9 b -',
      nbMoves: 1,
      success: obstaclesCaptured,
      obstacles: '5i',
      highlights: initial(pieceMoves(.rook, '5e')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDragonSummaryTwo,
      sfen: '9/9/9/9/4+R4/9/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5b 6c',
      highlights: initial(pieceMoves(.dragon, '5e')),
    ),
  ]),
);

final _pawn = LearnStage(
  key: 'pawn',
  title: (l10n) => l10n.learnThePawn,
  subtitle: (l10n) => l10n.learnItMovesForwardOnly,
  intro: (l10n) => l10n.learnPawnIntro,
  complete: (l10n) => l10n.learnPawnComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnPawnsMoveOneSquareOnly,
      sfen: '9/9/9/9/9/9/2P6/9/9 b -',
      nbMoves: 3,
      success: obstaclesCaptured,
      obstacles: '7d',
      shapes: initial([arrow('7g', '7f'), arrow('7f', '7e'), arrow('7e', '7d')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPawnPromotion,
      sfen: '9/9/9/9/9/9/6P2/9/9 b -',
      nbMoves: 5,
      success: obstaclesCaptured,
      obstacles: '2c',
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPawnSummary,
      sfen: '9/9/9/9/9/4P4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.pawn, '5f')),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTokinSummary,
      sfen: '9/9/9/9/9/4+P4/9/9/9 b -',
      nbMoves: 2,
      success: obstaclesCaptured,
      obstacles: '5d',
      highlights: initial(pieceMoves(.tokin, '5f')),
    ),
  ]),
);

final _capture = LearnStage(
  key: 'capture',
  title: (l10n) => l10n.learnCapture,
  subtitle: (l10n) => l10n.learnTakeTheEnemyPieces,
  intro: (l10n) => l10n.learnCaptureIntro,
  complete: (l10n) => l10n.learnCaptureComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPieces,
      sfen: '9/4n4/9/9/4p4/9/9/4L4/9 b -',
      nbMoves: 2,
      success: extinct(.gote),
      failure: anyCapture,
      shapes: initial([arrow('5h', '5e'), arrow('5e', '5b')]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/9/4nr3/4G4/9/9/9/9/9 b -',
      nbMoves: 2,
      success: extinct(.gote),
      failure: anyCapture,
      shapes: initial([arrow('4c', '5c', .red)]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/9/9/4p4/9/4B1s2/5g3/9/9 b -',
      nbMoves: 4,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/3spg3/3p1p3/4N4/9/9/9/9/9 b -',
      nbMoves: 5,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/4r1s2/5n3/3R1b3/9/9/9/9/9 b -',
      nbMoves: 6,
      success: extinct(.gote),
      failure: anyCapture,
      shapes: onDest('4d', [handCircle(.bishop)]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/5l+p2/4S4/4pp3/9/9/9/9/9 b -',
      nbMoves: 7,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
  ]),
);

final _drop = LearnStage(
  key: 'drop',
  title: (l10n) => l10n.learnPieceDrops,
  subtitle: (l10n) => l10n.learnReuseCapturedPieces,
  intro: (l10n) => l10n.learnDropIntro,
  complete: (l10n) => l10n.learnCaptureComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnCapturedPiecesCanBeDropped,
      sfen: '9/9/8r/4n4/9/9/4L4/9/9 b -',
      nbMoves: 3,
      success: extinct(.gote),
      failure: anyCapture,
      shapes: onDest('5d', [handArrow(.knight, '2e')]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDropLimitations,
      sfen: '9/9/9/9/3nbl3/9/9/9/9 b P',
      nbMoves: 6,
      success: extinct(.gote),
      failure: anyCapture,
      shapes: all([
        initial([
          circle('9a', .red),
          circle('8a', .red),
          circle('7a', .red),
          circle('6a', .red),
          circle('5a', .red),
          circle('4a', .red),
          circle('3a', .red),
          circle('2a', .red),
          circle('1a', .red),
          circle('4e', .red),
          circle('5e', .red),
          circle('6e', .red),
          handArrow(.pawn, '5f'),
        ]),
      ]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/9/9/2g1s4/9/9/9/6N2/9 b - 1',
      nbMoves: 4,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/5p3/4Gl3/9/9/5g3/9/9/9 b - 1',
      nbMoves: 4,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '4n4/s3g4/8g/9/4B4/9/9/9/9 b - 1',
      nbMoves: 7,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/3rn4/5S3/3lp4/9/7b1/9/9/9 b - 1',
      nbMoves: 7,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeTheEnemyPiecesAndDontLoseYours,
      sfen: '9/9/2n1r1b2/9/3s1g1R1/9/9/9/9 b - 1',
      nbMoves: 8,
      success: extinct(.gote),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnYouCannotHaveTwoUnpromotedPawns,
      sfen: '9/9/4s4/9/9/9/2PP1PP2/9/9 b P 1',
      nbMoves: 4,
      success: extinct(.gote),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnYouCannotHaveTwoUnpromotedPawns,
      sfen: '9/4G4/1n2p2b1/9/9/1+P5P1/9/9/9 b - 1',
      nbMoves: 5,
      success: extinct(.gote),
      shapes: initial([arrow('5b', '5c')]),
    ),
  ]),
);

final _protection = LearnStage(
  key: 'protection',
  title: (l10n) => l10n.learnProtection,
  subtitle: (l10n) => l10n.learnKeepYourPiecesSafe,
  intro: (l10n) => l10n.learnProtectionIntro,
  complete: (l10n) => l10n.learnProtectionComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnEscape,
      sfen: '9/1r7/9/9/9/2PP5/Pp7/1B7/LNS6 b - 1',
      nbMoves: 1,
      success: not(anyCapture),
      failure: anyCapture,
      shapes: initial([arrow('8g', '8h', .red)]),
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnEscape,
      sfen: '9/9/9/9/7Pb/9/8P/6+p2/3S3RL b - 1',
      nbMoves: 1,
      success: not(anyCapture),
      failure: anyCapture,
      failureReply: captureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnNoEscape,
      sfen: '9/9/2n6/2r6/4P4/2S6/1PBP5/2R6/9 b - 1',
      nbMoves: 3,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      shapes: all([
        initial([arrow('7d', '7f', .red), arrow('7h', '7g')]),
        onSuccess([arrow('7h', '7f')]),
      ]),
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMakeSureAllSafe,
      sfen: '9/9/6b2/7R1/9/9/1P7/1S7/9 b - 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      shapes: all([
        initial([arrow('3c', '2d', .red), arrow('3c', '8h', .red)]),
        onSuccess([arrow('2h', '8h')]),
      ]),
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMakeSureAllSafe,
      sfen: '9/9/6n2/9/9/5Pp2/6N2/9/9 b - 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMakeSureAllSafe,
      sfen: '9/9/7+P1/6s2/5N3/9/9/9/9 b - 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMakeSureAllSafe,
      sfen: '9/9/9/9/9/9/5G3/9/3+bS4 b - 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMakeSureAllSafe,
      sfen: '9/9/9/9/3n5/9/2PPS4/3R5/9 b - 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDontForgetYouCanDropToDefend,
      sfen: '9/9/4S4/9/4r4/9/4G4/9/9 b L 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDontForgetYouCanDropToDefend,
      sfen: '9/9/9/9/9/3B5/7S1/9/3G3r1 b NLP 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDontLetThemTakeAnyUndefendedPiece,
      sfen: '9/9/9/9/9/9/4P4/4G4/2S2+r3 b NLP 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDontLetThemTakeAnyUndefendedPiece,
      sfen: '9/9/9/9/7S1/7+b1/9/5G3/9 b NLP 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDontLetThemTakeAnyUndefendedPiece,
      sfen: '8l/9/9/7n1/8P/8L/6PP1/6S2/7N1 b LP 1',
      nbMoves: 1,
      success: not(unprotectedCapture),
      failure: unprotectedCapture,
      failureReply: unprotectedCaptureReply,
    ),
  ]),
);

final _checkInOne = LearnStage(
  key: 'check1',
  title: (l10n) => l10n.learnCheckInOne,
  subtitle: (l10n) => l10n.learnAttackTheOpponentsKing,
  intro: (l10n) => l10n.learnCheckInOneIntro,
  complete: (l10n) => l10n.learnCheckInOneComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnCheckInOneGoal,
      sfen: '5R3/4Ssk2/5p3/9/7L1/9/9/9/9 b r2b4g2s4n3l17p 3',
      nbMoves: 1,
      success: check(.gote),
      failure: not(check(.gote)),
      shapes: initial([arrow('4a', '2a')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnCheckInOneGoal,
      sfen: '3g5/2rk1g3/pps2pppp/2S6/9/9/9/9/9 b G 1',
      nbMoves: 1,
      success: check(.gote),
      failure: not(check(.gote)),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnCheckInOneGoal,
      sfen: '9/9/9/2B2r3/9/4L4/9/9/7k1 b - 1',
      nbMoves: 1,
      success: check(.gote),
      failure: not(check(.gote)),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnCheckInOneGoal,
      sfen: '5+B2s/7k1/7N1/6Ss1/9/9/9/9/9 b r2b4g2s4n3l17p 1',
      nbMoves: 1,
      success: check(.gote),
      failure: not(check(.gote)),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnCheckInOneGoal,
      sfen: '6snl/4+Rgk2/5pppp/9/9/9/9/9/9 b GSr2b2g2s3n3l14p 1',
      nbMoves: 1,
      success: check(.gote),
      failure: not(check(.gote)),
    ),
  ]),
);

final _outOfCheck = LearnStage(
  key: 'outOfCheck',
  title: (l10n) => l10n.learnOutOfCheck,
  subtitle: (l10n) => l10n.learnDefendYourKing,
  intro: (l10n) => l10n.learnOutOfCheckIntro,
  complete: (l10n) => l10n.learnOutOfCheckComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnIfYourKingIsAttacked,
      sfen: '9/9/9/9/4r4/9/9/9/4K4 b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: all([
        initial([arrow('5e', '5i', .red)]),
        checkShapes,
      ]),
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnEscapeWithTheKing,
      sfen: '9/9/9/9/9/9/9/2s1r4/3K5 b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheKingCannotEscapeButBlock,
      sfen: '9/9/9/9/9/9/6PPP/4+r2K1/6SNL b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheKingCannotEscapeButBlock,
      sfen: '9/9/9/9/9/9/6PPP/5+r1K1/7NL b G 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheKingCannotEscapeButBlock,
      sfen: '9/9/9/9/5b3/9/6B1P/8K/6sNL b P 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnYouCanGetOutOfCheckByTaking,
      sfen: '9/9/9/9/9/9/6PPp/5+p1KP/5GbNL b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGetOutOfCheck,
      sfen: '9/9/9/9/9/9/3Ss4/3s5/3K5 b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGetOutOfCheck,
      sfen: '9/9/9/7p1/8b/4sPK2/6g2/9/9 b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGetOutOfCheck,
      sfen: '9/9/9/6n2/6p2/5Ks2/9/4r4/9 b - 1',
      nbMoves: 1,
      success: not(check(.sente)),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGetOutOfCheck,
      sfen: '9/9/9/9/8P/8l/7P1/6rSK/7NL b P 1',
      nbMoves: 1,
      success: every([not(check(.sente)), not(playerPieceOn(.pawn, '1g'))]),
      failure: always,
      shapes: all([
        checkShapes,
        onUsi('P*1g', [circle('1e', .red), circle('1g', .red)]),
      ]),
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnWatchOutForYourOpponentsReply,
      sfen: '9/9/9/9/9/4b4/PPG6/LS7/K4r3 b L 1',
      nbMoves: 1,
      success: every([not(unprotectedCapture), not(check(.sente))]),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnWatchOutForYourOpponentsReply,
      sfen: '9/9/9/9/9/5+bn2/5GPPP/6SK1/5G1NL b g 1',
      nbMoves: 1,
      success: every([not(check(.sente)), sideOn(.sente, '3f')]),
      failure: always,
      shapes: checkShapes,
      offerIllegalMoves: true,
      failureReply: _goldDropBehindTheKing,
    ),
  ]),
);

final _mateInOne = LearnStage(
  key: 'checkmate1',
  title: (l10n) => l10n.learnMateInOne,
  subtitle: (l10n) => l10n.learnDefeatTheOpponentsKing,
  intro: (l10n) => l10n.learnMateInOneIntro,
  complete: (l10n) => l10n.learnMateInOneComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnToWinInShogi,
      sfen: '6k2/9/6P2/9/9/9/9/9/9 b G2r2b3g4s4n4l17p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      shapes: initial([handCircle(.gold)]),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDropsCommonDeliverMate,
      sfen: '7k1/9/7S1/9/9/9/9/9/9 b S2r2b4g2s4n4l18p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '7nk/7bl/9/9/6N2/9/9/9/9 b 2rb4g4s2n3l18p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '4R3G/7k1/6ppp/9/9/9/9/9/9 b r2b3g4s4n4l15p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '7kl/7s1/6PSp/9/9/9/9/9/9 b 2r2b4g2s4n3l16p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '9/5n2+B/5pk2/9/7+R1/9/9/9/9 b rb4g4s3n4l17p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '5k3/6s2/5NB2/9/9/9/9/9/9 b 2rb4g3s3n4l18p 2',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '4R3l/6g1k/5gsp1/6p1P/9/9/9/9/8L b r2b2g3s4n2l15p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnChooseYourPieceCarefully,
      sfen: '8l/6S1k/9/9/8g/9/9/9/9 b GS2r2b2g2s4n3l18p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnChooseYourPieceCarefully,
      sfen: '8l/7k1/7pb/7N1/9/9/9/9/9 b RGrb3g4s3n3l17p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnChooseYourPieceCarefully,
      sfen: '8l/6+Rgk/7pp/9/9/9/9/9/9 b GSr2b2g3s4n3l16p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMateWithADroppedPawnIs,
      sfen: '7+P1/8g/7pk/9/7Sp/9/9/9/9 b LP2r2b3g3s4n3l14p 1',
      nbMoves: 1,
      success: every([checkmate, not(playerPieceOn(.pawn, '1d'))]),
      failure: any([not(checkmate), playerPieceOn(.pawn, '1d')]),
      shapes: initial([handCircle(.pawn, .red), handCircle(.lance)]),
      offerIllegalMoves: true,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnMateWithAPushedPawnIs,
      sfen: '7+P1/8g/7pk/9/7SP/9/9/9/9 b 2r2b3g3s4n4l15p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '8l/5BSk1/6p1P/9/9/9/9/9/9 b 2rb4g3s4n3l16p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '5lk2/8R/5Ps2/6N2/6L2/9/9/9/9 b r2b4g3s3n2l17p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAttackYourOpponentsKing,
      sfen: '2R3gkl/3R3s1/7p1/7Np/9/9/9/9/9 b 2b3g3s3n3l16p 1',
      nbMoves: 1,
      success: checkmate,
      failure: not(checkmate),
      failureReply: randomReply,
    ),
  ]),
);

final _setup = LearnStage(
  key: 'setup',
  title: (l10n) => l10n.learnBoardSetup,
  subtitle: (l10n) => l10n.learnHowTheGameStarts,
  intro: (l10n) => l10n.learnBoardSetupIntro,
  complete: (l10n) => l10n.learnBoardSetupComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnThisIsTheInitialPosition,
      sfen: 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1',
      nbMoves: 1,
      success: always,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnFirstPlaceTheKing,
      sfen: '4k4/9/9/9/9/9/9/6K2/9 b RB2G2S2N2L9Prb2g2s2n2l9p 1',
      nbMoves: 2,
      success: playerPieceOn(.king, '5i'),
      shapes: initial([circle('5i')]),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDropAGold,
      sfen: '4k4/9/9/9/9/9/9/9/4K4 b RB2G2S2N2L9Prb2g2s2n2l9p 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: all([
        initial([circle('6i')]),
        onPly(2, [circle('4i')]),
      ]),
      scenario: scenario(['G*6i', 'G*4a', 'G*4i', 'G*6a'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnThenPlaceASilver,
      sfen: '3gkg3/9/9/9/9/9/9/9/3GKG3 b RB2S2N2L9Prb2s2n2l9p 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: initial([circle('7i')]),
      scenario: scenario(['S*7i', 'S*7a', 'S*3i', 'S*3a'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDropTheKnights,
      sfen: '2sgkgs2/9/9/9/9/9/9/9/2SGKGS2 b RB2N2L9Prb2n2l9p 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario(['N*8i', 'N*2a', 'N*2i', 'N*8a'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnDropTheLances,
      sfen: '1nsgkgsn1/9/9/9/9/9/9/9/1NSGKGSN1 b RB2L9Prb2l9p 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario(['L*9i', 'P*1c', 'L*1i', 'P*2c'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPlaceTheBishopThenRook,
      sfen: '1nsgkgsn1/9/7pp/9/9/9/9/9/LNSGKGSNL b RB9Prb2l7p 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario(['B*8h', 'P*3c', 'R*2h', 'P*4c'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPlaceThePawns,
      sfen: '1nsgkgsn1/9/5pppp/9/9/9/9/1B5R1/LNSGKGSNL b 9Prb2l5p 1',
      nbMoves: 17,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: all([
        initial([circle('5g')]),
        onPly(2, [circle('6g')]),
        onPly(4, [circle('4g')]),
        onPly(6, [circle('7g')]),
        onPly(8, [circle('3g')]),
        onPly(10, [circle('8g')]),
        onPly(12, [circle('2g')]),
        onPly(14, [circle('9g')]),
        onPly(16, [circle('1g')]),
      ]),
      scenario: scenario([
        'P*5g',
        'P*5c',
        'P*6g',
        'P*6c',
        'P*4g',
        'P*7c',
        'P*7g',
        'P*8c',
        'P*3g',
        'P*9c',
        'P*8g',
        'L*1a',
        'P*2g',
        'L*9a',
        'P*9g',
        'B*2b',
        'P*1g',
        'R*8b',
      ], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPushingThe3rdPawn,
      sfen: 'lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: initial([arrow('7g', '7f')]),
      scenario: scenario(['7g7f'], first: .sente),
    ),
  ]),
);

final _repetition = LearnStage(
  key: 'repetition',
  title: (l10n) => l10n.learnRepetition,
  subtitle: (l10n) => l10n.learnFourfoldRepetitionIsADrawExcept,
  intro: (l10n) => l10n.learnRepetitionIntro,
  complete: (l10n) => l10n.learnRepetitionComplete,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnIfTheSamePositionOccurs,
      sfen: '9/9/9/9/k8/9/+p8/3+p5/K8 b - 1',
      nbMoves: 12,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: all([
        onPly(0, [label('5e', '1')]),
        onPly(4, [label('5e', '2')]),
        onPly(8, [label('5e', '3')]),
        onPly(12, [label('5e', '4')]),
      ]),
      scenario: scenario([
        '9i8i',
        '9e8e',
        '8i9i',
        '8e9e',
        '9i8i',
        '9e8e',
        '8i9i',
        '8e9e',
        '9i8i',
        '9e8e',
        '8i9i',
        '8e9e',
      ], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnPerpetualCheckIsALoss,
      sfen: '3k5/9/1s+P+P+P4/9/P2+b5/KP7/1+b7/9/9 b -',
      nbMoves: 12,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario([
        '9f8e',
        '8g7f',
        '8e9f',
        '7f8g',
        '9f8e',
        '8g7f',
        '8e9f',
        '7f8g',
        '9f8e',
        '8g7f',
        '8e9f',
        '7f8g',
      ], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnBoardFlippedFindBestMove,
      sfen: '3k5/9/1s+P+P+P4/9/P2+b5/KP+b6/9/9/9 w -',
      nbMoves: 3,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario(['7f8g', '9f8e', '6e7f'], first: .gote),
      failureReply: randomReply,
    ),
  ]),
);

final _value = LearnStage(
  key: 'value',
  title: (l10n) => l10n.learnPieceValue,
  subtitle: (l10n) => l10n.learnEvaluatePieceStrength,
  intro: (l10n) => l10n.learnPieceValueIntroNew,
  complete: (l10n) => l10n.learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined,
  levels: IList([
    LearnLevel(
      goal: (l10n) => l10n.learnPawnsAreTheLeastValuable,
      sfen: '9/9/3pl4/2n1+R4/9/9/9/9/9 b - 1',
      nbMoves: 1,
      success: sideOn(.sente, '7d'),
      failure: always,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnKnightSilverGold,
      sfen: '9/9/4ns3/4S4/3g5/9/9/9/9 b - 1',
      nbMoves: 1,
      success: sideOn(.sente, '4c'),
      failure: always,
      failureReply: unprotectedCaptureReply,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnGoldBishopRook,
      sfen: '9/9/9/5gb2/4p+Bn2/4srl2/4gs3/9/9 b - 1',
      nbMoves: 1,
      success: sideOn(.sente, '4f'),
      failure: always,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTakeAllThePiecesStartingFromTheMost,
      sfen: '9/9/9/3lg4/9/3+R1n3/2r1bp3/2s6/9 b - 1',
      nbMoves: 11,
      success: extinct(.gote),
      failure: _capturedOutOfOrder,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnAnExchangeIs,
      sfen: '9/6k2/3p2g2/3s5/7N1/9/9/3R5/9 b - 1',
      nbMoves: 1,
      success: sideOn(.sente, '3c'),
      failure: always,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTheOpponentJustGaveAway,
      sfen: '7k1/3r5/6+P+P+P/9/P3n4/2N6/2P6/2K6/L8 b 2g 1',
      nbMoves: 2,
      success: scenarioSuccess,
      failure: scenarioFailure,
      scenario: scenario(['6b6h+', '7h8g'], first: .gote),
      failureReply: _forkingGoldDrop,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnYourKingsValueIsInfinite,
      sfen: '7k1/9/6+P+P+P/9/Pg2n4/2N6/1KP6/3+r5/L2G5 b g 1',
      nbMoves: 1,
      success: playerPieceOn(.tokin, '2b'),
      failure: not(playerPieceOn(.tokin, '2b')),
      shapes: failureReplyShape,
      failureReply: _kingEscapeOrGoldDrop,
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnTwoGeneralsAreBetter,
      sfen: 'l6rl/2k3g2/2ppps3/pp3pp2/2P4pp/P1BP1P3/1P2P1PPP/2S4R1/L1K2G2L b b 1',
      nbMoves: 3,
      success: any([scenarioSuccess, playedThrough(_twoGeneralsAlternative)]),
      failure: every([scenarioFailure, deviatedFrom(_twoGeneralsAlternative)]),
      scenario: scenario(['7f4c+', '3b4c', 'S*3b', '2a2b', '3b4c+'], first: .sente),
    ),
    LearnLevel(
      goal: (l10n) => l10n.learnRememberWhichPieceIsTheMostValuable,
      sfen: 'ln+R5l/3r1gks1/5pnp1/2b3p1p/1p7/P3pP2P/1P1+b1GPP1/6SK1/5+p1NL b GSPgsnl3p 1',
      nbMoves: 1,
      success: scenarioSuccess,
      failure: scenarioFailure,
      shapes: initial([
        arrow('7a', '7d'),
        arrow('7a', '6b'),
        arrow('7a', '8a'),
        circle('7d'),
        circle('6b'),
        circle('8a'),
      ]),
      scenario: scenario(['S*2a'], first: .sente),
    ),
  ]),
);

/// The gold that captures the king if it leaves the square behind it.
MoveOrDrop? _goldDropBehindTheKing(LearnLevel level, IList<LearnMove> moves) => switch (moves) {
  [(move: NormalMove(:final from), side: _), ...] when from == Square.parse('2h') =>
    MoveOrDrop.parse('G*2h'),
  _ => null,
};

/// Whether a piece was captured before a more valuable one.
bool _capturedOutOfOrder(LearnLevel level, IList<LearnMove> moves) {
  final targets = parseSquares('7g 5g 5d 7h 4f 6d 4g').toList();
  for (final (:move, side: _) in moves) {
    if (targets.firstOrNull == move.to) {
      targets.removeAt(0);
    } else if (targets.contains(move.to)) {
      return true;
    }
  }
  return false;
}

MoveOrDrop? _forkingGoldDrop(LearnLevel level, IList<LearnMove> moves) =>
    MoveOrDrop.parse(moves.lastOrNull?.move.usi == '7h6h' ? 'G*6g' : 'G*8h');

/// The king escapes a check, and otherwise gote drops a gold.
MoveOrDrop? _kingEscapeOrGoldDrop(LearnLevel level, IList<LearnMove> moves) =>
    const {'3c3b', '2c3b', '2c1b', '1c1b'}.contains(moves.lastOrNull?.move.usi)
    ? randomReply(level, moves)
    : MoveOrDrop.parse('G*8f');

/// The last capture of the exchange can also be made without promoting.
final _twoGeneralsAlternative = scenario(['7f4c+', '3b4c', 'S*3b', '2a2b', '3b4c'], first: .sente);
