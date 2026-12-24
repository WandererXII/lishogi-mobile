import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_table_layout.dart';
import 'package:material_ui/material_ui.dart';

/// An empty board, with a message if the puzzle could not be loaded.
class const PuzzleErrorBoardWidget({final String? errorMessage}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watchBoardSettings(context).forPlay(context);

    return SafeArea(
      child: BoardTableLayout(
        boardBuilder: (layout) => StaticBoardWidget(
          layout: layout,
          orientation: Side.sente,
          sfen: kEmptySfen,
          settings: settings,
          boardOverlay: errorMessage != null
              ? Container(
                  decoration: BoxDecoration(
                    color: ColorScheme.of(context).surface,
                    borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                  ),
                  padding: const EdgeInsets.all(10.0),
                  child: Text(errorMessage!, textAlign: .center),
                )
              : null,
        ),
        top: const SizedBox.shrink(),
        bottom: const SizedBox.shrink(),
        side: const SizedBox.shrink(),
      ),
    );
  }
}
