import 'dart:convert';

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_filter.dart';
import 'package:lichess_mobile/src/model/study/study_list_paginator.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for [StudyRepository].
final studyRepositoryProvider = Provider<StudyRepository>((Ref ref) {
  return StudyRepository(ref, ref.watch(lichessClientProvider));
}, name: 'StudyRepositoryProvider');

class StudyRepository(final Ref ref, final Client client) {
  Future<StudyList> getStudies({
    required StudyCategory category,
    required StudyListOrder order,
    int page = 1,
  }) {
    return _requestStudies(
      path: '${category.name}/all/${order.name}',
      queryParameters: {'page': page.toString()},
    );
  }

  /// The server ignores the order of the results of a search.
  Future<StudyList> searchStudies({required String query, int page = 1}) {
    return _requestStudies(path: 'search', queryParameters: {'page': page.toString(), 'q': query});
  }

  Future<StudyList> _requestStudies({
    required String path,
    required Map<String, String> queryParameters,
  }) {
    return client.readJson(
      Uri(path: '/study/$path', queryParameters: queryParameters),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) {
        final paginator = pick(json, 'paginator').asMapOrThrow<String, dynamic>();

        return (
          studies: pick(
            paginator,
            'currentPageResults',
          ).asListOrThrow((pick) => StudyPageItem.fromJson(pick.asMapOrThrow())).toIList(),
          nextPage: pick(paginator, 'nextPage').asIntOrNull(),
        );
      },
    );
  }

  Future<StudyData> getStudy({required StudyId id, StudyChapterId? chapterId}) => client.readJson(
    Uri(path: chapterId != null ? '/study/$id/$chapterId' : '/study/$id'),
    headers: {'Accept': 'application/json'},
    mapper: StudyData.fromServerJson,
  );

  /// The whole study, or a chapter of it, as a KIF file.
  Future<String> getStudyKif(StudyId id, {StudyChapterId? chapterId}) async {
    final bytes = await client.readBytes(
      Uri(path: chapterId != null ? '/study/$id/$chapterId.kif' : '/study/$id.kif'),
    );
    return utf8.decode(bytes);
  }

  /// Creates a chapter in the study with the given [studyId].
  Future<IList<StudyChapterId>> createChapter(
    StudyId studyId,
    CreateStudyChapterPayload chapter, {
    bool initialChapter = false,
  }) async {
    return await client.postReadJson<IList<StudyChapterId>>(
      Uri(path: '/api/study/$studyId/import-usi'),
      body: {
        'usi': chapter.usiLine,
        'name': chapter.name,
        'orientation': chapter.orientation.name,
        if (chapter.variant != null) 'variant': chapter.variant!.name,
        'initial': initialChapter.toString(),
      },
      mapper: (json) => pick(
        json,
        'chapters',
      ).asListOrThrow((pick) => StudyChapterId(pick.required()('id').asStringOrThrow())).lock,
    );
  }

  Future<void> deleteChapter(StudyId studyId, StudyChapterId chapterId) async {
    await client.deleteRead(Uri(path: '/api/study/$studyId/$chapterId'));
  }

  Future<(StudyId, IList<StudyChapterId>)> createStudy(
    CreateStudyPayload study,
    CreateStudyChapterPayload chapter,
  ) async {
    final studyId = await client.postReadJson<StudyId>(
      Uri(path: '/api/study'),
      body: study.toJson().map((key, value) => MapEntry(key, value.toString())),
      mapper: (json) => StudyId(pick(json, 'id').asStringOrThrow()),
    );

    final createdChapters = await createChapter(studyId, chapter, initialChapter: true);

    return (studyId, createdChapters);
  }
}
