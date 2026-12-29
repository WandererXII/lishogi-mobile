import 'dart:io';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_controller.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;
import 'package:share_plus/share_plus.dart';

class const TournamentInfoCard({required final Tournament tournament}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: Styles.bodySectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TournamentInfo(tournament),
            if (tournament.meta.teamBattle != null) ...[
              const SizedBox(height: 10),
              _TeamInfo(tournament.meta.teamBattle!),
            ],
            if (tournament.verdicts.list.isNotEmpty) ...[
              const SizedBox(height: 10),
              _Verdicts(tournament.verdicts),
            ],
            if (tournament.isArena && !tournament.berserkable) ...[
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(child: Icon(LichessIcons.berserk, size: 16)),
                    TextSpan(text: ' ${context.l10n.arenaNoBerserkAllowed}'),
                  ],
                ),
              ),
            ],
            if (tournament.description case final description?
                when description.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _ExpandableDescription(description: description),
            ],
          ],
        ),
      ),
    );
  }
}

class const _ExpandableDescription({required final String description}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ExpansionTile(
      leading: const Icon(Icons.info_outline),
      title: Text(context.l10n.description),
      tilePadding: EdgeInsets.zero,
      shape: LinearBorder.none,
      collapsedShape: LinearBorder.none,
      expandedCrossAxisAlignment: .start,
      expandedAlignment: .centerLeft,
      children: [
        MarkdownBody(
          data: description,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
              .copyWith(a: Styles.linkStyle(context)),
          softLineBreak: true,
          onTapLink: (text, url, title) {
            if (url != null) {
              ref.read(appLinksServiceProvider).onLinkifyOpen(context, UrlElement(url));
            }
          },
        ),
      ],
    );
  }
}

class const _TournamentInfo(final Tournament tournament) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Tournament(:meta, :startsAt, :position) = tournament;
    final organizerId = UserId(meta.createdBy);
    return Row(
      crossAxisAlignment: .start,
      children: [
        Icon(meta.formatIcon, size: 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2.0,
            children: [
              Text(meta.formatLabel(context.l10n), style: Styles.bold),
              Text(
                '${meta.timeControlLabel(context.l10n)} • ${meta.perf.label(context.l10n)} • ${meta.rated ? context.l10n.rated : context.l10n.casual}',
              ),
              // An arena takes an hour or two, which the countdown tells better.
              if (tournament.isArena || startsAt == null)
                Text(meta.durationLabel(context.l10n))
              else
                Text(
                  '${formatTournamentDate(context, startsAt)} – ${formatTournamentDate(context, startsAt.add(meta.duration))}',
                ),
              if (position != null) Text(position.name),
              // The tournaments of the site have no organizer.
              if (meta.freq == null && organizerId != const UserId('lishogi'))
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    UserOrProfileScreen.buildRoute(
                      LightUser(id: organizerId, name: meta.createdBy),
                    ),
                  ),
                  child: Text(context.l10n.by(meta.createdBy), style: Styles.linkStyle(context)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _TeamInfo(final TeamBattleData teamBattle) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.group, size: 30.0),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                context.l10n.teamBattleOfXTeamsYLeaders(
                  teamBattle.teams.length.toString(),
                  teamBattle.nbLeaders.toString(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _Verdicts(final Verdicts verdicts) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authControllerProvider)?.user.id != null;

    if (verdicts.list.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Icon(
          isLoggedIn && verdicts.accepted ? Icons.check : Icons.lock,
          color: isLoggedIn
              ? verdicts.accepted
                    ? context.lichessColors.green
                    : context.lichessColors.red
              : null,
          size: 30.0,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final verdict in verdicts.list)
                Text(
                  verdict.condition,
                  style: TextStyle(
                    color: isLoggedIn
                        ? verdict.ok
                              ? context.lichessColors.green
                              : context.lichessColors.red
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class const TournamentCompleteCard({required final TournamentState state}) extends ConsumerWidget {
  static const _headerStyle = TextStyle();
  static const _valueStyle = TextStyle(fontWeight: FontWeight.bold);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);

    final stats = state.tournament.stats;
    if (stats == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: Styles.bodySectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tournamentComplete, style: Styles.sectionTitle),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: DataTable(
                headingRowHeight: 0,
                dividerThickness: 0,
                horizontalMargin: 0,
                columns: const [
                  DataColumn(label: SizedBox.shrink()),
                  DataColumn(label: SizedBox.shrink(), numeric: true),
                ],
                rows: [
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.averageElo, style: _headerStyle)),
                      DataCell(Text(stats.averageRating.toString(), style: _valueStyle)),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.gamesPlayed, style: _headerStyle)),
                      DataCell(Text(stats.nbGames.toString(), style: _valueStyle)),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.movesPlayed, style: _headerStyle)),
                      DataCell(Text(stats.nbMoves.toString(), style: _valueStyle)),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.xWins(context.l10n.sente), style: _headerStyle)),
                      DataCell(Text('${stats.senteWinRate}%', style: _valueStyle)),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.xWins(context.l10n.gote), style: _headerStyle)),
                      DataCell(Text('${stats.goteWinRate}%', style: _valueStyle)),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text(context.l10n.mobileDrawRate, style: _headerStyle)),
                      DataCell(Text('${stats.drawRate}%', style: _valueStyle)),
                    ],
                  ),
                  if (state.tournament.isArena)
                    DataRow(
                      cells: [
                        DataCell(Text(context.l10n.berserkRate, style: _headerStyle)),
                        DataCell(Text('${stats.berserkRate}%', style: _valueStyle)),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            LoadingButtonBuilder<File>(
              fetchData: () => _downloadGames(ref),
              builder: (context, isLoading, fetchData) {
                return ListTile(
                  leading: const Icon(Icons.download),
                  title: Text(context.l10n.exportGames),
                  enabled: !isLoading,
                  onTap: () async {
                    final file = await fetchData();
                    if (context.mounted) {
                      launchShareDialog(
                        context,
                        ShareParams(
                          fileNameOverrides: [
                            'lishogi_tournament_${state.tournament.startsAt}.${state.tournament.id}.kif',
                          ],
                          files: [XFile(file.path, mimeType: 'text/plain')],
                        ),
                      );
                    }
                  },
                );
              },
            ),
            if (authUser != null)
              LoadingButtonBuilder<File>(
                fetchData: () => _downloadGames(ref, authUser.user),
                builder: (context, isLoading, fetchData) {
                  return ListTile(
                    leading: const Icon(Icons.download),
                    title: Text(context.l10n.mobileDownloadMyGames),
                    enabled: !isLoading,
                    onTap: () async {
                      final file = await fetchData();
                      if (context.mounted) {
                        launchShareDialog(
                          context,
                          ShareParams(
                            fileNameOverrides: [
                              'lishogi_tournament_${state.tournament.startsAt}.${state.tournament.id}_${authUser.user.name}.kif',
                            ],
                            files: [XFile(file.path, mimeType: 'text/plain')],
                          ),
                        );
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  static final _dateFormat = DateFormat('yyyy-MM-dd');

  Future<File> _downloadGames(WidgetRef ref, [LightUser? player]) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/lishogi_tournament${state.tournament.startsAt != null ? '_${_dateFormat.format(state.tournament.startsAt!)}' : ''}_${state.tournament.id}${player?.name != null ? '_${player?.name}' : ''}.kif',
    );
    final res = await ref
        .read(tournamentRepositoryProvider)
        .downloadTournamentGames(state.tournament.id, file, userId: player?.id);
    if (res) {
      return file;
    } else {
      throw Exception('Failed to download tournament games');
    }
  }
}
