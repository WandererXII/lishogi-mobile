import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';

part 'forum_topic_controller.freezed.dart';

typedef ForumTopicParams = ({String categSlug, String topicSlug, int? page, int? postNumber});

/// The posts of a page of a topic.
typedef ForumTopicPage = ({int page, IList<ForumPost> posts});

@freezed
sealed class const ForumTopicState._() with _$ForumTopicState {
  const factory({
    required ForumCateg categ,
    required ForumTopic topic,
    required bool canWrite,
    required bool canReact,

    /// The loaded pages, which follow one another.
    required IList<ForumTopicPage> pages,
    required int nbPages,

    /// The pages of [pages] that were loaded first. The others were added before and after them.
    required int firstOpenedPage,
    required int lastOpenedPage,

    /// The number of the post to show when the pages open, the start of them if null.
    int? focusedNumber,

    /// Changes each time the topic is opened, at another post.
    required int openingId,
  }) = _ForumTopicState;

  int? get previousPage => pages.first.page > 1 ? pages.first.page - 1 : null;
  int? get nextPage => pages.last.page < nbPages ? pages.last.page + 1 : null;

  IList<ForumPost> get openedPosts =>
      _posts((page) => page >= firstOpenedPage && page <= lastOpenedPage);

  /// The posts loaded before [openedPosts].
  IList<ForumPost> get earlierPosts => _posts((page) => page < firstOpenedPage);

  /// The posts loaded after [openedPosts].
  IList<ForumPost> get laterPosts => _posts((page) => page > lastOpenedPage);

  IList<ForumPost> _posts(bool Function(int page) test) => [
    for (final page in pages)
      if (test(page.page)) ...page.posts,
  ].lock;
}

/// The posts of a topic, opened at any page, with the pages before and after loaded on demand.
final forumTopicControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ForumTopicController, ForumTopicState, ForumTopicParams>(
      ForumTopicController.new,
      name: 'ForumTopicControllerProvider',
    );

/// The number of posts of a page.
const _kPostsPerPage = 10;

class ForumTopicController(final ForumTopicParams params) extends AsyncNotifier<ForumTopicState> {
  /// Where the topic opens. Changes when it is opened again elsewhere.
  late ({int page, int? postNumber}) _opening = (
    page:
        params.page ??
        // Posts are at this page, or before when some were deleted.
        switch (params.postNumber) {
          final number? when number > 0 => (number - 1) ~/ _kPostsPerPage + 1,
          _ => 1,
        },
    postNumber: params.postNumber,
  );

  int _nbOpenings = 0;

  ForumRepository get _repository => ref.read(forumRepositoryProvider);

  Future<ForumTopicData> _getPage(int page) =>
      _repository.getTopic(params.categSlug, params.topicSlug, page: page);

  @override
  Future<ForumTopicState> build() {
    ref.watch(authControllerProvider.select((authUser) => authUser?.user.id));
    return _open();
  }

  Future<ForumTopicState> _open() async {
    var data = await _getPage(_opening.page < 1 ? 1 : _opening.page);
    // The page does not exist, or not anymore.
    if (data.posts.results.isEmpty && data.posts.page > 1) {
      data = await _getPage(data.posts.nbPages < 1 ? 1 : data.posts.nbPages);
    }
    final page = data.posts.page;
    // The last page can hold a single post. With the page before, the posts fill the screen.
    final previous = page > 1 && page >= data.posts.nbPages ? await _getPage(page - 1) : null;
    final posts = data.posts.results;
    return ForumTopicState(
      categ: data.categ,
      topic: data.topic,
      canWrite: data.canWrite,
      canReact: data.canReact,
      pages: [
        if (previous != null) (page: page - 1, posts: _without(previous.posts.results, posts)),
        (page: page, posts: posts),
      ].lock,
      nbPages: data.posts.nbPages,
      firstOpenedPage: previous != null ? page - 1 : page,
      lastOpenedPage: page,
      focusedNumber: switch (_opening.postNumber) {
        final number? =>
          posts.where((post) => post.number >= number).firstOrNull?.number ??
              posts.lastOrNull?.number,
        null => previous != null ? posts.firstOrNull?.number : null,
      },
      openingId: _nbOpenings++,
    );
  }

  /// A post can be on two pages when others are deleted between the two requests.
  static IList<ForumPost> _without(IList<ForumPost> posts, Iterable<ForumPost> known) {
    final ids = {for (final post in known) post.id};
    return posts.removeWhere((post) => ids.contains(post.id));
  }

  /// Loads the page before the first one.
  Future<void> loadPrevious() => _load((state) => state.previousPage, (pages, page) {
    return pages.insert(0, page);
  });

  /// Loads the page after the last one.
  Future<void> loadNext() => _load((state) => state.nextPage, (pages, page) => pages.add(page));

  Future<void> _load(
    int? Function(ForumTopicState state) pageOf,
    IList<ForumTopicPage> Function(IList<ForumTopicPage> pages, ForumTopicPage page) add,
  ) async {
    final before = state.requireValue;
    final page = pageOf(before);
    if (page == null) return;
    final data = await _getPage(page);
    if (!ref.mounted) return;
    final current = state.value;
    // Opened elsewhere meanwhile, or already loaded.
    if (current == null || current.openingId != before.openingId || pageOf(current) != page) return;
    final known = current.pages.expand((page) => page.posts);
    state = AsyncData(
      current.copyWith(
        pages: add(current.pages, (page: page, posts: _without(data.posts.results, known))),
        nbPages: data.posts.nbPages,
        topic: data.topic,
      ),
    );
  }

  /// Goes back to the first page, with what is new.
  Future<void> refresh() => _openAt(1, null);

  /// Opens the topic again where it could not be loaded.
  Future<void> retry() {
    state = const AsyncLoading();
    return _openAt(_opening.page, _opening.postNumber);
  }

  /// Posts a reply, then opens the topic where it is. Throws if it was not posted.
  Future<void> reply(String text, {required ForumCaptchaAnswer captcha}) async {
    final (:post, :page) = await _repository.reply(
      params.categSlug,
      params.topicSlug,
      text: text,
      captcha: captcha,
    );
    if (!ref.mounted) return;
    // Not awaited: the reply is posted, whether the topic loads or not.
    unawaited(_openAt(page, post.number));
  }

  Future<void> _openAt(int page, int? postNumber) async {
    _opening = (page: page, postNumber: postNumber);
    final opened = await AsyncValue.guard(_open);
    if (ref.mounted) state = opened;
  }

  /// Changes the text of a post. Throws if it was not changed.
  Future<void> edit(ForumPostId id, String text) async {
    final edited = await _repository.editPost(id, text: text);
    if (ref.mounted) _update(id, (_) => edited);
  }

  /// Adds the reaction of the user to a post, or removes it. Throws if it was refused.
  Future<void> toggleReaction(ForumPostId id, ForumReaction reaction) async {
    final me = ref.read(authControllerProvider)?.user.id;
    final post = state.value?.pages
        .expand((page) => page.posts)
        .where((post) => post.id == id)
        .firstOrNull;
    if (me == null || post == null) return;
    final added = !(post.reactions[reaction]?.contains(me) ?? false);
    _update(id, (post) => post.withReaction(reaction, me, added: added));
    try {
      final reactions = await _repository.react(id, reaction, added: added);
      if (ref.mounted) _update(id, (post) => post.copyWith(reactions: reactions));
    } catch (_) {
      if (ref.mounted) _update(id, (post) => post.withReaction(reaction, me, added: !added));
      rethrow;
    }
  }

  void _update(ForumPostId id, ForumPost Function(ForumPost post) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        pages: [
          for (final page in current.pages)
            (
              page: page.page,
              posts: page.posts.map((post) => post.id == id ? change(post) : post).toIList(),
            ),
        ].lock,
      ),
    );
  }
}
