import 'dart:convert';
import 'dart:io' show File;

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for [TournamentRepository].
final tournamentRepositoryProvider = Provider<TournamentRepository>((Ref ref) {
  return TournamentRepository(ref.watch(lichessClientProvider), ref.watch(aggregatorProvider), ref);
}, name: 'TournamentRepositoryProvider');

class TournamentRepository(final http.Client client, final Aggregator aggregator, final Ref _ref) {
  Future<IList<LightTournament>> featured() {
    return aggregator.readJson(
      Uri(path: '/tournament/featured'),
      headers: {'Accept': 'application/json'},
      atomicMapper: (Map<String, dynamic> json) => pick(json, 'featured').asTournamentListOrThrow(),
    );
  }

  Future<TournamentLists> getTournaments() {
    return client.readJson(
      Uri(path: '/api/tournament'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) {
        final tournaments = pick(json, 'featured').asTournamentListOrThrow();
        return (
          started: tournaments.where((t) => t.status == .started).toIList(),
          created: tournaments.where((t) => t.status == .created).toIList(),
          finished: tournaments.where((t) => t.status == .finished).toIList(),
        );
      },
    );
  }

  Future<Tournament> getTournament(TournamentId id) {
    return client.readJson(
      Uri(path: '/tournament/$id', queryParameters: {'chat': '1', 'socketVersion': '1'}),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => Tournament.fromServerJson(json),
    );
  }

  Future<TournamentPlayer> getTournamentPlayer(TournamentId tournamentId, UserId userId) {
    return client.readJson(
      Uri(path: '/tournament/$tournamentId/player/$userId'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => TournamentPlayer.fromServerJson(json),
    );
  }

  Future<TournamentTeam> getTournamentTeam(TournamentId tournamentId, TeamId teamId) {
    return client.readJson(
      Uri(path: '/tournament/$tournamentId/team/$teamId'),
      headers: {'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest'},
      mapper: (Map<String, dynamic> json) => TournamentTeam.fromServerJson(json),
    );
  }

  Future<IList<TeamStanding>> getAllTeamStandings(TournamentId id) {
    return client.readJson(
      Uri(path: '/api/tournament/$id/teams'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => pick(json, 'teams').asTeamStandingListOrThrow(),
    );
  }

  Future<bool> downloadTournamentGames(TournamentId id, File file, {UserId? userId}) {
    final client = _ref.read(sessionlessClientProvider);
    return downloadFile(
      client,
      lichessUri('/api/tournament/$id/games', userId != null ? {'player': userId.value} : null),
      file,
    );
  }

  Future<Map<String, dynamic>> reload(Tournament tournament) {
    return client.readJson(
      Uri(
        path: '/tournament/${tournament.id}',
        queryParameters: {
          if (tournament.isArena && tournament.standing != null)
            'page': tournament.standing!.page.toString(),
          'partial': 'true',
        },
      ),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => json,
    );
  }

  Future<Tournament> loadPage(Tournament tournament, int page) {
    return client.readJson(
      Uri(path: '/tournament/${tournament.id}/standing/$page'),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) => tournament.updateStandingsFromServerJson(json),
    );
  }

  Future<void> join(TournamentId id, {TeamId? teamId, String? entryCode}) async {
    await client.postRead(
      Uri(path: '/tournament/$id/join'),
      headers: {'Accept': 'application/json', 'Content-type': 'application/json'},
      body: jsonEncode({'team': ?teamId?.value, 'p': ?entryCode}),
    );
  }

  Future<void> withdraw(TournamentId id) async {
    await client.postRead(
      Uri(path: '/tournament/$id/withdraw'),
      headers: {'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest'},
    );
  }

  /// Challenges the opponent to the game of an arrangement, and returns the challenge: that of the
  /// opponent, if they were faster.
  Future<ChallengeId> challengeToArrangement(TournamentId id, String arrangementId) {
    return client.postReadJson(
      // The id of a round-robin arrangement begins with that of the tournament.
      Uri(path: '/challenge/tournament/$id/${arrangementId.split('/').last}'),
      headers: {'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest'},
      mapper: (Map<String, dynamic> json) =>
          ChallengeId(pick(json, 'redirect').asStringOrThrow().split('/').last),
    );
  }
}
