import 'package:dartshogi/dartshogi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/view/forum/forum_captcha_dialog.dart';
import 'package:shogiground/shogiground.dart';

/// Plays a move in the open [ForumCaptchaDialog].
Future<void> playCaptchaMove(WidgetTester tester, String from, String to) async {
  final board = find.descendant(
    of: find.byType(ForumCaptchaDialog),
    matching: find.byType(Shogiboard),
  );
  final rect = tester.getRect(board);
  final geometry = ShogiboardGeometry(
    dimensions: dimensions(Rule.minishogi),
    width: rect.width,
    orientation: Side.sente,
  );
  for (final square in [from, to]) {
    await tester.tapAt(rect.topLeft + geometry.squareRect(Square.parse(square)!).center);
    await tester.pump();
  }
  // The rook may promote in the last rank: whatever is chosen, the answer is the same.
  if (to == '2a') {
    await tester.tapAt(rect.topLeft + geometry.squareRect(Square.parse(to)!).center);
  }
  await tester.pumpAndSettle();
}

/// Finds the mate of the captcha of `captchaAnswer`.
Future<void> solveCaptcha(WidgetTester tester) => playCaptchaMove(tester, '2c', '2a');
