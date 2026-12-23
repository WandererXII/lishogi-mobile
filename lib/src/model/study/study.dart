import 'package:dartshogi/dartshogi.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chat/chat_message.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game_socket_events.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

part 'study.freezed.dart';
part 'study.g.dart';

@freezed
sealed class const Study._() with _$Study {
  const factory({
    required StudyId id,
    required String name,
    required bool liked,
    required int likes,
    required UserId? ownerId,
    required StudyFeatures features,
    required IList<String> topics,
    required IList<StudyChapterMeta> chapters,
    required StudyChapter chapter,
    required IMap<UserId, StudyMember> members,
    ChatData? chat,
    int? socketVersion,
  }) = _Study;

  /// The owner of the study.
  StudyMember? get owner => ownerId != null ? members[ownerId!]! : null;

  /// Returns the index of the chapter with the given [chapterId].
  ///
  /// Searches through the list of chapters and returns the index of the first
  /// chapter that matches the provided [chapterId]. If no chapter is found,
  /// returns -1.
  ///
  /// [chapterId] - The ID of the chapter to find.
  ///
  /// Returns the index of the chapter if found, otherwise -1.
  int getChapterIndex(StudyChapterId chapterId) {
    return chapters.indexWhere((c) => c.id == chapterId);
  }

  StudyChapterMeta get currentChapterMeta => chapters.firstWhere((c) => c.id == chapter.id);

  factory fromServerJson(Map<String, Object?> json) {
    return _studyFromPick(pick(json).required());
  }
}

/// A study with the content of one of its chapters.
@freezed
sealed class const StudyData._() with _$StudyData {
  const factory({
    required Study study,

    /// The tree of the chapter. Null if its initial position is illegal.
    required Root? tree,

    /// The computer analysis of the chapter, if there is one.
    ServerAnalysis? serverAnalysis,
  }) = _StudyData;

  factory fromServerJson(Map<String, Object?> json) {
    final study = Study.fromServerJson(json);
    final treeParts = pick(json, 'analysis', 'treeParts');
    final rule = study.chapter.setup.variant.rule;
    final position = tryPositionFromSfen(treeParts(0, 'sfen').asStringOrThrow(), rule: rule);
    return StudyData(
      study: study,
      tree: position != null ? Root.fromServerPick(treeParts, rule: rule) : null,
      serverAnalysis: pick(json, 'analysis', 'analysis').letOrNull(ServerAnalysis.fromPick),
    );
  }
}

Study _studyFromPick(RequiredPick pick) {
  final study = pick('study');
  return Study(
    id: study('id').asStudyIdOrThrow(),
    name: study('name').asStringOrThrow(),
    liked: study('liked').asBoolOrThrow(),
    likes: study('likes').asIntOrThrow(),
    ownerId: study('ownerId').asUserIdOrNull(),
    chat: study('chat').letOrNull((p) => chatDataFromPick(p)),
    socketVersion: study('socketVersion').asIntOrNull(),
    features: (
      cloneable: study('features', 'cloneable').asBoolOrFalse(),
      chat: study('features', 'chat').asBoolOrFalse(),
      sticky: study('features', 'sticky').asBoolOrFalse(),
    ),
    topics: study('topics').asListOrThrow((pick) => pick.asStringOrThrow()).lock,
    chapters: study('chapters')
        .asListOrThrow((pick) => StudyChapterMeta.fromJson(pick.asMapOrThrow()))
        .lock,
    chapter: StudyChapter.fromJson(study('chapter').asMapOrThrow()),
    members: study('members')
        .asMapOrThrow<String, Map<String, Object?>>()
        .map((key, value) => MapEntry(UserId(key), StudyMember.fromJson(value)))
        .toIMap(),
  );
}

typedef StudyFeatures = ({bool cloneable, bool chat, bool sticky});

@Freezed(fromJson: true)
sealed class const StudyChapter._() with _$StudyChapter {
  const factory({
    required StudyChapterId id,
    required StudyChapterSetup setup,
    @JsonKey(name: 'practice', defaultValue: false) required bool practise,
    required int? conceal,
    @JsonKey(defaultValue: false) required bool gamebook,
    @JsonKey(fromJson: studyChapterFeaturesFromJson) required StudyChapterFeatures features,

    /// What is known of the game: the players, the event...
    @JsonKey(fromJson: _tagsFromJson) @Default(IMapConst({})) IMap<String, String> tags,
  }) = _StudyChapter;

  factory fromJson(Map<String, Object?> json) => _$StudyChapterFromJson(json);
}

typedef StudyChapterFeatures = ({bool computer});

StudyChapterFeatures studyChapterFeaturesFromJson(Map<String, Object?> json) {
  return (computer: json['computer'] as bool? ?? false);
}

@Freezed(fromJson: true)
sealed class const StudyChapterSetup._() with _$StudyChapterSetup {
  const factory({
    required GameId? gameId,
    required Side orientation,
    @JsonKey(fromJson: _variantFromJson) required Variant variant,
  }) = _StudyChapterSetup;

  factory fromJson(Map<String, Object?> json) => _$StudyChapterSetupFromJson(json);
}

Variant _variantFromJson(Object? json) => pick(json).asVariantOrThrow();

Variant? _variantOrNullFromJson(Object? json) => pick(json).asVariantOrNull();

IMap<String, String> _tagsFromJson(List<Object?>? json) => IMap({
  for (final tag in json ?? const <Object?>[])
    if (tag case [final String name, final String value]) name: value,
});

@Freezed(fromJson: true)
sealed class const StudyChapterMeta._() with _$StudyChapterMeta {
  const factory({
    required StudyChapterId id,
    required String name,

    /// Null if the app does not know the variant.
    @JsonKey(fromJson: _variantOrNullFromJson) Variant? variant,
  }) = _StudyChapterMeta;

  factory fromJson(Map<String, Object?> json) => _$StudyChapterMetaFromJson(json);
}

@Freezed(fromJson: true)
sealed class const StudyPageItem._() with _$StudyPageItem {
  const factory({
    required StudyId id,
    required String name,
    required bool liked,
    required int likes,
    @JsonKey(fromJson: DateTime.fromMillisecondsSinceEpoch) required DateTime updatedAt,
    required LightUser? owner,
    required IList<StudyMember> members,
    required IList<String> chapters,
  }) = _StudyPageItem;

  factory fromJson(Map<String, Object?> json) => _$StudyPageItemFromJson(json);
}

@Freezed(fromJson: true)
sealed class const StudyMember._() with _$StudyMember {
  const factory({required LightUser user, required String role}) = _StudyMember;

  factory fromJson(Map<String, Object?> json) => _$StudyMemberFromJson(json);
}

@freezed
sealed class CreateStudyChapterPayload with _$CreateStudyChapterPayload {
  const factory({
    /// The position and the moves of the chapter, as `UsiLine` writes them.
    required String usiLine,
    required String name,
    required Side orientation,
    @Default(null) Variant? variant,
  }) = _CreateStudyChapterPayload;
}

@Freezed(toJson: true)
sealed class CreateStudyPayload with _$CreateStudyPayload {
  const factory({
    required String name,
    required StudyFeatureAccess chat,
    required StudyFeatureAccess cloneable,
    required StudyFeatureAccess computer,
    required StudyVisibility visibility,
    required bool sticky,
  }) = _CreateStudyPayload;
}

enum StudyVisibility() {
  public,
  unlisted,
  private;

  String l10(BuildContext context) => switch (this) {
    StudyVisibility.public => context.l10n.studyPublic,
    StudyVisibility.unlisted => context.l10n.studyUnlisted,
    StudyVisibility.private => context.l10n.studyInviteOnly,
  };
}

enum StudyFeatureAccess() {
  nobody,
  owner,
  contributor,
  member,
  everyone;

  String l10(BuildContext context) => switch (this) {
    StudyFeatureAccess.nobody => context.l10n.studyNobody,
    StudyFeatureAccess.owner => context.l10n.studyOnlyMe,
    StudyFeatureAccess.contributor => context.l10n.studyContributors,
    StudyFeatureAccess.member => context.l10n.studyMembers,
    StudyFeatureAccess.everyone => context.l10n.studyEveryone,
  };
}
