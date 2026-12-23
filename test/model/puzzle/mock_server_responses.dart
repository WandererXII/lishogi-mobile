import 'package:lichess_mobile/src/model/common/id.dart';

import 'example_data.dart';

final mockDailyPuzzleResponse = makeDailyPuzzleJson(makePuzzle(const PuzzleId('0XqV2')));

final mockMixBatchResponse = makePuzzleBatchJson([
  makePuzzle(const PuzzleId('20yWT')),
  makePuzzle(const PuzzleId('7H5EV')),
  makePuzzle(const PuzzleId('1lwkiJ')),
], userRating: 1835);

final mockActivityResponse = [
  for (final (i, id) in ['BlOLL', 'BlOLK', 'BlOLG'].indexed)
    makePuzzleActivityJson(id, date: DateTime.fromMillisecondsSinceEpoch(1717460624888 - i * 100)),
].join('\n');
