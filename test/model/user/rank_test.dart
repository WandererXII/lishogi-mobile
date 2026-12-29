import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/rank.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

const _user = LightUser(id: UserId('sora'), name: 'Sora');
const _bot = LightUser(id: UserId('bot'), name: 'Bot', title: 'BOT');

void main() {
  test('gives the ranks of lishogi', () {
    // The table of modules/rating/src/main/Rank.scala, added up from 400.
    const steps = [
      ...[75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 100],
      ...[100, 100, 100, 125, 150, 150, 225],
    ];
    expect(UserRank.values, hasLength(steps.length + 1));
    var min = 400;
    for (final (i, step) in steps.indexed) {
      expect(UserRank.fromRating(min), UserRank.values[i], reason: '$min');
      min += step;
      expect(UserRank.fromRating(min - 1), UserRank.values[i], reason: '${min - 1}');
    }
    expect(UserRank.fromRating(min), UserRank.dan8);
    expect(UserRank.fromRating(100), UserRank.kyu15);
    expect(UserRank.fromRating(5000), UserRank.dan8);
  });

  test('has no rank without a stable rating, or for a bot', () {
    expect(UserRank.of(_user, rating: 1500), UserRank.kyu1);
    expect(UserRank.of(_user, rating: 1500, provisional: true), isNull);
    expect(UserRank.of(_user, rating: null), isNull);
    expect(UserRank.of(null, rating: 1500), isNull);
    expect(UserRank.of(_bot, rating: 1500), isNull);
  });

  test('is written in Japanese only in Japanese', () {
    expect(UserRank.dan1.label('ja'), '初段');
    expect(UserRank.dan1.label('en'), '1-Dan');
    expect(UserRank.kyu5.label('fr'), '5-kyu');
  });
}
