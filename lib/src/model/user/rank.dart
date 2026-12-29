import 'package:lichess_mobile/src/model/user/user.dart';

/// The grades of shogi that lishogi gives for a rating, from the lowest to the highest.
///
/// In sync with `modules/rating/src/main/Rank.scala` of lishogi.
enum UserRank(
  /// The lowest rating of the rank.
  final int minRating,
  final String englishName,
  final String japaneseName,
) {
  kyu15(400, '15-kyu', '15級'),
  kyu14(475, '14-kyu', '14級'),
  kyu13(550, '13-kyu', '13級'),
  kyu12(625, '12-kyu', '12級'),
  kyu11(700, '11-kyu', '11級'),
  kyu10(775, '10-kyu', '10級'),
  kyu9(850, '9-kyu', '9級'),
  kyu8(925, '8-kyu', '8級'),
  kyu7(1000, '7-kyu', '7級'),
  kyu6(1075, '6-kyu', '6級'),
  kyu5(1150, '5-kyu', '5級'),
  kyu4(1225, '4-kyu', '4級'),
  kyu3(1300, '3-kyu', '3級'),
  kyu2(1375, '2-kyu', '2級'),
  kyu1(1450, '1-kyu', '1級'),
  dan1(1550, '1-Dan', '初段'),
  dan2(1650, '2-Dan', '二段'),
  dan3(1750, '3-Dan', '三段'),
  dan4(1850, '4-Dan', '四段'),
  dan5(1975, '5-Dan', '五段'),
  dan6(2125, '6-Dan', '六段'),
  dan7(2275, '7-Dan', '七段'),
  dan8(2500, '8-Dan', '八段');

  /// The rank of a [rating], which must not be provisional.
  static UserRank fromRating(int rating) =>
      values.lastWhere((rank) => rating >= rank.minRating, orElse: () => values.first);

  /// The rank shown before the name of a player, null if there is none: a provisional rating gives
  /// no rank, and a bot is only called a bot.
  static UserRank? of(LightUser? user, {required int? rating, bool? provisional}) =>
      user == null || user.isBot || rating == null || provisional == true
      ? null
      : fromRating(rating);

  /// Like the website, the name is Japanese in Japanese only.
  String label(String languageCode) => languageCode == 'ja' ? japaneseName : englishName;
}
