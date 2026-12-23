import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/forecast.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';

void main() {
  final bishopPawn = UsiPath.fromUsiMoves(['7g7f']);
  final bishopLines = UsiPath.fromUsiMoves(['7g7f', '3c3d']);
  final staticRook = UsiPath.fromUsiMoves(['7g7f', '3c3d', '2g2f']);
  final rookPawn = UsiPath.fromUsiMoves(['2g2f']);
  final rookPawns = UsiPath.fromUsiMoves(['2g2f', '8c8d']);
  final rookReply = UsiPath.fromUsiMoves(['7g7f', '8c8d']);
  final closedLine = UsiPath.fromUsiMoves(['7g7f', '3c3d', '6g6f']);

  group('adding a line', () {
    void expectNoCollision(Forecast forecast, UsiPath firstPath, UsiPath secondPath) => expect(
      forecast.add(firstPath).add(secondPath),
      forecast.copyWith(lines: [secondPath, firstPath].lock),
    );

    void expectCollision(Forecast forecast, UsiPath firstPath, UsiPath secondPath) => expect(
      forecast.add(firstPath).add(secondPath),
      forecast.copyWith(lines: [secondPath].lock),
    );

    test('extending an existing forecast', () {
      expect(
        Forecast(
          onMyTurn: false,
          lines: [rookPawns, bishopLines].lock,
        ).add(UsiPath.join(bishopLines, UsiPath.fromUsiMoves(['2g2f', '4c4d']))),
        Forecast(
          onMyTurn: false,
          lines: [
            UsiPath.join(bishopLines, UsiPath.fromUsiMoves(['2g2f', '4c4d'])),
            rookPawns,
          ].lock,
        ),
      );
    });

    group("on the current player's turn:", () {
      const forecast = Forecast(onMyTurn: true, lines: IList.empty());
      test('single-ply forecasts cannot collide', () {
        expectNoCollision(forecast, bishopPawn, rookPawn);
        expectNoCollision(forecast, rookPawn, bishopPawn);
      });
      test('forecasts with the first divergence on an even index >= 2 collide', () {
        expectCollision(forecast, closedLine, staticRook);
        expectCollision(forecast, staticRook, closedLine);
      });
    });

    group("on the other player's turn:", () {
      const forecast = Forecast(onMyTurn: false, lines: IList.empty());
      test('forecasts with the first divergence on an odd index collide', () {
        expectCollision(forecast, bishopLines, rookReply);
      });
      test('forecasts with a divergence on an even ply do not collide', () {
        expectNoCollision(forecast, rookPawns, bishopLines);
        expectNoCollision(forecast, bishopLines, rookPawns);
      });
    });
  });

  group('isCandidate', () {
    final forecastWithBishopLines = Forecast(onMyTurn: true, lines: [bishopLines].lock);

    test('prefixes of existing lines are not candidates', () {
      expect(forecastWithBishopLines.isCandidate(bishopLines), false);
    });
    test('extensions of existing lines are candidates', () {
      expect(forecastWithBishopLines.isCandidate(staticRook), true);
    });
    test('divergent lines are candidates', () {
      expect(forecastWithBishopLines.isCandidate(rookPawns), true);
    });
    test('empty lines are not candidates', () {
      expect(forecastWithBishopLines.isCandidate(UsiPath.empty), false);
    });
    group("on the current player's turn", () {
      test('single-ply lines are candidates', () {
        expect(forecastWithBishopLines.isCandidate(rookPawn), true);
      });
    });
    group("on the other player's turn", () {
      final forecastNotMyTurn = forecastWithBishopLines.copyWith(onMyTurn: false);
      test('single-ply lines are not candidates', () {
        expect(forecastNotMyTurn.isCandidate(rookPawn), false);
      });
      test('double-ply lines are candidates', () {
        expect(forecastNotMyTurn.isCandidate(rookPawns), true);
      });
    });
  });
}
