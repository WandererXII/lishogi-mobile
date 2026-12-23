import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/service/account_service.dart';

part 'game_bookmarks.freezed.dart';

const _nbPerPage = 20;

/// A provider that paginates the game bookmarks for the current app user.
final gameBookmarksPaginatorProvider =
    AsyncNotifierProvider.autoDispose<GameBookmarksPaginator, GameBookmarksPaginatorState>(
      GameBookmarksPaginator.new,
      name: 'GameBookmarksPaginatorProvider',
    );

class GameBookmarksPaginator() extends AsyncNotifier<GameBookmarksPaginatorState> {
  final _list = <LightExportedGameWithPov>[];

  GameRepository get _gameRepository => ref.read(gameRepositoryProvider);

  @override
  Future<GameBookmarksPaginatorState> build() async {
    final subscription = ref.read(accountServiceProvider).bookmarkChanges.listen((change) {
      final (id, isBookmarked) = change;
      isBookmarked ? ref.invalidateSelf() : _remove(id);
    });
    ref.onDispose(() {
      subscription.cancel();
      _list.clear();
    });

    final authUser = ref.watch(authControllerProvider);

    if (authUser == null) {
      return GameBookmarksPaginatorState(
        gameList: <LightExportedGameWithPov>[].toIList(),
        isLoading: false,
        hasMore: false,
        hasError: false,
      );
    }

    final games = _gameRepository.getBookmarkedGames(authUser);

    _list.addAll(await games);

    return GameBookmarksPaginatorState(
      gameList: _list.toIList(),
      isLoading: false,
      hasMore: true,
      hasError: false,
    );
  }

  /// Fetches the next page of games.
  Future<void> getNext() async {
    if (!state.hasValue) return;

    final authUser = ref.read(authControllerProvider);

    if (authUser == null) return;

    final currentVal = state.requireValue;
    state = AsyncData(currentVal.copyWith(isLoading: true));
    try {
      final value = await _gameRepository.getBookmarkedGames(
        authUser,
        max: _nbPerPage,
        until: _list.last.game.createdAt,
      );
      if (value.isEmpty) {
        state = AsyncData(currentVal.copyWith(hasMore: false, isLoading: false));
        return;
      }

      _list.addAll(value);

      state = AsyncData(
        currentVal.copyWith(
          gameList: _list.toIList(),
          isLoading: false,
          hasMore: value.length == _nbPerPage,
        ),
      );
    } catch (e) {
      state = AsyncData(currentVal.copyWith(isLoading: false, hasError: true));
    }
  }

  /// Removes a game that is no longer bookmarked, without losing the pages already loaded.
  void _remove(GameId id) {
    if (!state.hasValue) return;

    _list.removeWhere((e) => e.game.id == id);
    state = AsyncData(state.requireValue.copyWith(gameList: _list.toIList()));
  }
}

@freezed
sealed class GameBookmarksPaginatorState with _$GameBookmarksPaginatorState {
  const factory({
    required IList<LightExportedGameWithPov> gameList,
    required bool isLoading,
    required bool hasMore,
    required bool hasError,
  }) = _GameBookmarksPaginatorState;
}
