import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';

/// The channels of lishogi TV that the app can show: those of the variants are left out.
enum TvChannel(final IconData icon) {
  standard(LichessIcons.crown),
  computer(LichessIcons.cogs);

  String label(AppLocalizations l10n) => switch (this) {
    TvChannel.standard => l10n.topGames,
    TvChannel.computer => l10n.computer,
  };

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
