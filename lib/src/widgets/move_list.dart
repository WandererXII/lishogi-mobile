import 'package:collection/collection.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

const _scrollAnimationDuration = Duration(milliseconds: 200);
const _moveListOpacity = 0.8;

enum MoveListType() {
  inline,
  stacked,
}

class const MoveList({
  required final MoveListType type,

  /// The text of the moves.
  required final List<String> moves,

  /// The number of the first of the [moves].
  final int firstMoveNumber = 1,
  required final int currentMoveIndex,
  final Color? inlineColor,
  final BoxDecoration? inlineDecoration,
  final void Function(int moveIndex)? onSelectMove,
}) extends StatefulWidget {
  /// The height of an [MoveListType.inline] list.
  static const inlineHeight = 40.0;

  @override
  State<MoveList> createState() => _MoveListState();
}

class _MoveListState() extends State<MoveList> {
  final currentMoveKey = GlobalKey();
  final _debounce = Debouncer(const Duration(milliseconds: 100));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentMoveKey.currentContext != null) {
        Scrollable.ensureVisible(currentMoveKey.currentContext!, alignment: 0.5);
      }
    });
  }

  @override
  void dispose() {
    _debounce.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MoveList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _debounce(() {
      if (currentMoveKey.currentContext != null) {
        Scrollable.ensureVisible(
          currentMoveKey.currentContext!,
          alignment: 0.5,
          duration: _scrollAnimationDuration,
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.moves.asMap().entries;

    return widget.type == MoveListType.inline
        ? Container(
            decoration: widget.inlineDecoration,
            height: MoveList.inlineHeight,
            width: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(left: 5),
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final move in moves)
                    Row(
                      children: [
                        InlineMoveCount(
                          count: widget.firstMoveNumber + move.key,
                          color: widget.inlineColor,
                        ),
                        InlineMoveItem(
                          // cursor index starts at 0, move index starts at 1
                          key: widget.currentMoveIndex == move.key + 1 ? currentMoveKey : null,
                          move: move,
                          color: widget.inlineColor,
                          current: widget.currentMoveIndex == move.key + 1,
                          onSelectMove: widget.onSelectMove,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          )
        : Card(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Each move has its number, and there is room for two on a line.
                  for (final line in moves.slices(2))
                    Row(
                      children: [
                        for (final move in line)
                          Expanded(
                            child: Row(
                              children: [
                                StackedMoveCount(count: widget.firstMoveNumber + move.key),
                                Expanded(
                                  child: StackedMoveItem(
                                    // cursor index starts at 0, move index starts at 1
                                    key: widget.currentMoveIndex == move.key + 1
                                        ? currentMoveKey
                                        : null,
                                    move: move,
                                    current: widget.currentMoveIndex == move.key + 1,
                                    onSelectMove: widget.onSelectMove,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (line.length == 1) const Spacer(),
                      ],
                    ),
                ],
              ),
            ),
          );
  }
}

class const InlineMoveCount({required final int count, final Color? color})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 3),
      child: Text(
        '$count.',
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: color?.withValues(alpha: _moveListOpacity) ?? textShade(context, _moveListOpacity),
        ),
      ),
    );
  }
}

class const InlineMoveItem({
  required final MapEntry<int, String> move,
  final Color? color,
  final bool? current,
  final void Function(int moveIndex)? onSelectMove,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TapRipple(
      borderRadius: const BorderRadius.all(Radius.circular(4.0)),
      onTap: onSelectMove != null ? () => onSelectMove!(move.key + 1) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
        child: Text(
          move.value,
          style: TextStyle(
            fontWeight: current == true ? FontWeight.bold : FontWeight.w500,
            color: current != true
                ? color != null
                      ? color!.withValues(alpha: _moveListOpacity)
                      : textShade(context, _moveListOpacity)
                : ColorScheme.of(context).primary,
          ),
        ),
      ),
    );
  }
}

class const StackedMoveCount({required final int count}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40.0,
      child: Text(
        '$count.',
        style: TextStyle(fontWeight: FontWeight.w600, color: textShade(context, _moveListOpacity)),
      ),
    );
  }
}

class const StackedMoveItem({
  required final MapEntry<int, String> move,
  final bool? current,
  final void Function(int moveIndex)? onSelectMove,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TapRipple(
      borderRadius: const BorderRadius.all(Radius.circular(4.0)),
      onTap: onSelectMove != null ? () => onSelectMove!(move.key + 1) : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Text(
          move.value,
          style: TextStyle(
            fontWeight: current == true ? FontWeight.bold : null,
            color: current != true ? textShade(context, 0.8) : null,
          ),
        ),
      ),
    );
  }
}
