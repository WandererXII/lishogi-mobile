import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/shogiboard.dart';
import 'package:lichess_mobile/src/widgets/board_theme_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_tab_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// The variants with their own piece sets. Dobutsu has only one, and the others use those of standard
/// shogi.
const _kVariants = [Variant.standard, Variant.chushogi, Variant.kyotoshogi];

class const PieceSetScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const PieceSetScreen());
  }

  @override
  ConsumerState<PieceSetScreen> createState() => _PieceSetScreenState();
}

class _PieceSetScreenState() extends ConsumerState<PieceSetScreen> {
  bool isLoading = false;

  Future<void> onChanged(PieceSet pieceSet) async {
    final notifier = ref.read(boardPreferencesProvider.notifier);
    switch (pieceSet) {
      case final StandardPieceSet set:
        notifier.setPieceSet(set);
      case final ChushogiPieceSet set:
        notifier.setChushogiPieceSet(set);
      case final KyotoshogiPieceSet set:
        notifier.setKyotoshogiPieceSet(set);
    }
    setState(() {
      isLoading = true;
    });
    try {
      await precachePieceImages(pieceSet);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    const pieceSize = Size(44 * kSquareAspectRatio, 44);

    return DefaultTabController(
      length: _kVariants.length,
      child: PlatformScaffold(
        appBar: PlatformAppBar(
          title: Text(context.l10n.pieceSet),
          actions: [if (isLoading) const PlatformAppBarLoadingIndicator()],
          bottom: PlatformTabBar(
            tabs: [for (final variant in _kVariants) variant.label(context.l10n)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final variant in _kVariants)
              SafeArea(
                child: ListView.separated(
                  itemCount: pieceSetsFor(variant.rule).length,
                  separatorBuilder: (_, _) => Theme.of(context).platform == TargetPlatform.iOS
                      ? const PlatformDivider()
                      : const SizedBox.shrink(),
                  itemBuilder: (context, index) {
                    final pieceSet = pieceSetsFor(variant.rule)[index];
                    final isSelected = boardPrefs.pieceSetFor(variant.rule) == pieceSet;
                    return ListTile(
                      trailing: isSelected ? const Icon(Icons.check) : null,
                      title: Text(pieceSet.label),
                      subtitle: Align(
                        alignment: .topLeft,
                        child: Stack(
                          children: [
                            BoardThemeThumbnail(theme: boardPrefs.boardTheme),
                            Row(
                              children: [
                                for (final role in _previewRoles(variant.rule))
                                  PieceWidget(
                                    piece: Piece(side: Side.sente, role: role),
                                    size: pieceSize,
                                    pieceAssets: pieceSet.assets,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      onTap: isLoading ? null : () => onChanged(pieceSet),
                      selected: isSelected,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The pieces that show what a set of [rule] looks like.
List<Role> _previewRoles(Rule rule) => switch (rule) {
  Rule.chushogi => const [.king, .lion, .queen, .dragon, .rook, .pawn],
  Rule.kyotoshogi => const [.king, .rook, .bishop, .gold, .silver, .pawn],
  _ => const [.king, .rook, .bishop, .silver, .pawn, .tokin],
};
