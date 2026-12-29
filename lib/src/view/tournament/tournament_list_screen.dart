import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart' show TournamentFormat;
import 'package:lichess_mobile/src/model/tournament/tournament.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_providers.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_faq.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_l10n.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/widgets/haptic_refresh_indicator.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

class const TournamentListScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<void> buildRoute() {
    return buildScreenRoute(screen: const TournamentListScreen());
  }

  @override
  ConsumerState<TournamentListScreen> createState() => _TournamentListScreenState();
}

enum _ViewMode() {
  completed,
  ongoing,
  upcoming;

  String l10n(BuildContext context) {
    switch (this) {
      case _ViewMode.completed:
        return context.l10n.mobileTournamentCompleted;
      case _ViewMode.ongoing:
        return context.l10n.mobileOngoing;
      case _ViewMode.upcoming:
        return context.l10n.tourUpcoming;
    }
  }
}

class _TournamentListScreenState()
    extends ConsumerState<TournamentListScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, initialIndex: 1, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void setViewMode(_ViewMode mode) {
    _tabController.animateTo(switch (mode) {
      _ViewMode.completed => 0,
      _ViewMode.ongoing => 1,
      _ViewMode.upcoming => 2,
    });
  }

  @override
  Widget build(BuildContext context) {
    final tournamentAsync = ref.watch(tournamentsProvider);

    return FocusDetector(
      onFocusRegained: () {
        ref.invalidate(tournamentsProvider);
      },
      child: PlatformScaffold(
        plainList: true,
        appBar: PlatformAppBar(
          title: Text(context.l10n.tournaments),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: context.l10n.mobileTournamentFAQ,
              onPressed: () => showTournamentFaqSheet(context),
            ),
          ],
          bottom: PlatformTabBar(
            controller: _tabController,
            tabs: [for (final mode in _ViewMode.values) mode.l10n(context)],
          ),
        ),
        body: switch (tournamentAsync) {
          AsyncData(:final value) => TabBarView(
            controller: _tabController,
            children: <Widget>[
              _TournamentListBody(tournaments: value.finished, viewMode: _ViewMode.completed),
              _TournamentListBody(tournaments: value.started, viewMode: _ViewMode.ongoing),
              _TournamentListBody(tournaments: value.created, viewMode: _ViewMode.upcoming),
            ],
          ),
          AsyncError(:final error) => Center(child: Text('Could not load tournaments: $error')),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }
}

class const FeaturedTournamentsWidget({
  required final AsyncValue<IList<LightTournament>> featured,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (featured) {
      case AsyncData(:final value):
        if (value.isEmpty) {
          return const SizedBox.shrink();
        }
        return ListSection(
          hasLeading: true,
          header: Text(context.l10n.openTournaments),
          onHeaderTap: () {
            Navigator.of(context).push(TournamentListScreen.buildRoute());
          },
          children: [for (final tournament in value) _TournamentListItem(tournament: tournament)],
        );

      case AsyncError(:final error):
        debugPrint('$error');
        return const Padding(
          padding: Styles.bodySectionPadding,
          child: Text('Could not load featured tournaments'),
        );
      case _:
        return Shimmer(
          child: ShimmerLoading(
            isLoading: true,
            child: ListSection.loading(itemsNumber: 5, header: true),
          ),
        );
    }
  }
}

class const _TournamentListBody({
  required final IList<LightTournament> tournaments,
  required final _ViewMode viewMode,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TournamentListBody> createState() => _TournamentListBodyState();
}

class _TournamentListBodyState() extends ConsumerState<_TournamentListBody> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  /// The only format to show, null for all of them.
  TournamentFormat? _format;

  @override
  Widget build(BuildContext context) {
    final List<LightTournament> systemTours = [];
    final List<LightTournament> userTours = [];

    final formats = {for (final tournament in widget.tournaments) tournament.meta.format};
    final format = formats.contains(_format) ? _format : null;

    for (final tournament in widget.tournaments) {
      if (format != null && tournament.meta.format != format) continue;
      if (tournament.isSystemTournament) {
        systemTours.add(tournament);
      } else {
        userTours.add(tournament);
      }
    }

    Comparator<LightTournament> makeComparator<T extends Comparable<T>>(
      T Function(LightTournament) p,
    ) =>
        (LightTournament a, LightTournament b) => p(a).compareTo(p(b));

    final sortByFrequency = makeComparator((t) => t.meta.freq ?? TournamentFreq.values.first);
    final sortByStartTime = makeComparator((t) => t.startsAt);

    // Moves standard variant tournaments to the top.
    final sortStandardBeforeOtherVariants = makeComparator(
      (t) => t.meta.variant == Variant.standard ? 0 : 1,
    );

    // Moves tournaments without a max rating requirement to the top
    final sortByMaxRating = makeComparator((t) => t.meta.hasMaxRating ? 1 : 0);

    final sortedSystemTours = widget.viewMode == _ViewMode.upcoming
        ?
          // For upcoming tournaments, the user is probably looking for the ones starting soon, so put those at the top.
          systemTours.sorted(
            sortByStartTime
                .then(sortByFrequency)
                .then(sortStandardBeforeOtherVariants)
                .then(sortByMaxRating),
          )
        : systemTours
              .sorted(sortStandardBeforeOtherVariants.then(sortByMaxRating).then(sortByStartTime))
              .sortedBy((t) => t.meta.freq ?? TournamentFreq.values.first);

    final tournamentListItems = [
      ...sortedSystemTours.map((tournament) => _TournamentListItem(tournament: tournament)),
      ...userTours.map((tournament) => _TournamentListItem(tournament: tournament)),
    ];

    return HapticRefreshIndicator(
      key: _refreshIndicatorKey,
      onRefresh: () async => await ref.refresh(tournamentsProvider),
      child: ListView.separated(
        // Pulled down to refresh even when it is short.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: tournamentListItems.length + 1,
        separatorBuilder: (context, index) =>
            index > 0 && Theme.of(context).platform == TargetPlatform.iOS
            ? const PlatformDivider(height: 1, cupertinoHasLeading: true)
            : const SizedBox.shrink(),
        itemBuilder: (context, index) => index > 0
            ? tournamentListItems[index - 1]
            // The formats, if there is a choice.
            : formats.length < 2
            ? const SizedBox.shrink()
            : SingleChildScrollView(
                scrollDirection: .horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Row(
                  spacing: 8.0,
                  children: [
                    for (final choice in TournamentFormat.values)
                      if (formats.contains(choice))
                        PlatformChoiceChip(
                          label: Text(choice.label),
                          selected: format == choice,
                          onSelected: (isSelected) =>
                              setState(() => _format = isSelected ? choice : null),
                        ),
                  ],
                ),
              ),
      ),
    );
  }
}

Color? _iconColor(LightTournament tournament) {
  return tournament.meta.hasMaxRating
      ? LichessColors.purple
      : switch (tournament.meta.freq) {
          TournamentFreq.hourly => LichessColors.green,
          TournamentFreq.daily => LichessColors.blue,
          TournamentFreq.monthly => LichessColors.red,
          _ => null,
        };
}

class const _TournamentListItem({required final LightTournament tournament})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(tournament.meta.formatIcon, color: _iconColor(tournament)),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: tournament.meta.fullName),
            if (tournament.meta.isPrivate)
              const WidgetSpan(
                alignment: .middle,
                child: Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Icon(Icons.lock_outlined, size: 16.0),
                ),
              ),
          ],
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
      subtitle: Text(
        [
          tournament.meta.formatLabel(context.l10n),
          tournament.meta.timeControlLabel(context.l10n),
          if (tournament.meta.variant != Variant.standard)
            tournament.meta.variant.label(context.l10n),
          // Most are rated.
          if (!tournament.meta.rated) context.l10n.casual,
          tournament.meta.durationLabel(context.l10n),
        ].join(' • '),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            DateUtils.isSameDay(tournament.startsAt, DateTime.now())
                ? formatTimeOfDay(context, tournament.startsAt)
                : DateFormat.MMMd().format(tournament.startsAt),
            style: const TextStyle(fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: Colors.grey),
              children: [
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(Icons.group_outlined, size: 18),
                ),
                TextSpan(text: '${tournament.nbPlayers}', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
      onTap: () =>
          Navigator.of(context).pushHidingTabBar(TournamentScreen.buildRoute(tournament.id)),
    );
  }
}
