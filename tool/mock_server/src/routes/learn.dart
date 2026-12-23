import '../http.dart';
import '../world.dart';

/// The progress of the lessons and the scores of the coordinate training.
void addLearnRoutes(Router router, World world) {
  final stages = world.learnScores;

  void save(String stage, int level, int score) {
    final scores = stages.putIfAbsent(stage, () => []);
    while (scores.length < level) {
      scores.add(0);
    }
    if (score > scores[level - 1]) scores[level - 1] = score;
  }

  router
    ..get('/learn', (request) {
      return Reply.json({
        '_id': request.me.id,
        'stages': {
          for (final MapEntry(:key, :value) in stages.entries) key: {'scores': value},
        },
        'createdAt': '2026-01-01T12:00:00.000Z',
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    })
    ..post('/learn/scores', (request) {
      request.me;
      final form = request.form;
      for (var i = 0; form.containsKey('scores[$i].stage'); i++) {
        save(
          form['scores[$i].stage']!,
          request.formInt('scores[$i].level')!,
          request.formInt('scores[$i].score')!,
        );
      }
      return Reply.ok;
    })
    ..post('/learn/reset', (request) {
      request.me;
      stages.clear();
      return Reply.ok;
    })
    ..post('/training/coordinate/score', (request) {
      final color = request.form['color'];
      final score = request.formInt('score');
      if ((color != 'sente' && color != 'gote') || score == null || score < 0 || score > 100) {
        return const Reply.error(400, 'Invalid score');
      }
      world.coordinateScores.add((user: request.me, color: color!, score: score));
      return Reply.html('<div class="chart_container"></div>');
    });
}
