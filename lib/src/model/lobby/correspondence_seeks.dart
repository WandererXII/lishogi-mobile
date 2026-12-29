import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_controller.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_offer.dart';
import 'package:lichess_mobile/src/model/lobby/lobby_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// The correspondence games on offer, kept up to date while the user is in the lobby.
final correspondenceSeeksProvider =
    AsyncNotifierProvider.autoDispose<CorrespondenceSeeks, IList<LobbyOffer>>(
      CorrespondenceSeeks.new,
      name: 'CorrespondenceSeeksProvider',
    );

class CorrespondenceSeeks() extends AsyncNotifier<IList<LobbyOffer>> {
  @override
  Future<IList<LobbyOffer>> build() {
    ref.listen(lobbyControllerProvider.select((lobby) => lobby.seeksRevision), (_, _) => reload());
    // The list may have changed while nobody was watching it.
    return ref.withClient(
      (client) => LobbyRepository(client).getCorrespondenceSeeks(bypassCache: true),
    );
  }

  /// Fetches the seeks again, bypassing the HTTP cache, while the current list stays available.
  ///
  /// Use it when the list is known to have changed, or when the user asks for a refresh.
  Future<void> reload() async {
    final result = await AsyncValue.guard(
      () => ref.withClient(
        (client) => LobbyRepository(client).getCorrespondenceSeeks(bypassCache: true),
      ),
    );
    if (ref.mounted) {
      state = result;
    }
  }
}
