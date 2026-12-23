import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/shogiboard.dart';
import 'package:lichess_mobile/src/widgets/board_theme_thumbnail.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

class const PieceSetScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const PieceSetScreen());
  }

  @override
  ConsumerState<PieceSetScreen> createState() => _PieceSetScreenState();
}

class _PieceSetScreenState() extends ConsumerState<PieceSetScreen> {
  bool isLoading = false;

  Future<void> onChanged(StandardPieceSet? value) async {
    if (value != null) {
      ref.read(boardPreferencesProvider.notifier).setPieceSet(value);
      setState(() {
        isLoading = true;
      });
      try {
        await precachePieceImages(value);
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  static const _pieces = [
    Piece(side: Side.sente, role: Role.king),
    Piece(side: Side.sente, role: Role.rook),
    Piece(side: Side.sente, role: Role.bishop),
    Piece(side: Side.sente, role: Role.silver),
    Piece(side: Side.sente, role: Role.pawn),
    Piece(side: Side.sente, role: Role.tokin),
  ];

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    const pieceSize = Size(44 * kSquareAspectRatio, 44);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Text(context.l10n.pieceSet),
        actions: [if (isLoading) const PlatformAppBarLoadingIndicator()],
      ),
      body: SafeArea(
        child: ListView.separated(
          itemCount: StandardPieceSet.values.length,
          separatorBuilder: (_, _) => Theme.of(context).platform == TargetPlatform.iOS
              ? const PlatformDivider()
              : const SizedBox.shrink(),
          itemBuilder: (context, index) {
            final pieceSet = StandardPieceSet.values[index];
            return ListTile(
              trailing: boardPrefs.pieceSet == pieceSet ? const Icon(Icons.check) : null,
              title: Text(pieceSet.label),
              subtitle: Align(
                alignment: .topLeft,
                child: Stack(
                  children: [
                    ColorAdjustFilter(
                      brightness: boardPrefs.effectiveBrightness(Theme.of(context).brightness),
                      hue: boardPrefs.hue,
                      child: BoardThemeThumbnail(theme: boardPrefs.boardTheme),
                    ),
                    Row(
                      children: [
                        for (final piece in _pieces)
                          PieceWidget(piece: piece, size: pieceSize, pieceAssets: pieceSet.assets),
                      ],
                    ),
                  ],
                ),
              ),
              onTap: isLoading ? null : () => onChanged(pieceSet),
              selected: boardPrefs.pieceSet == pieceSet,
            );
          },
        ),
      ),
    );
  }
}
