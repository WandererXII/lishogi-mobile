import 'package:dartshogi/dartshogi.dart' show Side;
import 'package:deep_pick/deep_pick.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'challenge.freezed.dart';
part 'challenge.g.dart';

abstract mixin class BaseChallenge() {
  Variant get variant;
  ChallengeTimeControlType get timeControl;
  ClockConfig? get clock;
  int? get days;
  bool get rated;
  SideChoice get sideChoice;
  String? get initialSfen;

  Perf get perf => Perf.of(variant, hasClock: clock != null);

  /// The name of the handicap the game starts from, if it is one.
  String? get handicap =>
      initialSfen != null ? handicapName(initialSfen!, rule: variant.rule) : null;
}

/// A challenge already created server-side.
@Freezed(fromJson: true, toJson: true)
sealed class const Challenge._() with _$Challenge, BaseChallenge implements BaseChallenge {
  const factory({
    int? socketVersion,
    required ChallengeId id,
    GameFullId? gameFullId,
    required ChallengeStatus status,
    required Variant variant,
    required ChallengeTimeControlType timeControl,
    required bool rated,
    ClockConfig? clock,
    int? days,
    required SideChoice sideChoice,
    ChallengeUser? challenger,
    ChallengeUser? destUser,
    ChallengeDeclineReason? declineReason,
    String? initialSfen,
    ChallengeDirection? direction,
    GameId? rematchOf,

    /// The game of a tournament that the challenge is for: the id of its arrangement.
    String? arrangementId,
  }) = _Challenge;

  factory fromJson(Map<String, dynamic> json) => _$ChallengeFromJson(json);

  factory fromServerJson(Map<String, dynamic> json) {
    final jsonPick = pick(json).required();
    // A challenge shown or created comes with the version of its socket next to it.
    final challengePick = jsonPick('challenge');
    if (challengePick.value == null) return _challengeFromPick(jsonPick);
    return _challengeFromPick(challengePick.required())
        .copyWith(socketVersion: jsonPick('socketVersion').asIntOrNull());
  }

  factory fromPick(RequiredPick pick) => _challengeFromPick(pick);

  /// The side of the reader: the server gives the one the challenger chose, null when random.
  Side? get mySide {
    final challengerSide = switch (sideChoice) {
      .sente => Side.sente,
      .gote => Side.gote,
      .random => null,
    };
    return direction == .outward ? challengerSide : challengerSide?.opposite;
  }

  /// The description of the challenge.
  String description(AppLocalizations l10n) {
    final time = switch (timeControl) {
      ChallengeTimeControlType.clock => clock!.display,
      ChallengeTimeControlType.correspondence => '${l10n.daysPerTurn}: $days',
      ChallengeTimeControlType.unlimited => '∞',
    };

    final side = switch (mySide) {
      Side.sente => '☗ ${SideChoice.sente.label(l10n)}',
      Side.gote => '☖ ${SideChoice.gote.label(l10n)}',
      null => SideChoice.random.label(l10n),
    };

    final mode = rated ? l10n.rated : l10n.casual;

    return [
      side,
      mode,
      time,
      ?handicap,
      if (variant != Variant.standard) variant.label(l10n),
    ].join(' • ');
  }

  bool get isOpenOrRealTime => timeControl == ChallengeTimeControlType.clock || destUser == null;
}

/// A challenge request to play a game with another user.
@freezed
sealed class const ChallengeRequest._()
    with _$ChallengeRequest, BaseChallenge
    implements BaseChallenge {
  const factory({
    // If null, it's an open challenge that anyone (even anonymous users) can accept.
    LightUser? destUser,
    required Variant variant,
    required ChallengeTimeControlType timeControl,
    ClockConfig? clock,
    int? days,
    required bool rated,
    required SideChoice sideChoice,
    String? initialSfen,
  }) = _ChallengeRequest;

  Map<String, dynamic> get toRequestBody {
    return {
      'variant': variant.name,
      if (clock case final clock?) ...{
        'clock.limit': clock.time.toString(),
        'clock.increment': clock.increment.toString(),
        'clock.byoyomi': clock.byoyomi.toString(),
        'clock.periods': clock.totalPeriods.toString(),
      },
      if (days != null) 'days': days.toString(),
      'rated': rated.toString(),
      'sfen': ?initialSfen,
      if (sideChoice != SideChoice.random) 'color': sideChoice.name,
    };
  }

  bool get isOpenOrRealTime => timeControl == ChallengeTimeControlType.clock || destUser == null;
}

/// The user response of a challenge request.
///
/// It can be:
/// - [ChallengeResponseCancelled]: The challenge was cancelled.
/// - [ChallengeResponseAccepted]: The challenge was accepted and a game was created.
/// - [ChallengeResponseDeclined]: The challenge was declined.
sealed class ChallengeResponse();

/// The [ChallengeResponse] when challenge was cancelled.
@freezed
sealed class ChallengeResponseCancelled
    with _$ChallengeResponseCancelled
    implements ChallengeResponse {
  const factory() = _ChallengeResponseCancelled;
}

/// The [ChallengeResponse] when challenge was accepted and a game was created.
@freezed
sealed class ChallengeResponseAccepted
    with _$ChallengeResponseAccepted
    implements ChallengeResponse {
  const factory({required GameFullId gameFullId}) = _ChallengeResponseAccepted;
}

/// The [ChallengeResponse] when challenge was declined.
@freezed
sealed class ChallengeResponseDeclined
    with _$ChallengeResponseDeclined
    implements ChallengeResponse {
  const factory({required Challenge challenge, required ChallengeDeclineReason? declineReason}) =
      _ChallengeResponseDeclined;
}

enum ChallengeDirection() {
  outward,
  inward,
}

enum ChallengeStatus() {
  created,
  offline,
  canceled,
  declined,
  accepted,
}

enum ChallengeTimeControlType() {
  unlimited,
  clock,
  correspondence;

  String label(AppLocalizations l10n) => switch (this) {
    ChallengeTimeControlType.unlimited => l10n.unlimited,
    ChallengeTimeControlType.clock => l10n.clock,
    ChallengeTimeControlType.correspondence => l10n.correspondence,
  };
}

enum ChallengeDeclineReason() {
  generic,
  later,
  tooFast,
  tooSlow,
  timeControl,
  rated,
  casual,
  standard,
  variant,
  noBot,
  onlyBot;

  String label(AppLocalizations l10n) => switch (this) {
    ChallengeDeclineReason.generic => l10n.mobileChallengeDeclineGeneric,
    ChallengeDeclineReason.later => l10n.mobileChallengeDeclineLater,
    ChallengeDeclineReason.tooFast => l10n.mobileChallengeDeclineTooFast,
    ChallengeDeclineReason.tooSlow => l10n.mobileChallengeDeclineTooSlow,
    ChallengeDeclineReason.timeControl => l10n.mobileChallengeDeclineTimeControl,
    ChallengeDeclineReason.rated => l10n.mobileChallengeDeclineRated,
    ChallengeDeclineReason.casual => l10n.mobileChallengeDeclineCasual,
    ChallengeDeclineReason.standard => l10n.mobileChallengeDeclineStandard,
    ChallengeDeclineReason.variant => l10n.mobileChallengeDeclineVariant,
    ChallengeDeclineReason.noBot => l10n.mobileChallengeDeclineNoBot,
    ChallengeDeclineReason.onlyBot => l10n.mobileChallengeDeclineOnlyBot,
  };
}

typedef ChallengeUser = ({LightUser user, int? rating, bool? provisionalRating, int? lagRating});

extension ChallengeExtension on Pick {
  ChallengeDirection asChallengeDirectionOrThrow() {
    final value = this.required().value;
    if (value is ChallengeDirection) {
      return value;
    }
    if (value is String) {
      switch (value) {
        case 'outward' || 'out':
          return ChallengeDirection.outward;
        case 'inward' || 'in':
          return ChallengeDirection.inward;
        default:
          throw PickException.fromPick(
            this,
            "can't be casted to ChallengeDirection",
            detail: 'invalid string',
          );
      }
    }
    throw PickException.fromPick(this, "can't be casted to ChallengeDirection");
  }

  ChallengeDirection? asChallengeDirectionOrNull() {
    if (value == null) return null;
    try {
      return asChallengeDirectionOrThrow();
    } catch (_) {
      return null;
    }
  }

  ChallengeStatus asChallengeStatusOrThrow() {
    final value = this.required().value;
    if (value is ChallengeStatus) {
      return value;
    }
    if (value is String) {
      switch (value) {
        case 'created':
          return ChallengeStatus.created;
        case 'offline':
          return ChallengeStatus.offline;
        case 'canceled':
          return ChallengeStatus.canceled;
        case 'declined':
          return ChallengeStatus.declined;
        case 'accepted':
          return ChallengeStatus.accepted;
        default:
          throw PickException.fromPick(
            this,
            "can't be casted to ChallengeStatus",
            detail: 'invalid string',
          );
      }
    }
    throw PickException.fromPick(this, "can't be casted to ChallengeStatus");
  }

  ChallengeStatus? asChallengeStatusOrNull() {
    if (value == null) return null;
    try {
      return asChallengeStatusOrThrow();
    } catch (_) {
      return null;
    }
  }

  ChallengeTimeControlType asChallengeTimeControlTypeOrThrow() {
    final value = this.required().value;
    if (value is ChallengeTimeControlType) {
      return value;
    }
    if (value is String) {
      switch (value) {
        case 'unlimited':
          return ChallengeTimeControlType.unlimited;
        case 'clock':
          return ChallengeTimeControlType.clock;
        case 'correspondence':
          return ChallengeTimeControlType.correspondence;
        default:
          throw PickException.fromPick(
            this,
            "can't be casted to ChallengeTimeControlType",
            detail: 'invalid string',
          );
      }
    }
    throw PickException.fromPick(this, "can't be casted to ChallengeTimeControlType");
  }

  ChallengeTimeControlType? asChallengeTimeControlTypeOrNull() {
    if (value == null) return null;
    try {
      return asChallengeTimeControlTypeOrThrow();
    } catch (_) {
      return null;
    }
  }

  SideChoice asSideChoiceOrThrow() {
    final value = this.required().value;
    if (value is SideChoice) {
      return value;
    }
    if (value is String) {
      switch (value) {
        case 'random':
          return SideChoice.random;
        case 'sente':
          return SideChoice.sente;
        case 'gote':
          return SideChoice.gote;
        default:
          throw PickException.fromPick(
            this,
            "can't be casted to SideChoice",
            detail: 'invalid string',
          );
      }
    }
    throw PickException.fromPick(this, "can't be casted to SideChoice");
  }

  SideChoice? asSideChoiceOrNull() {
    if (value == null) return null;
    try {
      return asSideChoiceOrThrow();
    } catch (_) {
      return null;
    }
  }

  ChallengeDeclineReason asDeclineReasonOrThrow() {
    final value = this.required().value;
    if (value is ChallengeDeclineReason) {
      return value;
    }
    if (value is String) {
      return ChallengeDeclineReason.values.firstWhere(
        (element) => element.name == value,
        orElse: () => throw PickException.fromPick(
          this,
          "can't be casted to ChallengeDeclineReason",
          detail: 'invalid string',
        ),
      );
    }
    throw PickException.fromPick(this, "can't be casted to ChallengeDeclineReason");
  }

  ChallengeDeclineReason? asDeclineReasonOrNull() {
    if (value == null) return null;
    try {
      return asDeclineReasonOrThrow();
    } catch (_) {
      return null;
    }
  }
}

Challenge _challengeFromPick(RequiredPick pick) {
  return Challenge(
    socketVersion: pick('socketVersion').asIntOrNull(),
    id: pick('id').asChallengeIdOrThrow(),
    gameFullId: pick('fullId').asGameFullIdOrNull(),
    status: pick('status').asChallengeStatusOrThrow(),
    variant: pick('variant').asVariantOrThrow(),
    timeControl: pick('timeControl', 'type').asChallengeTimeControlTypeOrThrow(),
    clock: pick('timeControl', 'type').asStringOrNull() == 'clock'
        ? ClockConfig.fromPick(pick('timeControl').required())
        : null,
    days: pick('timeControl', 'daysPerTurn').asIntOrNull(),
    rated: pick('rated').asBoolOrThrow(),
    sideChoice: pick('color').asSideChoiceOrThrow(),
    challenger: pick('challenger').letOrNull((challengerPick) {
      final challengerUser = pick('challenger').asLightUserOrThrow();
      return (
        user: challengerUser,
        rating: challengerPick('rating').asIntOrNull(),
        provisionalRating: challengerPick('provisional').asBoolOrNull(),
        lagRating: challengerPick('lag').asIntOrNull(),
      );
    }),
    destUser: pick('destUser').letOrNull((destPick) {
      final destUser = pick('destUser').asLightUserOrThrow();
      return (
        user: destUser,
        rating: destPick('rating').asIntOrNull(),
        provisionalRating: destPick('provisional').asBoolOrNull(),
        lagRating: destPick('lag').asIntOrNull(),
      );
    }),
    initialSfen: pick('initialSfen').asStringOrNull(),
    direction: pick('direction').asChallengeDirectionOrNull(),
    declineReason: pick('declineReasonKey').asDeclineReasonOrNull(),
    rematchOf: pick('rematchOf').asGameIdOrNull(),
    arrangementId: pick('tourInfo', 'arrId').asStringOrNull(),
  );
}
