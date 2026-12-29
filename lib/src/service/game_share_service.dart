import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:share_plus/share_plus.dart';

/// A provider for [GameShareService].
final gameShareServiceProvider = Provider<GameShareService>((Ref ref) {
  return GameShareService(ref);
}, name: 'GameShareServiceProvider');

class GameShareService(final Ref _ref) {
  /// Fetches the KIF of a game, with the clocks and the computer analysis if [annotated].
  Future<String> kif(GameId id, {bool annotated = false}) => _notation(id, {
    'evals': annotated ? '1' : '0',
    'clocks': annotated ? '1' : '0',
    'literate': annotated ? '1' : '0',
  });

  /// Fetches the CSA of a game of standard shogi, with the clocks.
  Future<String> csa(GameId id) => _notation(id, const {'csa': '1', 'clocks': '1'});

  Future<String> _notation(GameId id, Map<String, String> queryParameters) async {
    final resp = await _ref.withClient(
      (client) => client
          .get(Uri(path: '/game/export/$id.kif', queryParameters: queryParameters))
          .timeout(const Duration(seconds: 1)),
    );
    if (resp.statusCode != 200) {
      throw Exception('Failed to get the notation');
    }
    return utf8.decode(resp.bodyBytes);
  }

  /// Fetches the GIF animation of a game.
  Future<(XFile, ExportedGame)> gameGif(GameId id, Side orientation) async {
    // Fetch metadata first
    final game = await _ref.read(gameRepositoryProvider).getGame(id);

    // Fetch the actual GIF animation (heavy synchronous task)
    final gifResp = await _ref
        .read(sessionlessClientProvider)
        .get(lichessUri('/game/export/gif/${orientation.name}/$id.gif'))
        .timeout(const Duration(minutes: 2));

    if (gifResp.statusCode != 200) {
      throw Exception('Failed to get GIF: status ${gifResp.statusCode}');
    }
    return (XFile.fromData(gifResp.bodyBytes, mimeType: 'image/gif'), game);
  }

  /// Fetches the GIF animation of a study chapter.
  Future<XFile> chapterGif(StringId id, StringId chapterId) async {
    final resp = await _ref
        .read(lichessClientProvider)
        .get(lichessUri('/study/$id/$chapterId.gif'))
        .timeout(const Duration(seconds: 5));
    if (resp.statusCode != 200) {
      throw Exception('Failed to get GIF: status ${resp.statusCode}');
    }
    return XFile.fromData(resp.bodyBytes, mimeType: 'image/gif');
  }
}
