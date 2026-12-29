import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'account_pref_types.freezed.dart';
part 'account_pref_types.g.dart';

@Freezed(fromJson: true, toJson: true)
sealed class const AccountPrefState._() with _$AccountPrefState implements Serializable {
  const factory({
    // game display
    @JsonKey(unknownEnumValue: Zen.no) required Zen zenMode,
    @JsonKey(unknownEnumValue: MoveNotation.western) required MoveNotation notation,
    @Default(BooleanPref(false)) BooleanPref noRanks,
    @Default(BooleanPref(false)) BooleanPref noFlags,
    // game behavior
    required BooleanPref premove,
    @JsonKey(unknownEnumValue: Takeback.always) required Takeback takeback,
    required BooleanPref confirmResign,
    @JsonKey(unknownEnumValue: SubmitMove.correspondence) required SubmitMove submitMove,
    // clock
    @JsonKey(unknownEnumValue: Moretime.always) required Moretime moretime,
    @JsonKey(unknownEnumValue: ClockTenths.lessThan10s) required ClockTenths clockTenths,
    required BooleanPref clockSound,
    // privacy
    required BooleanPref follow,
    @JsonKey(unknownEnumValue: Challenge.always) required Challenge challenge,
    @JsonKey(unknownEnumValue: Message.always) required Message message,
  }) = _AccountPrefState;

  factory fromJson(Map<String, dynamic> json) {
    try {
      return _$AccountPrefStateFromJson(json);
    } catch (_) {
      return defaultAccountPreferences;
    }
  }
}

const defaultAccountPreferences = AccountPrefState(
  zenMode: Zen.no,
  notation: MoveNotation.western,
  premove: BooleanPref(true),
  takeback: Takeback.always,
  moretime: Moretime.always,
  clockTenths: ClockTenths.lessThan10s,
  clockSound: BooleanPref(true),
  confirmResign: BooleanPref(true),
  submitMove: SubmitMove.correspondence,
  follow: BooleanPref(true),
  challenge: Challenge.always,
  message: Message.always,
);

abstract class AccountPref<T>() {
  T get value;
  String get toFormData;
}

class const BooleanPref(@override final bool value) implements AccountPref<bool> {
  @override
  String get toFormData => value ? '1' : '0';

  factory fromJson(dynamic json) {
    if (json is bool) {
      return BooleanPref(json);
    } else if (json is int) {
      return BooleanPref(json != 0);
    }
    return const BooleanPref(false);
  }

  bool toJson() => value;

  static BooleanPref fromInt(int value) {
    switch (value) {
      case 1:
        return const BooleanPref(true);
      case 0:
        return const BooleanPref(false);
      default:
        throw Exception('Invalid value for BooleanPref');
    }
  }
}

enum Zen(@override final int value) implements AccountPref<int> {
  @JsonValue(0)
  no(0),
  @JsonValue(1)
  yes(1);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case Zen.no:
        return l10n.no;
      case Zen.yes:
        return l10n.yes;
    }
  }

  static Zen fromInt(int value) {
    switch (value) {
      case 0:
        return Zen.no;
      case 1:
        return Zen.yes;
      default:
        throw Exception('Invalid value for Zen');
    }
  }
}

enum Takeback(@override final int value) implements AccountPref<int> {
  @JsonValue(1)
  never(1),
  @JsonValue(2)
  casual(2),
  @JsonValue(3)
  always(3);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case Takeback.never:
        return l10n.never;
      case Takeback.casual:
        return l10n.preferencesInCasualGamesOnly;
      case Takeback.always:
        return l10n.always;
    }
  }

  static Takeback fromInt(int value) {
    switch (value) {
      case 1:
        return Takeback.never;
      case 2:
        return Takeback.casual;
      case 3:
        return Takeback.always;
      default:
        throw Exception('Invalid value for Takeback');
    }
  }
}

enum Moretime(@override final int value) implements AccountPref<int> {
  @JsonValue(1)
  never(1),
  @JsonValue(2)
  casual(2),
  @JsonValue(3)
  always(3);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case Moretime.never:
        return l10n.never;
      case Moretime.casual:
        return l10n.preferencesInCasualGamesOnly;
      case Moretime.always:
        return l10n.always;
    }
  }

  static Moretime fromInt(int value) {
    switch (value) {
      case 1:
        return Moretime.never;
      case 2:
        return Moretime.casual;
      case 3:
        return Moretime.always;
      default:
        throw Exception('Invalid value for Moretime');
    }
  }
}

enum ClockTenths(@override final int value) implements AccountPref<int> {
  @JsonValue(0)
  never(0),
  @JsonValue(1)
  lessThan10s(1),
  @JsonValue(2)
  always(2);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case ClockTenths.never:
        return l10n.never;
      case ClockTenths.lessThan10s:
        return l10n.preferencesWhenTimeRemainingLessThanTenSeconds;
      case ClockTenths.always:
        return l10n.always;
    }
  }

  static ClockTenths fromInt(int value) {
    switch (value) {
      case 0:
        return ClockTenths.never;
      case 1:
        return ClockTenths.lessThan10s;
      case 2:
        return ClockTenths.always;
      default:
        throw Exception('Invalid value for ClockTenths: $value');
    }
  }
}

enum Challenge(@override final int value) implements AccountPref<int> {
  @JsonValue(1)
  never(1),
  @JsonValue(2)
  rating(2),
  @JsonValue(3)
  friends(3),
  @JsonValue(4)
  always(4);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case Challenge.never:
        return l10n.never;
      case Challenge.rating:
        return l10n.ifRatingIsPlusMinusX('300');
      case Challenge.friends:
        return l10n.onlyFriends;
      case Challenge.always:
        return l10n.always;
    }
  }

  static Challenge fromInt(int value) {
    switch (value) {
      case 1:
        return Challenge.never;
      case 2:
        return Challenge.rating;
      case 3:
        return Challenge.friends;
      case 4:
        return Challenge.always;
      default:
        throw Exception('Invalid value for Challenge');
    }
  }
}

enum Message(@override final int value) implements AccountPref<int> {
  @JsonValue(1)
  never(1),
  @JsonValue(2)
  friends(2),
  @JsonValue(3)
  always(3);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) {
    switch (this) {
      case Message.never:
        return l10n.mobileOnlyExistingConversations;
      case Message.friends:
        return l10n.onlyFriends;
      case Message.always:
        return l10n.always;
    }
  }

  static Message fromInt(int value) {
    switch (value) {
      case 1:
        return Message.never;
      case 2:
        return Message.friends;
      case 3:
        return Message.always;
      default:
        throw Exception('Invalid value for Message');
    }
  }
}

/// The games in which the player has to confirm each move.
enum SubmitMove(@override final int value) implements AccountPref<int> {
  @JsonValue(0)
  never(0),

  /// In games with some days per turn.
  @JsonValue(4)
  correspondence(4),

  /// In games with some days per turn, and those without any limit.
  @JsonValue(1)
  correspondenceAndUnlimited(1),
  @JsonValue(2)
  always(2);

  @override
  String get toFormData => value.toString();

  String label(AppLocalizations l10n) => switch (this) {
    .never => l10n.never,
    .correspondence => l10n.correspondence,
    .correspondenceAndUnlimited => l10n.preferencesCorrespondenceAndUnlimited,
    .always => l10n.always,
  };

  static SubmitMove fromInt(int value) =>
      values.firstWhere((v) => v.value == value, orElse: () => correspondence);

  /// Whether moves have to be confirmed in a game with this time control.
  bool isEnabledFor({required bool isRealTime, required bool hasDaysPerTurn}) => switch (this) {
    .never => false,
    .correspondence => hasDaysPerTurn,
    .correspondenceAndUnlimited => !isRealTime,
    .always => true,
  };
}

/// The value of the `notation` preference, sent as a number.
class const NotationPref(@override final MoveNotation value) implements AccountPref<MoveNotation> {
  @override
  String get toFormData => value.serverId.toString();
}
