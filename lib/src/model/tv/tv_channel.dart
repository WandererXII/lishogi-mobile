import 'package:dartshogi/dartshogi.dart' show Rule;
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';

/// The channels of lishogi TV.
enum TvChannel(final IconData icon) {
  standard(LichessIcons.crown),
  minishogi(LichessIcons.minishogi),
  chushogi(LichessIcons.chushogi),
  annanshogi(LichessIcons.annanshogi),
  kyotoshogi(LichessIcons.kyotoshogi),
  checkshogi(LichessIcons.checkshogi),
  dobutsu(LichessIcons.dobutsu),
  computer(LichessIcons.cogs);

  String label(AppLocalizations l10n) => switch (this) {
    TvChannel.standard => l10n.topGames,
    TvChannel.minishogi => l10n.minishogi,
    TvChannel.chushogi => l10n.chushogi,
    TvChannel.annanshogi => l10n.annanshogi,
    TvChannel.kyotoshogi => l10n.kyotoshogi,
    TvChannel.checkshogi => l10n.checkshogi,
    TvChannel.dobutsu => l10n.dobutsu,
    TvChannel.computer => l10n.computer,
  };

  /// The variant of the games of the channel. The computer channel is shown as standard.
  Rule get rule => Variant.nameMap[name]?.rule ?? Rule.shogi;

  static final IMap<String, TvChannel> nameMap = IMap(TvChannel.values.asNameMap());
}

extension TvChannelExtension on Pick {
  TvChannel asTvChannelOrThrow() {
    final value = this.required().value;
    if (value is TvChannel) {
      return value;
    }
    if (value is String) {
      if (TvChannel.nameMap.containsKey(value)) {
        return TvChannel.nameMap[value]!;
      }
    }
    throw PickException.fromPick(this, "can't be casted to TvChannel");
  }

  TvChannel? asTvChannelOrNull() {
    if (value == null) return null;
    try {
      return asTvChannelOrThrow();
    } catch (_) {
      return null;
    }
  }
}
