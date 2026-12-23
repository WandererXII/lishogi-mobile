import '../http.dart';
import '../study.dart';
import '../world.dart';

/// Lists of studies, their content, and their creation.
void addStudyRoutes(Router router, World world) {
  final studies = world.studies;

  Study studyOf(MockRequest request) {
    final study = studies.all[request.param('id')];
    if (study == null || !study.isVisibleTo(request.user)) throw Reply.notFound;
    return study;
  }

  Reply pager(MockRequest request, List<Study> found) {
    const perPage = 16;
    final page = request.queryInt('page') ?? 1;
    final nbPages = (found.length / perPage).ceil();
    return Reply.json({
      'paginator': {
        'currentPage': page,
        'maxPerPage': perPage,
        'currentPageResults': [
          for (final study in found.skip((page - 1) * perPage).take(perPage))
            study.pagerJson(request.user),
        ],
        'nbResults': found.length,
        'previousPage': page > 1 ? page - 1 : null,
        'nextPage': page < nbPages ? page + 1 : null,
        'nbPages': nbPages,
      },
    });
  }

  Reply kif(Study study, List<Chapter> chapters) {
    String moves(Chapter chapter) =>
        chapter.root.mainline.skip(1).map((node) => node.move!.usi).join(' ');
    return Reply.text(
      [
        '# KIF is not mocked: ${study.name}',
        for (final chapter in chapters) ...[chapter.name, moves(chapter)],
      ].join('\n'),
    );
  }

  router
    ..get('/study/search', (request) {
      return pager(request, studies.search(request.query['q'] ?? '', request.user));
    })
    ..get('/study/:category/all/:order', (request) {
      final category = request.param('category');
      if (category != 'all') request.me;
      return pager(request, studies.list(category, request.param('order'), request.user));
    })
    ..get('/study/:id', (request) {
      final file = request.param('id');
      if (file.endsWith('.kif')) {
        request.params = {'id': file.replaceFirst('.kif', '')};
        final study = studyOf(request);
        return kif(study, study.chapters);
      }
      final study = studyOf(request);
      return Reply.json(study.json(study.chapters.first, request.user));
    })
    ..get('/study/:id/:chapterId', (request) {
      final [chapterId, ...extension] = request.param('chapterId').split('.');
      final study = studyOf(request);
      final chapter = study.chapter(chapterId);
      if (chapter == null) return Reply.notFound;
      return switch (extension) {
        ['kif'] => kif(study, [chapter]),
        ['gif'] => const Reply.error(501, 'GIF is not mocked'),
        _ => Reply.json(study.json(chapter, request.user)),
      };
    })
    ..post('/api/study', (request) {
      return Reply.json({'id': studies.create(request.me, request.form).id});
    })
    ..post('/api/study/:id/import-usi', (request) {
      final study = studyOf(request);
      if (!study.canWrite(request.me)) return const Reply.error(403, 'Not a contributor');
      final chapter = studies.import(study, request.me, request.form);
      if (chapter == null) return const Reply.error(400, 'Invalid USI');
      return Reply.json({
        'chapters': [chapter.metadata],
      });
    })
    ..delete('/api/study/:id/:chapterId', (request) {
      final study = studyOf(request);
      if (!study.canWrite(request.me)) return const Reply.error(403, 'Not a contributor');
      study.chapters.removeWhere((chapter) => chapter.id == request.param('chapterId'));
      if (study.chapters.isEmpty) studies.all.remove(study.id);
      return const Reply.empty();
    });
}
