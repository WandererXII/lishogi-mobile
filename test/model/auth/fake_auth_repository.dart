import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

final fakeUser = User(
  id: const UserId('test'),
  username: 'test',
  createdAt: DateTime.now(),
  seenAt: DateTime.now(),
  perfs: IMap(const {
    Perf.realTime: _fakePerf,
    Perf.correspondence: _fakePerf,
    Perf.puzzle: _fakePerf,
    Perf.storm: _fakePerf,
  }),
);

const _fakePerf = UserPerf(rating: 1500, ratingDeviation: 0, progression: 0, games: 0);
