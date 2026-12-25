import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';

part 'forum_paginators.freezed.dart';

@freezed
sealed class ForumCategState with _$ForumCategState {
  const factory({
    required ForumCateg categ,
    required bool canWrite,
    required IList<ForumTopic> sticky,
    required IList<ForumTopic> topics,
    required int? nextPage,
  }) = _ForumCategState;
}

/// The topics of a category, by its slug.
final forumCategProvider = AsyncNotifierProvider.autoDispose
    .family<ForumCategNotifier, ForumCategState, String>(
      ForumCategNotifier.new,
      name: 'ForumCategProvider',
    );

class ForumCategNotifier(final String categSlug) extends AsyncNotifier<ForumCategState> {
  @override
  Future<ForumCategState> build() async {
    ref.watch(authControllerProvider.select((authUser) => authUser?.user.id));
    final data = await ref.watch(forumRepositoryProvider).getCateg(categSlug);
    return ForumCategState(
      categ: data.categ,
      canWrite: data.canWrite,
      sticky: data.sticky,
      topics: _withoutKnown(data.topics.results, data.sticky),
      nextPage: _nextPage(data.topics),
    );
  }

  Future<void> next() async {
    final current = state.requireValue;
    final page = current.nextPage;
    if (page == null) return;
    final data = await ref.read(forumRepositoryProvider).getCateg(categSlug, page: page);
    // Reloaded meanwhile.
    if (!ref.mounted || !identical(state.value, current)) return;
    state = AsyncData(
      current.copyWith(
        topics: current.topics.addAll(
          _withoutKnown(data.topics.results, current.sticky.addAll(current.topics)),
        ),
        nextPage: _nextPage(data.topics),
      ),
    );
  }

  /// A topic moves to another page when it is replied to.
  static IList<ForumTopic> _withoutKnown(IList<ForumTopic> topics, IList<ForumTopic> known) {
    final ids = {for (final topic in known) topic.id};
    return topics.removeWhere((topic) => ids.contains(topic.id));
  }
}

typedef ForumSearchState = ({IList<ForumSearchResult> results, int nbResults, int? nextPage});

/// The posts found by a search, by its text.
final forumSearchProvider = AsyncNotifierProvider.autoDispose
    .family<ForumSearchNotifier, ForumSearchState, String>(
      ForumSearchNotifier.new,
      name: 'ForumSearchProvider',
    );

class ForumSearchNotifier(final String text) extends AsyncNotifier<ForumSearchState> {
  @override
  Future<ForumSearchState> build() async {
    final found = await ref.watch(forumRepositoryProvider).search(text);
    return (results: found.results, nbResults: found.nbResults, nextPage: _nextPage(found));
  }

  Future<void> next() async {
    final current = state.requireValue;
    final page = current.nextPage;
    if (page == null) return;
    final found = await ref.read(forumRepositoryProvider).search(text, page: page);
    if (!ref.mounted || !identical(state.value, current)) return;
    state = AsyncData((
      results: current.results.addAll(found.results),
      nbResults: found.nbResults,
      nextPage: _nextPage(found),
    ));
  }
}

int? _nextPage(ForumPage<Object> page) => page.page < page.nbPages ? page.page + 1 : null;
