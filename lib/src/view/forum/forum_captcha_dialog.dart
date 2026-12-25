import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

/// Asks for the checkmate in one move of the captcha of the site.
///
/// Returns the answer to send with a post, or null if the user gave up.
Future<ForumCaptchaAnswer?> showForumCaptchaDialog(BuildContext context) =>
    showDialog<ForumCaptchaAnswer>(
      context: context,
      builder: (context) => const ForumCaptchaDialog(),
    );

class const ForumCaptchaDialog({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<ForumCaptchaDialog> createState() => _ForumCaptchaDialogState();
}

class _ForumCaptchaDialogState() extends ConsumerState<ForumCaptchaDialog> {
  /// The space around the dialog, and around the board in it.
  static const _margin = 24.0;
  static const _padding = 16.0;

  late ForumCaptcha _captcha;
  Position? _position;
  ShogiboardController? _controller;
  bool _hasFailedToLoad = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final captcha = await ref.read(forumRepositoryProvider).getCaptcha();
      final position = _withoutOwnHand(captcha.sfen);
      if (!mounted) return;
      setState(() {
        _captcha = captcha;
        _position = position;
        _controller = ShogiboardController(game: _gameData(position));
      });
    } catch (e) {
      debugPrint('Could not load the captcha: $e');
      if (mounted) setState(() => _hasFailedToLoad = true);
    }
  }

  /// The position without the pieces in hand of the side to move, as on the site: the answer is never
  /// a drop.
  static Position _withoutOwnHand(String sfen) {
    final position = positionFromSfen(sfen, rule: Rule.minishogi);
    final [board, turn, hands, ...] = position.sfen.split(' ');
    final others = hands.replaceAll(
      position.turn == Side.sente ? RegExp(r'\d*[A-Z]') : RegExp(r'\d*[a-z]'),
      '',
    );
    return positionFromSfen(
      '$board $turn ${others.isEmpty ? '-' : others} 1',
      rule: Rule.minishogi,
    );
  }

  void _retry() {
    setState(() => _hasFailedToLoad = false);
    _load();
  }

  GameData _gameData(Position position) => buildGameData(
    position: position,
    playerSide: position.turn == Side.sente ? PlayerSide.sente : PlayerSide.gote,
    boardHighlights: true,
  );

  Future<void> _onMove(MoveOrDrop move) async {
    if (move is! NormalMove) return;
    final position = _position!;
    final answer = (gameId: _captcha.gameId, move: '${move.from.name}${move.to.name}');
    setState(() => _error = null);
    _controller!.updatePosition(
      buildGameData(
        position: position.playUnchecked(move),
        playerSide: PlayerSide.none,
        lastMove: move,
        boardHighlights: true,
      ),
    );
    String error;
    try {
      if (await ref.read(forumRepositoryProvider).checkCaptcha(answer)) {
        if (mounted) Navigator.of(context).pop(answer);
        return;
      }
      if (!mounted) return;
      error = context.l10n.notACheckmate;
    } catch (e) {
      debugPrint('Could not check the captcha: $e');
      if (!mounted) return;
      error = context.l10n.mobileSomethingWentWrong;
    }
    setState(() => _error = error);
    _controller!.updatePosition(_gameData(position));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final position = _position;
    final screen = MediaQuery.sizeOf(context);
    final hasHands = position != null && position.sfen.split(' ')[2] != '-';
    final layout = BoardLayout.fit(
      rule: Rule.minishogi,
      maxWidth: (screen.width - 2 * (_margin + _padding)).clamp(0.0, 320.0),
      maxHeight: (screen.height - 260.0).clamp(160.0, 440.0),
      // Most have nothing in hand.
      placement: hasHands ? .aboveAndBelow : .none,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: _margin, vertical: 24.0),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_padding, 20.0, _padding, 8.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 12.0,
          children: [
            Text(
              position != null
                  ? context.l10n.xCheckmatesInOneMove(context.l10n.sideName(position.turn))
                  : context.l10n.thisIsAShogiCaptcha,
              style: TextTheme.of(context).titleMedium,
              textAlign: .center,
            ),
            SizedBox.fromSize(
              size: layout.size,
              child: position != null
                  ? BoardWidget(
                      layout: layout,
                      orientation: position.turn,
                      settings: ref
                          .watchBoardSettings(context, rule: Rule.minishogi)
                          .forPlay(context)
                          .copyWith(enablePremoves: false),
                      controller: _controller!,
                      onMove: (move, {viaDragAndDrop}) => _onMove(move),
                      // As on the site, the piece to move is told after a mistake.
                      shapes: {
                        if (_error != null)
                          if (_captcha.hint case final hint?)
                            Circle(color: ShapeColor.green.color, orig: hint),
                      },
                    )
                  : Center(
                      child: _hasFailedToLoad
                          ? FilledButton.tonal(onPressed: _retry, child: Text(context.l10n.retry))
                          : const CircularProgressIndicator.adaptive(),
                    ),
            ),
            Text(
              _error ?? (position != null ? context.l10n.thisIsAShogiCaptcha : ''),
              style: TextStyle(
                color: _error != null ? colorScheme.error : colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            Align(
              alignment: .centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
