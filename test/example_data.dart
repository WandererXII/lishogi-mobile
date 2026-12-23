import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

List<ExportedGame> generateExportedGames({int count = 100, String? username}) {
  return List.generate(count, (index) {
    final id = GameId('game${index.toString().padLeft(4, '0')}');
    final sentePlayer = Player(
      user: username != null && index.isEven
          ? LightUser(id: UserId.fromUserName(username), name: username)
          : username != null
          ? const LightUser(id: UserId('senteId'), name: 'Sente')
          : null,
      rating: username != null ? 1500 : null,
    );
    final gotePlayer = Player(
      user: username != null && index.isOdd
          ? LightUser(id: UserId.fromUserName(username), name: username)
          : username != null
          ? const LightUser(id: UserId('goteId'), name: 'Gote')
          : null,
      rating: username != null ? 1500 : null,
    );
    return ExportedGame(
      id: id,
      meta: GameMeta(
        createdAt: DateTime(2021, 1, 1),
        rated: true,
        perf: Perf.correspondence,
        variant: Variant.standard,
      ),
      source: GameSource.lobby,
      data: LightExportedGame(
        id: id,
        variant: Variant.standard,
        lastMoveAt: DateTime(2021, 1, 1),
        createdAt: DateTime(2021, 1, 1),
        perf: Perf.realTime,
        rated: true,
        status: GameStatus.started,
        sente: sentePlayer,
        gote: gotePlayer,
        clock: const ClockConfig(120, increment: 3),
      ),
      steps: makeSteps(kYaguraMoves),
      status: GameStatus.started,
      sente: sentePlayer,
      gote: gotePlayer,
      youAre: username != null
          ? index.isEven
                ? Side.sente
                : Side.gote
          : null,
    );
  });
}

/// The steps of a game from the initial position, given its moves in USI.
IList<GameStep> makeSteps(String moves) => makeStepsFrom(kInitialSfen, moves);

/// The steps of a game from the position [sfen], given its moves in USI.
IList<GameStep> makeStepsFrom(String sfen, String moves) {
  Position position = positionFromSfen(sfen);
  final steps = <GameStep>[GameStep(position: position)];
  for (final usi in moves.split(' ').where((usi) => usi.isNotEmpty)) {
    final move = MoveOrDrop.parse(usi)!;
    assert(position.isLegal(move), '$usi is illegal in ${position.sfen}');
    final (next, playedMove) = position.playMove(move);
    position = next;
    steps.add(GameStep(position: position, playedMove: playedMove));
  }
  return steps.toIList();
}

/// The beginning of a Yagura game: 17 moves without a capture, after which gote is to move.
const kYaguraMoves =
    '7g7f 8c8d 7i6h 3c3d 6h7g 7a6b 2g2f 3a4b 3i4h 4a3b 6i7h 5a4a 5g5f 5c5d 4i5h 6a5b 5i6i';

const offlineCorrespondenceGameId = GameId('g2bzFol8');
final offlineCorrespondenceGame = OfflineCorrespondenceGame(
  id: offlineCorrespondenceGameId,
  meta: GameMeta(
    createdAt: DateTime(2021, 1, 1),
    rated: true,
    perf: Perf.correspondence,
    variant: Variant.standard,
  ),
  fullId: const GameFullId('g2bzFol8fgty'),
  steps: makeSteps(kYaguraMoves),
  clock: const CorrespondenceClockData(
    sente: Duration(days: 2, hours: 23, minutes: 59),
    gote: Duration(days: 3),
  ),
  rated: true,
  status: GameStatus.started,
  variant: Variant.standard,
  perf: Perf.correspondence,
  sente: const Player(
    user: LightUser(id: UserId('senteId'), name: 'Sente'),
    rating: 1500,
  ),
  gote: const Player(
    user: LightUser(id: UserId('goteId'), name: 'Gote'),
    rating: 1500,
  ),
  youAre: Side.sente,
  daysPerTurn: 3,
);
