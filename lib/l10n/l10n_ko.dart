// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get mobileAbortTraining => 'Abort training';

  @override
  String get mobileAbout => 'Lishogi 개요';

  @override
  String get mobileAcceptRematch => 'Accept rematch';

  @override
  String get mobileAccount => '계정';

  @override
  String get mobileAccountPreferences => '계정 환경 설정';

  @override
  String get mobileAccountPreferencesHelp => '이 환경설정은 Lishogi 계정에 저장되며, 모든 기기에서 공유됩니다.';

  @override
  String get mobileAddAccount => 'Add account';

  @override
  String get mobileAddToStudy => '연구에 추가하기';

  @override
  String get mobileAllGames => '모든 대국';

  @override
  String get mobileAllowTakebacksAndHints => '수 무르기와 힌트 허용';

  @override
  String get mobileAmoledBlack => 'AMOLED 블랙';

  @override
  String get mobileAnalyseImport => 'Open on the analysis board';

  @override
  String get mobileAppLogs => '앱 로그';

  @override
  String get mobileAreYouSure => '확실하십니까?';

  @override
  String get mobileBackgroundImage => '배경 이미지';

  @override
  String get mobileBlindfold => '기물 숨기기';

  @override
  String get mobileBoardHighlights => '보드 하이라이트 (마지막 수 및 체크)';

  @override
  String get mobileBoardPositionLandscape => '가로 화면에서의 보드 위치';

  @override
  String get mobileBoardReset => '기본 색상으로 되돌리기';

  @override
  String get mobileBoardSettings => 'Board settings';

  @override
  String get mobileBotCannotChat => 'Bot accounts cannot send nor receive messages.';

  @override
  String get mobileCalculatingMoves => '수 계산 중...';

  @override
  String get mobileCanBeDisabledDuringGame => '경기 도중 보드 메뉴에서 비활성화할 수 있습니다.';

  @override
  String get mobileCancelRematchOffer => '재대결 요청 취소';

  @override
  String get mobileCancelTakebackOffer => '무르기 요청 취소';

  @override
  String get mobileCannotFilterByUnstableRating => '귀하의 레이팅이 안정적이지 않기 때문에 레이팅으로 필터링할 수 없습니다. \n레이팅 반영 게임을 플레이하면 안정성이 향상됩니다.';

  @override
  String get mobileChallengeCreated => '도전이 생성되었습니다. 게임이 시작하면 알림을 받습니다.\n홈 탭에서 들어갈 수 있습니다.';

  @override
  String get mobileChallengeDeclineCasual => '대신 캐주얼 대전을 신청해주세요.';

  @override
  String get mobileChallengeDeclineGeneric => '지금 도전을 받지 않습니다.';

  @override
  String get mobileChallengeDeclineLater => '지금은 곤란합니다. 나중에 다시 요청해주세요.';

  @override
  String get mobileChallengeDeclineNoBot => '봇의 도전은 받지 않습니다.';

  @override
  String get mobileChallengeDeclineOnlyBot => '봇의 도전만 받고 있습니다.';

  @override
  String get mobileChallengeDeclineRated => '대신 레이팅 대전을 신청해주세요.';

  @override
  String get mobileChallengeDeclineStandard => 'I\'m not accepting variant challenges right now.';

  @override
  String get mobileChallengeDeclineTimeControl => '이 시간 제한으로는 도전을 받지 않겠습니다.';

  @override
  String get mobileChallengeDeclineTooFast => '시간 제한이 너무 짧습니다. 더 느린 게임으로 신청해주세요.';

  @override
  String get mobileChallengeDeclineTooSlow => '시간 제한이 너무 깁니다. 더 빠른 게임으로 다시 신청해주세요.';

  @override
  String get mobileChallengeDeclineVariant => 'I\'m not willing to play this variant right now.';

  @override
  String get mobileChallengeFromPosition => '사용자 지정 포지션에서 도전';

  @override
  String mobileChallengeX(String param) {
    return '$param에게 도전하기';
  }

  @override
  String get mobileChapterMoves => 'Chapter moves (USI)';

  @override
  String get mobileChapterName => '챕터 이름';

  @override
  String get mobileChooseCustomBackground => '사용자 지정 배경 고르기';

  @override
  String get mobileClearButton => '지우기';

  @override
  String get mobileClearMoves => '수 지우기';

  @override
  String get mobileCloseAccountForeverLabel => '영구 폐쇄: 재활성화 금지하기';

  @override
  String get mobileCloseAccountForeverWarning => '계정을 나중에 재활성화하는 것을 방지합니다. 만약 이 박스에 체크한다면, 관리자도 당신의 요청에 따라 계정을 재활성화할 수 없습니다.';

  @override
  String get mobileCloseYourAccount => '계정을 폐쇄';

  @override
  String get mobileCollapseVariations => '라인 접기';

  @override
  String get mobileColorBlue => 'Blue';

  @override
  String get mobileColorGreen => 'Green';

  @override
  String get mobileColorRed => 'Red';

  @override
  String get mobileColorYellow => 'Yellow';

  @override
  String get mobileComputerAnalysisDisabled => '컴퓨터 분석 비활성화됨';

  @override
  String get mobileConversationBlocked => 'This conversation is blocked.';

  @override
  String get mobileCoordinatesFindSquare => '칸 찾기';

  @override
  String get mobileCoordinatesNameSquare => '칸 이름 맞추기';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => '30초 동안 가능한 많은 칸을 매칭하세요!';

  @override
  String get mobileCopied => '복사 완료.';

  @override
  String get mobileCopyMainLine => 'Copy main line (USI)';

  @override
  String get mobileCopyToClipboard => '클립보드에 복사';

  @override
  String get mobileCopyVariation => 'Copy variation (USI)';

  @override
  String get mobileCorrespondenceClearSavedMove => '저장된 수 삭제';

  @override
  String get mobileCorrespondenceGameUpdates => '통신 대국 업데이트';

  @override
  String get mobileCustomizeButton => '맞춤설정';

  @override
  String get mobileCustomizeHomeTip => '팁: 홈 스크린에 위젯을 추가하거나 필요없는 위젯을 삭제할 수 있습니다!';

  @override
  String get mobileCustomizeHomeTipDismiss => '무시';

  @override
  String get mobileDangerZone => '위험 구역';

  @override
  String get mobileDeclineRematch => 'Decline rematch';

  @override
  String get mobileDeleteAccountConfirmText => '계정 삭제는 복구가 불가능함을 이해하였습니다';

  @override
  String get mobileDeleteAccountWarning => '계정을 삭제하는 즉시, 해당 계정은 Lishogi에서 제거되며 관리자 역시 계정을 복구해드릴 수 없습니다.';

  @override
  String get mobileDeleteAllLogsConfirmation => '모든 로그를 지우시겠습니까?';

  @override
  String get mobileDeleteConversation => 'Delete conversation';

  @override
  String get mobileDeleteConversationConfirm => 'Are you sure you want to delete this conversation?';

  @override
  String get mobileDeleteYourAccount => '계정 삭제';

  @override
  String get mobileDimBoard => 'Dim board in dark mode';

  @override
  String mobileDimBoardHint(String param) {
    return 'Not available while “$param” is on';
  }

  @override
  String get mobileDisplayModeCompact => '간단';

  @override
  String get mobileDisplayModeDetailed => '상세';

  @override
  String get mobileDownloadAnnotated => '주석이 달린 기보 다운로드';

  @override
  String get mobileDownloadMyGames => '나의 대국 다운로드';

  @override
  String get mobileDownloadRaw => '기보 다운로드';

  @override
  String get mobileDoYouAcceptChallenge => '도전을 수락하시겠습니까?';

  @override
  String get mobileDrawRate => '무승부 비율';

  @override
  String get mobileEnable => '활성화';

  @override
  String get mobileEngineDescription => 'Free and open source engine for shogi and many other board games.';

  @override
  String get mobileEngineSettings => '엔진 설정';

  @override
  String get mobileEvenGame => 'Even game';

  @override
  String get mobileFeedbackButton => '피드백';

  @override
  String get mobileFetchPuzzles => 'Tap to fetch new puzzles.';

  @override
  String get mobileFilters => '필터';

  @override
  String get mobileFlipClock => '시계 뒤집기';

  @override
  String get mobileFlipPiecesAfterMove => '수를 둔 뒤 기물과 상대 정보 뒤집기';

  @override
  String get mobileFollowUs => 'To get updates, follow us on social media.';

  @override
  String get mobileGameAsGIF => 'GIF로 저장하기';

  @override
  String get mobileGameInformation => 'Game information';

  @override
  String get mobileGetFeedbackOnMoves => '수에 피드백 받기';

  @override
  String mobileGoodDay(String param) {
    return '좋은 날이에요, $param님';
  }

  @override
  String get mobileGoodDayWithoutName => '좋은 날이에요';

  @override
  String mobileGoodEvening(String param) {
    return '좋은 밤이에요, $param님';
  }

  @override
  String get mobileGoodEveningWithoutName => '좋은 밤이에요';

  @override
  String get mobileGoodMoveButThereIsBetter => '좋은 수지만, 더 좋은 수가 있습니다';

  @override
  String get mobileGoOnlineForPuzzles => 'No more puzzles. Go online to get more.';

  @override
  String get mobileHello => '안녕하세요';

  @override
  String get mobileHideEvaluation => 'Hide evaluation';

  @override
  String get mobileHomeTab => '홈';

  @override
  String get mobileHttpLogs => '네트워크 로그';

  @override
  String get mobileInlineNotation => '기보법 가로쓰기';

  @override
  String get mobileInvalidGame => 'This is not a valid position or game.';

  @override
  String get mobileKidModeIsEnabled => '어린이 모드가 활성화되었습니다.';

  @override
  String get mobileLess => '간단히';

  @override
  String get mobileLoadPosition => '포지션 불러오기';

  @override
  String get mobileLocalDatabaseSize => '로컬 데이터베이스 크기';

  @override
  String get mobileManagedAccountCannotBeClosed => '당신의 계정은 관리되고 있으며, 폐쇄될 수 없습니다.';

  @override
  String get mobileMoveOnRelease => '손가락을 뗄 때 수 두기';

  @override
  String get mobileMoveOnReleaseSubtitle => '수를 탭해서 둘 때, 손가락을 움직여서 도착 지점을 바꿀 수 있도록 손가락을 뗄 때 수를 둡니다.';

  @override
  String get mobileMovesCopied => 'Moves copied.';

  @override
  String get mobileMustBeLoggedIn => '이 페이지를 보려면 로그인해야 합니다.';

  @override
  String get mobileNbOfflinePuzzles => '오프라인 퍼즐';

  @override
  String get mobileNewDirectMessage => '새 다이렉트 메시지';

  @override
  String get mobileNewGame => '새 게임';

  @override
  String get mobileNextChapter => '다음 챕터';

  @override
  String get mobileNextGame => 'Go to the next game';

  @override
  String get mobileNextMistake => '다음 실수';

  @override
  String get mobileNoInternet => 'No internet connection.';

  @override
  String mobileNoMessagesFromX(String param) {
    return '$param doesn’t accept new messages.';
  }

  @override
  String get mobileNoPracticeClock => 'Practice mode is played without a clock.';

  @override
  String get mobileNoPuzzlesToReplay => 'No more puzzles to replay.';

  @override
  String get mobileNoSearchResults => '결과 없음';

  @override
  String get mobileNotFollowingAnyUser => '팔로우한 사용자가 없습니다.';

  @override
  String get mobileNothingToSeeHere => '지금은 여기에 볼 것이 없습니다.';

  @override
  String get mobileOkButton => '확인';

  @override
  String get mobileOngoing => '진행중';

  @override
  String get mobileOnlyExistingConversations => '기존에 대화한 경우만';

  @override
  String get mobileOrLetYourOpponentScanQrCode => '상대방에게 이 QR 코드를 스캔하라고 하셔도 됩니다.';

  @override
  String get mobileOverTheBoard => '로컬 게임';

  @override
  String get mobilePasteFromClipboard => '클립보드에서 붙여넣기';

  @override
  String get mobilePasteGameHere => 'Paste a position (SFEN) or moves (USI), for example:';

  @override
  String get mobilePasteSfenHere => 'Paste the SFEN text here';

  @override
  String get mobilePerfShortCorrespondence => '통신';

  @override
  String get mobilePerfShortPuzzle => '퍼즐';

  @override
  String get mobilePlayerJoined => 'Joined the game';

  @override
  String get mobilePlayerLeft => 'Left the game';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '닉네임에 \"$param\"가 포함된 플레이어';
  }

  @override
  String get mobilePositionLeft => '왼쪽';

  @override
  String get mobilePositionRight => '오른쪽';

  @override
  String get mobilePracticeMode => '연습 모드';

  @override
  String get mobilePracticeSettings => 'Practice settings';

  @override
  String get mobilePrefMagnifyDraggedPiece => '드래그 중 기물 확대';

  @override
  String get mobilePreviousPage => '이전';

  @override
  String get mobilePuzzleDownVote => '퍼즐 비추천';

  @override
  String get mobilePuzzleHistoryDescription => '이전 퍼즐 시도를 리뷰하세요.';

  @override
  String get mobilePuzzleNoPuzzlesToShow => '표시할 것이 없습니다. 먼저 퍼즐을 플레이하세요!';

  @override
  String get mobilePuzzlesTab => '퍼즐';

  @override
  String get mobilePuzzleStormConfirmEndRun => '이 도전을 종료하시겠습니까?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '표시할 것이 없습니다. 필터를 변경해 주세요';

  @override
  String get mobilePuzzleStormNothingToShow => '표시할 것이 없습니다. 먼저 퍼즐 스톰을 플레이하세요.';

  @override
  String get mobilePuzzleStormSubtitle => '3분 이내에 최대한 많은 퍼즐을 해결하세요.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Choose the theme of your puzzles.';

  @override
  String get mobilePuzzleUpVote => '퍼즐 추천';

  @override
  String get mobileQuickPairing => '빠른 상대 찾기';

  @override
  String get mobileRecentGames => '최근 대국';

  @override
  String get mobileRecentSearches => '최근 검색어';

  @override
  String get mobileRemoveBookmark => '북마크 제거';

  @override
  String get mobileReport => 'Report';

  @override
  String mobileResignAsX(String param) {
    return 'Are you sure you want to resign as $param?';
  }

  @override
  String get mobileResignTheGame => '대국 기권';

  @override
  String get mobileResult => 'Result';

  @override
  String get mobileResume => '재개';

  @override
  String get mobileSearchTime => '검색 시간';

  @override
  String get mobileSearchTimeDescription => '새로운 포지션을 평가할 시간 설정';

  @override
  String get mobileSelectAStudy => '연구 선택';

  @override
  String get mobileServerAnalysis => '서버 분석';

  @override
  String get mobileServerDown => 'Lishogi is down. We expect to be back very soon. Thanks for your patience.';

  @override
  String get mobileServerMaintenance => 'Lishogi is undergoing scheduled maintenance. We expect to be back very soon.';

  @override
  String get mobileSessionExpired => 'Your session has expired, please sign in again.';

  @override
  String get mobileSettingsClockPosition => '시계 위치';

  @override
  String get mobileSettingsCustomBackgroundPresets => '프리셋';

  @override
  String get mobileSettingsDraggedPieceTarget => '드래그 중 착지점 강조';

  @override
  String get mobileSettingsDraggedTargetCircle => '원';

  @override
  String get mobileSettingsDraggedTargetSquare => '칸';

  @override
  String get mobileSettingsDrawnShapeColor => '그려진 도형의 색상';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '해당 색상은 두 손가락을 사용하여 그리는 도형들에 적용됩니다.';

  @override
  String get mobileSettingsHomeWidgets => '홈 위젯';

  @override
  String get mobileSettingsImmersiveMode => '전체 화면 모드';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '플레이 중 시스템 UI를 숨깁니다. 화면 모서리의 네비게이션 제스쳐가 방해되는 경우 사용하세요. 게임과 퍼즐 플레이에 모두 적용됩니다.';

  @override
  String get mobileSettingsPickAnImage => '사진 선택';

  @override
  String get mobileSettingsPickAnImageBlur => '사진을 흐리게';

  @override
  String get mobileSettingsPickAnImageHelp => '사용자 지정 배경은 다크 모드 사용 시에만 적용되므로 어두운 사진을 사용하는 것을 추천합니다.';

  @override
  String get mobileSettingsPickAnImageHideBoard => '보드 숨기기';

  @override
  String get mobileSettingsPickAnImageShowBoard => '보드 보이기';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '스와이프로 배경 바꾸기';

  @override
  String get mobileSettingsPieceShiftMethodEither => '탭 또는 드래그';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '현재 위치와 원하는 위치에 탭하기';

  @override
  String get mobileSettingsPreferencesSaved => '설정이 귀하의 Lishogi 계정에 저장되었습니다. 설정은 귀하의 모든 디바이스에서 동기화됩니다.';

  @override
  String get mobileSettingsShapeDrawing => '모양 그리기';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '두 손가락을 사용해 모양을 그릴 수 있습니다. 한 손가락을 빈 칸에 누른채로, 다른 손가락으로 원하는 칸을 탭하거나 드래그해서 모양을 그리세요.';

  @override
  String get mobileSettingsShowBorder => '보드 테두리 보이기';

  @override
  String get mobileSettingsTouchFeedback => '터치 피드백';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '기물을 움직이거나 잡았을 때 기기가 짧게 진동합니다.';

  @override
  String get mobileShare => '공유';

  @override
  String get mobileShareChallengeUrl => '도전 URL 공유';

  @override
  String get mobileShareGameURL => '게임 URL 공유';

  @override
  String get mobileShareMoves => 'Share moves (USI)';

  @override
  String get mobileSharePositionAsSfen => 'Share position as SFEN';

  @override
  String get mobileSharePuzzle => '이 퍼즐을 공유하기';

  @override
  String get mobileShogiEngine => 'Shogi engine';

  @override
  String get mobileShowComments => '댓글 보기';

  @override
  String get mobileShowEngineLines => '엔진 라인 보이기';

  @override
  String get mobileShowEvaluationGauge => '엔진 평가치 표시';

  @override
  String get mobileShowPassword => '비밀번호 표시';

  @override
  String get mobileShowPieces => 'Show pieces';

  @override
  String get mobileShowResult => '결과 표시';

  @override
  String get mobileShowVariationArrows => '라인을 화살표로 표시하기';

  @override
  String get mobileSmallBoard => '작은 보드';

  @override
  String get mobileSomethingWentWrong => '문제가 발생했습니다.';

  @override
  String get mobileSortFriends => '친구 정렬';

  @override
  String mobileSpectatorsX(String param) {
    return 'Spectators ($param)';
  }

  @override
  String get mobileStartingIn => '대회 시작까지';

  @override
  String get mobileStopShowingThreat => '위험요소 표시하지 않기';

  @override
  String get mobileStormBonusAfter => 'Then +10s every 10 other moves.';

  @override
  String mobileStormBonusItem(String param1, String param2) {
    return '$param1 moves: +${param2}s';
  }

  @override
  String get mobileStormBonusTitle => 'Bonus values:';

  @override
  String get mobileStormComboBar => 'Combo bar';

  @override
  String get mobileStormComboRule => 'Each correct move fills the combo bar. When the bar is full, you get a time bonus, and you increase the value of the next bonus.';

  @override
  String get mobileStormGoal => 'Each puzzle grants one point. The goal is to get as many points as you can before the time runs out.';

  @override
  String get mobileStormThisMonth => '이번 달';

  @override
  String get mobileStormThisWeek => '이번 주';

  @override
  String get mobileStormWrongMove => 'When you play a wrong move, the combo bar is depleted, and you lose 10 seconds.';

  @override
  String get mobileStudiesOffline => 'Studies are not available offline.';

  @override
  String get mobileStudyYouCompletedThisLesson => '축하합니다! 이 레슨을 완료했습니다.';

  @override
  String get mobileSwitchAccount => 'Switch account';

  @override
  String get mobileSystemColors => '시스템 색상';

  @override
  String get mobileTakeback => '무르기';

  @override
  String get mobileTeamStandings => 'Team standings';

  @override
  String get mobileTheme => '테마';

  @override
  String get mobileThreads => '스레드';

  @override
  String get mobileThreadsDescription => '스레드가 많을수록 더 나은 분석을 위해 배터리를 많이 소모합니다';

  @override
  String get mobileTimeagoRightNow => '지금';

  @override
  String get mobileToggleGlyphAnnotations => '수 주석 켜기/끄기';

  @override
  String get mobileTooManyLoginAttempts => '시도 횟수가 너무 많습니다. 나중에 다시 시도해 주세요.';

  @override
  String get mobileTournamentCompleted => '종료됨';

  @override
  String get mobileTournamentFAQ => '아레나 토너먼트 FAQ';

  @override
  String get mobileTournamentJumpToMyPage => '내 페이지로 이동';

  @override
  String get mobileUnlike => 'Stop liking';

  @override
  String get mobileUnsavedChanges => 'Your changes will be lost.';

  @override
  String mobileUnsupportedVariant(String param) {
    return '$param 변형 게임은 이 버전에서 지원되지 않습니다.';
  }

  @override
  String get mobileVariantNotSupported => 'This variant is not supported yet.';

  @override
  String get mobileViewGame => '경기 보기';

  @override
  String get mobileViewLicenses => '라이선스 보기';

  @override
  String get mobileWaitingForOpponentToJoin => '상대 참가를 기다리는 중...';

  @override
  String get mobileWatchTab => '중계';

  @override
  String get mobileWereSorryToSeeYouGo => '떠나신다니 아쉽습니다.';

  @override
  String mobileWouldYouLikeToXInstead(String param) {
    return '대신 $param하는 건 어떠신가요?';
  }

  @override
  String get mobileYouCannotChallengeYourself => '본인에게는 도전할 수 없습니다';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명의 친구들이 접속중',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 플레이함',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 다시 풀기',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 후',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 남음',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 전',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 전',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => '활동';

  @override
  String get activityHostedALiveStream => '라이브 스트리밍을 시작했습니다';

  @override
  String get activitySignedUp => 'lishogi.org에 가입했습니다.';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 동안 $param2으로서 lishogi.org를 후원해 오고 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '전술문제 $count 개를 풀었습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 게임을 총 $count회 플레이했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 에 총 $count 개의 글을 게시했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 수를 두었습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count correspondence games',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '통신대국을 $count회 완료했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명의 사용자들을 팔로우했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명의 신규 팔로워를 얻었습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '동시대국을 $count회 주최했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '동시대국에 $count번 참가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 연구를 $count개 작성했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '토너먼트에 $count번 참가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param4에서 플레이한 게임 수 $count, 순위 #$param1위 (상위 $param2%)',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 팀에 참가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaIsItRated => '레이팅이 적용되나요?';

  @override
  String get arenaIsRated => '이 토너먼트는 레이팅이 적용되며 당신의 레이팅에 영향을 끼칠 것입니다.';

  @override
  String get arenaIsNotRated => '이 토너먼트는 레이팅이 적용되지 않으며 당신의 레이팅에 영향을 끼치지 않을 것입니다.';

  @override
  String get arenaSomeRated => '몇몇 토너먼트는 레이팅이 적용되며 당신의 레이팅에 영향을 끼칠 것입니다.';

  @override
  String get arenaHowAreScoresCalculated => '점수는 어떻게 계산되나요?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '승리하면 기본 점수 2점, 비기면 1점, 지는 경우엔 점수가 없습니다.\n두 게임을 연속적으로 이기면 불꽃 모양의 아이콘을 얻으며 이후의 점수는 두 배가 됩니다.\n지기 전까지의 모든 게임에서 두 배의 점수를 얻을 수 있습니다.\n그러므로, 이 경우 이기면 4점, 비기면 2점, 지는 경우는 전과 같이 0점으로 취급됩니다.\n\n예를 들면, 한 번 비긴 후 두 번 이길 경우에는 6점을 얻습니다: 2 + 2 (2 x 1)';

  @override
  String get arenaBerserk => '버서크（Berserk）';

  @override
  String get arenaBerserkAnswer => '게임을 시작할 때, 옆의 \"버서크 (berserk)\" 버튼을 클릭하면, 가진 시간이 절반으로 깎이는 대신에 이길경우 1점의 보너스 점수를 얻을 수 있습니다.\n\n추가 초가 있는 시간 제한에서는 추가 초도 사라집니다. (단, 1+2 는 예외로, 1+0이 됩니다.)\n\n시간 제한이 \"0분 플러스 추가 초\" 일 경우 (0+1,0+2), 버서크에 돌입할 수 없습니다.\n\n버서크로 인한 보너스 점수를 얻기 위해서는 적어도 일곱 수를 둘 필요가 있습니다.';

  @override
  String get arenaHowIsTheWinnerDecided => '승자는 어떻게 결정합니까?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => '토너먼트의 예정된 종료시각에 가장 많은 점수를 가지고 있는 플레이어가 승자로 결정됩니다.\n\n두 플레이어가 같은 점수일 경우에는, 토너먼트 내에서의 퍼포먼스 레이팅으로 승자를 가릅니다.';

  @override
  String get arenaHowDoesPairingWork => '대전 매칭은 어떻게 이루어 집니까?';

  @override
  String get arenaHowDoesPairingWorkAnswer => '토너먼트가 시작할 때에는, 레이팅을 기준으로 플레이어들이 매칭됩니다.\n게임을 끝내면 바로 토너먼토 로비에 돌아오십시오. 그러면 자신의 토너먼트 순위와 제일 가까운 플레이어와 매칭될 것입니다. 이 방법에 따르면 기다리는 시간이 최소화되지만, 토너먼트 내의 모든 플레이어와 만날 수 없을 수도 있습니다.\n빠르게 두고 로비에 나와 많은 게임을 플레이하여 더 많은 점수를 얻으십시오.';

  @override
  String get arenaHowDoesItEnd => '토너먼트는 어떻게 종료됩니까?';

  @override
  String get arenaHowDoesItEndAnswer => '토너먼트에는 시간제약이 있습니다. 남은 시간이 0이 되었을 때, 토너먼트 순위가 결정되고, 승자가 발표됩니다. 이 경우에, 진행중인 게임은 끝까지 두실 수 있지만, 토너먼트의 결과에는 영향을 주지 않습니다.';

  @override
  String get arenaOtherRules => '그 외의 룰';

  @override
  String get arenaThereIsACountdown => '당신의 첫 수에 카운트다운이 있습니다. 첫 수를 이 시간 내에 두지 않으면 게임에서 지게 됩니다.';

  @override
  String get arenaThisIsPrivate => '이 토너먼트는 사설 토너먼트 입니다.';

  @override
  String arenaShareUrl(String param) {
    return '모두가 참여할 수 있게 이 URL을 공유해 주세요: $param';
  }

  @override
  String arenaDrawStreak(String param) {
    return 'Draw streaks: When a player has consecutive draws in an arena, only the first draw will result in a point, or draws lasting more than $param moves. The draw streak can only be broken by a win, not a loss or a draw.';
  }

  @override
  String get arenaNoBerserkAllowed => 'No Berserk allowed';

  @override
  String get arenaNoArenaStreaks => 'No Arena streaks';

  @override
  String get arenaAveragePerformance => 'Average performance';

  @override
  String get arenaAverageScore => 'Average score';

  @override
  String get arenaHowManyPlayersCanJoin => 'How many players can join?';

  @override
  String arenaHowManyPlayersCanJoinAnswerDefault(String param) {
    return 'By default, a tournament of this format can be joined by $param players.';
  }

  @override
  String arenaHowManyPlayersCanJoinAnswer(String param) {
    return 'This tournament can be joined by $param players.';
  }

  @override
  String get arenaHowManyPlayersCanJoinDenied => 'After the tournament starts, players who are kicked out still count toward the total player limit.';

  @override
  String get arenaDefender => 'Defender';

  @override
  String get arenaBerserkHelp => 'Let players halve their clock time to gain an extra point';

  @override
  String get arenaStreaks => 'Streaks';

  @override
  String get arenaStreaksHelp => 'After 2 wins, consecutive wins grant 4 points instead of 2.';

  @override
  String get arenaBerserked => 'Berserk';

  @override
  String get arenaGoBerserk => 'GO BERSERK!';

  @override
  String get arenaHalfTheTime => 'Half the time';

  @override
  String get arenaFullMainTime => 'Full main time';

  @override
  String get arenaNoIncrement => 'no increment';

  @override
  String get arenaNoByoyomi => 'no byoyomi';

  @override
  String get arenaBonusPoint => 'bonus point';

  @override
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 수 내에 무승부로 게임이 끝나면 어떤 플레이어도 점수를 얻지 못합니다.',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View all $count teams',
    );
    return '$_temp0';
  }

  @override
  String get coachAlphabetical => 'Alphabetical';

  @override
  String get contactContact => '연락처';

  @override
  String get contactContactLishogi => 'Contact Lishogi';

  @override
  String get coordinatesCoordinates => '좌표';

  @override
  String get coordinatesCoordinateTraining => '좌표 훈련';

  @override
  String coordinatesAverageScoreAsXY(String param1, String param2) {
    return 'Average score as $param1: $param2';
  }

  @override
  String get coordinatesKnowingTheShogiBoard => 'Knowing the shogiboard coordinates is a very important shogi skill:';

  @override
  String get coordinatesMostShogiCourses => 'All shogi courses and exercises use some kind of a shogi notation. You can pick between the Japanese one and the western one.';

  @override
  String get coordinatesTalkToYourShogiFriends => 'It makes it easier to talk to your shogi friends, since you both understand the \'language of shogi\'.';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '당신이 좌표만 보고도 체스 상황을 상상할 수 있다면 더 효과적으로 게임을 분석하는데 도움이 됩니다.';

  @override
  String get coordinatesASquareNameAppears => '보드 위에 좌표의 이름이 나타납니다. 30초 내에 최대한 많은 좌표에 맞는 사각형을 클릭하십시오!';

  @override
  String get coordinatesStartTraining => '훈련 시작';

  @override
  String get learnLearnShogi => '쇼기 튜토리얼';

  @override
  String get learnByPlaying => '쇼기를 배워보세요!';

  @override
  String learnProgressX(String param) {
    return '진행도: $param';
  }

  @override
  String get learnResetMyProgress => '진행상황 초기화';

  @override
  String get learnYouWillLoseAllYourProgress => '진행사항은 저장되지 않습니다. 괜찮으시겠습니까?';

  @override
  String get learnPlay => '시작!';

  @override
  String get learnShogiPieces => '쇼기 말의 종류';

  @override
  String get learnTheIntroduction => '입문하기';

  @override
  String get learnIntroBasics => '쇼기의 기초를 배워봅시다';

  @override
  String get learnIntroIntro => '당신의 여정은 지금부터 시작입니다';

  @override
  String get learnClickHereAfterYouveChosen => 'Click here or make a move after you\'ve chosen the piece design you like.';

  @override
  String get learnChoosePieceDesign => '자신의 기물을 구분할 수 있는 것이 중요하므로 반드시 자신에게 맞는 기물을 골라보세요.\n톱니바퀴 또는 사용자 이름(오른쪽 상단 모서리)을 클릭한 다음 \'기물 세트\'를 클릭합니다.';

  @override
  String get learnPromotionZone => '당신의 말중 몇 종류는 상대편 진영의 3줄 안에 들어갔을때, 말을 승급시켜서 더 강하게 만들 수 있습니다.';

  @override
  String get learnSenteGoesFirst => '쇼기에서는 처음에 두는 사람을 \'선수[先手]\'라고 부르고, 다음에 두는 사람을 \'후수[後手]\'라고 합니다. \'선수\'는 흑, \'후수\'는 백이라고 할 수 있습니다. 계속하시려면 \'선수\'로 원하는 수를 둬주세요.';

  @override
  String get learnIntroCompleteTwo => 'You now know some basics! Now learn how individual pieces move.';

  @override
  String get learnTheRook => '\'비차[飛車]\'';

  @override
  String get learnItMovesInStraightLines => '이 말은 직선으로 움직입니다';

  @override
  String get learnRookIntro => '\'비차[飛車]\'는 강력한 말입니다. 사용할 준비가 되셨나요?';

  @override
  String get learnRookGoal => '\'비차[飛車]\'를 클릭해서 별표지점까지 이동시켜보세요.';

  @override
  String get learnGrabAllTheStarsRemember => 'Grab all the stars! Remember, look outside of the board.';

  @override
  String get learnRookPromotion => '\'비차[飛車]\'는 강력한 \'용[竜]\'이 될 수 있습니다. 말이 승급된 채로 상대방의 진지에서 나왔을때도 승급된 상태를 유지할 수 있음을 잊지 마세요.';

  @override
  String get learnRookSummary => '\'비차[飛車]\'는 상하좌우를 자유자재로 움직일 수 있는 말입니다.';

  @override
  String get learnDragonSummaryTwo => 'The dragon can move just like the unpromoted rook, but also one square in any diagonal direction, making it much stronger.';

  @override
  String get learnGrabAllTheStars => '모든 별을 잡아봅시다!';

  @override
  String get learnTheFewerMoves => '움직임이 적을수록 더 많은 점수를 획득합니다!';

  @override
  String get learnRookComplete => '축하드립니다! \'비차[飛車]\'의 사용법을 성공적으로 마스터하셨습니다.';

  @override
  String get learnTheBishop => '\'각행[角行]\'';

  @override
  String get learnItMovesDiagonally => '이 말은 대각선으로 움직입니다.';

  @override
  String get learnBishopIntro => '다음은 \'각행[角行]\'의 이동법을 배워볼까요?';

  @override
  String get learnEhThereIsNoPiece => 'Eh? There is no piece on the board. But look outside the board, a bishop! This area is where the pieces you captured go. You can place the piece back on the board. As usual, grab all the stars.';

  @override
  String get learnBishopPromotion => '각행[角行]이 승급하면 \'용마[竜馬]\'라는 더 강한 말로 변합니다.';

  @override
  String get learnBishopSummary => '\'각행[角行]\'은 대각선 방향으로 얼마든지 움직일 수 있습니다.';

  @override
  String get learnHorseSummary => '\'용마[竜馬]\'는 대각선으로 움직이지만 상하좌우로도 한 칸씩 움직일 수 있습니다';

  @override
  String get learnBishopComplete => '축하합니다! \'각행[角行]\'을 다루실 수 있으실 겁니다.';

  @override
  String get learnTheKing => '\'왕장/옥장[王将/玉将]\'';

  @override
  String get learnTheMostImportantPiece => '가장 중요한 말입니다';

  @override
  String get learnKingIntro => '당신은 \'왕장/옥장[王将/玉将]\'입니다. \'왕장/옥장[王将/玉将]\'을 잃으면 게임에서 지게 됩니다.';

  @override
  String get learnTheKingIsSlow => '왕의 움직임은 조금 느립니다';

  @override
  String get learnKingSummary => '왕은 어느방향으로든 움직일 수 있지만, 한 칸밖에 움직일 수 없습니다';

  @override
  String get learnKingComplete => '\'왕장/옥장[王将/玉将]\'을 다루실 수 있을겁니다!';

  @override
  String get learnTheKnight => '\'계마[桂馬]\'';

  @override
  String get learnItMovesInAnLShape => '\'계마[桂馬]\'는 L자로 움직입니다. 하지만 전진만 할 수 있습니다.';

  @override
  String get learnKnightIntro => '여기서 또 하나 과제가 있습니다. \'계마[桂馬]\'는 다루기 까다로운 말입니다.';

  @override
  String get learnKnightsHaveAFancyWay => '\'계마[桂馬]\'는 재미있는 방향으로 쇼기판 위를 뛰어다닙니다!';

  @override
  String get learnKnightSummary => '\'계마[桂馬]\'는 앞쪽으로 L자형으로 점프할 수 있지만 앞으로 2칸, 옆으로 1칸밖에 점프 못합니다. 하지만 다른 말들이 막고 있으면 점프해서 넘어다닐 수 있습니다.';

  @override
  String get learnPknightSummary => '\'성계[成桂, 승급한 계마]\'의 움직임은 계마와는 전혀 다릅니다. 하지만 금장과 같은 움직임을 취하는 것을 아실 수 있을 겁니다. 그 점을 잘 공부해보시기 바랍니다.';

  @override
  String get learnKnightPromotion => '계마[桂馬]는 승급을 할 수도 있습니다. 승급한 계마의 움직임은 기존과는 다르니 주의하세요.';

  @override
  String get learnKnightComplete => '축하합니다! \'계마[桂馬]\' 다루는 법을 마스터하셨어요!';

  @override
  String get learnThePawn => '\'보병[歩兵]\'';

  @override
  String get learnItMovesForwardOnly => '전진하라!';

  @override
  String get learnPawnIntro => '\'보병[歩兵]\'은 약한 말이지만 엄청난 잠재력을 가진 말입니다';

  @override
  String get learnPawnsMoveOneSquareOnly => '\'보병[歩兵]\'은 바로 앞칸으로 움직일 수 있고, 다음과 같이 상대방의 말을 잡습니다.';

  @override
  String get learnPawnPromotion => '보병[歩兵]도 승급이 가능하고, 움직임은 \'금장[金将]\'과 똑같습니다';

  @override
  String get learnPawnComplete => '축하합니다! 이제 \'보병[歩兵]\'에 대해 모르시는게 없을 겁니다';

  @override
  String get learnPawnSummary => '보병[歩兵]은 이해하기 쉬운 말입니다';

  @override
  String get learnTokinSummary => '이 패턴은 이제 익숙하실겁니다';

  @override
  String get learnTheLance => '\'향차[香車]\'';

  @override
  String get learnItMovesStraightForward => '\'향차[香車]\'는 오로지 앞으로만 이동합니다';

  @override
  String get learnLanceIntro => '이 말은 신중하게 사용하세요';

  @override
  String get learnLancesAreStraighforward => '이 말은 그냥 원하시는 만큼 앞으로 움직일 수 있습니다. 참 쉽죠?';

  @override
  String get learnLancePromotion => '향차는 승급한 후엔 기존과는 다르게 움직입니다. 하지만 어디선가 많이 본 움직임이죠? 그렇습니다. 금장[金将]과 똑같습니다.';

  @override
  String get learnLanceSummary => '그냥 앞으로 움직이세요. 정말 쉽습니다.';

  @override
  String get learnPlanceSummaryTwo => 'The promoted lance moves the same as the gold general.';

  @override
  String get learnLanceComplete => '훌륭합니다!';

  @override
  String get learnTheGold => '\'금장[金将]\'';

  @override
  String get learnItMovesInAnyDirectionExceptDiagonallyBack => '\'금장[金将]\'은 대각선의 양쪽 뒷 방향을 제외하고는 어느 방향이든 움직일 수 있습니다';

  @override
  String get learnGoldIntro => '\'금장[金将]\'의 움직임은 처음엔 외우기 힘들 수도 있지만 하다보면 외워지실 겁니다';

  @override
  String get learnGoldDoesntPromote => '금장[金将]은 \'왕장/옥장[王将/玉将]\'과 더불어서 유일하게 진급이 불가능한 말입니다';

  @override
  String get learnGoldSummary => '이 말의 움직임을 잘 기억해두세요. 다른 종류의 말들이 승급한 후에 이 말과 똑같이 움직입니다.';

  @override
  String get learnGoldComplete => '축하합니다! 잘하셨어요';

  @override
  String get learnTheSilver => '\'은장[銀将]\'';

  @override
  String get learnItMovesEitherForwardOrDiagonallyBack => '\'은장[銀将]\'은 앞방향, 아니면 대각선 뒤의 방향으로 움직입니다';

  @override
  String get learnSilverIntro => '또 하나 보통의 움직임과 다르게 움직이는 말이 있습니다. 이번이 마지막 강좌입니다. 약속할게요!';

  @override
  String get learnSilverPromotion => '은장[銀将]은 승급하면 \'금장[金将]\'과 똑같이 움직입니다';

  @override
  String get learnSilverSummary => '이 움직임은 어느 정도 연습하면 반드시 암기하실 수 있을 겁니다.';

  @override
  String get learnPsilverSummary => '금장과 똑같은 이동법으로, 다른 말들에게서도 많이 볼 수 있는 이동법입니다';

  @override
  String get learnSilverComplete => '축하합니다! 잘하고 있어요';

  @override
  String get learnFundamentals => '기본';

  @override
  String get learnCapture => '공격';

  @override
  String get learnTakeTheEnemyPieces => '상대방의 말을 잡으세요';

  @override
  String get learnCaptureIntro => '무방비한 상대방의 말을 찾아서 잡아보세요!';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => 'Take the enemy pieces!\nAnd don\'t lose yours.';

  @override
  String get learnCaptureComplete => '축하합니다! 어떻게 상대의 말을 잡는지를 배웠습니다!';

  @override
  String get learnPieceDrops => 'Piece drops';

  @override
  String get learnReuseCapturedPieces => 'Reuse captured pieces!';

  @override
  String get learnDropIntro => 'Once again, capture all the opponent\'s pieces, without losing yours!';

  @override
  String get learnCapturedPiecesCanBeDropped => 'Captured pieces can be dropped back on the board on your turn!';

  @override
  String get learnDropLimitations => 'You cannot drop a piece on another piece or drop it where it cannot have any legal moves. Dropping a piece in promotion zone doesn\'t result in promotion.\nTake the enemy pieces!';

  @override
  String get learnYouCannotHaveTwoUnpromotedPawns => 'You cannot have two unpromoted pawns in the same file.';

  @override
  String get learnProtection => '보호';

  @override
  String get learnKeepYourPiecesSafe => '당신의 말을 보호하세요';

  @override
  String get learnProtectionIntro => '상대한테서 공격받을 수 있는 말을 찾아서 보호하세요!';

  @override
  String get learnProtectionComplete => '축하합니다! 상대한테서 말을 뺏기지 않는 것은, 내가 상대의 말을 뺏는 것만큼의 가치가 있습니다.';

  @override
  String get learnEscape => '공격받고 있습니다!\n위협에서 벗어나세요!';

  @override
  String get learnNoEscape => '공격권에서 벗어날순 없더라도 막을 순 있어요!';

  @override
  String get learnMakeSureAllSafe => 'Make sure all your pieces are safe!';

  @override
  String get learnDontForgetYouCanDropToDefend => 'Don’t forget you can drop pieces to defend!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => '상대한테서 그 어떤 말도 그냥 뺏기지 않도록 하세요!';

  @override
  String get learnCheckInOne => '한 수 안에 체크하기';

  @override
  String get learnAttackTheOpponentsKing => '상대의 \'왕장/옥장[王将/玉将]\'을 공격해라';

  @override
  String get learnCheckInOneIntro => '상대의 왕을 공격하세요. 상대는 어쩔 수 없이 방어할 겁니다!';

  @override
  String get learnCheckInOneGoal => '한 수 안에 상대의 왕을 체크[王手]하세요';

  @override
  String get learnCheckInOneComplete => '축하합니다! 상대방을 체크[王手]시키면 상대가 둘 수는 제한적으로 변합니다!';

  @override
  String get learnOutOfCheck => '체크[王手]에서 벗어나기';

  @override
  String get learnDefendYourKing => '왕을 보호하세요';

  @override
  String get learnOutOfCheckIntro => '체크[王手]당했습니다! 도망치거나 공격을 막으세요.';

  @override
  String get learnIfYourKingIsAttacked => 'If your king is attacked, you must deal with the attack.';

  @override
  String get learnEscapeWithTheKing => '왕을 피신시키십시오!';

  @override
  String get learnTheKingCannotEscapeButBlock => '왕이 탈출할 수 없더라도,\n다른 말로 공격을 막을 수는 있습니다!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '최선의 방어는 공격입니다.\n왕을 공격하는 말을 공격하세요!';

  @override
  String get learnGetOutOfCheck => 'Get out of check!';

  @override
  String get learnWatchOutForYourOpponentsReply => 'Watch out for your opponent\'s reply!';

  @override
  String get learnOutOfCheckComplete => '축하합니다! 체크당하면 꼭 벗어나야 함을 명심하세요!';

  @override
  String get learnMateInOne => '한 수 안에 \'체크메이트[詰み]\'하기';

  @override
  String get learnDefeatTheOpponentsKing => '상대의 왕을 굴복시키세요';

  @override
  String get learnMateInOneIntro => '\'체크메이트[詰み]\'란 더 이상 방어할 수 없는 체크 상태입니다. 한마디로 승리죠!';

  @override
  String get learnToWinInShogi => 'To win in shogi, check your opponent\'s king such that they cannot defend. This is mate, or tsume.';

  @override
  String get learnDropsCommonDeliverMate => 'Drops are a very common way to deliver mate.';

  @override
  String get learnAttackYourOpponentsKing => '어떤 방법으로도 체크를 피할 수 없도록 상대방의 왕을 빈틈없이 공격하세요!';

  @override
  String get learnChooseYourPieceCarefully => 'Choose your piece carefully!';

  @override
  String get learnMateWithADroppedPawnIs => 'Mate with a dropped pawn is illegal - in a real game you would be forfeited!';

  @override
  String get learnMateWithAPushedPawnIs => 'Mate with a pushed pawn is fine.';

  @override
  String get learnMateInOneComplete => '축하합니다! 그게 바로 쇼기의 승리방법입니다!';

  @override
  String get learnIntermediate => '중급';

  @override
  String get learnBoardSetup => '쇼기판과 말의 셋팅';

  @override
  String get learnHowTheGameStarts => '게임의 시작방법';

  @override
  String get learnBoardSetupIntro => '두 군대가 맞서 싸울 준비를 합니다';

  @override
  String get learnThisIsTheInitialPosition => '이것이 쇼기의 맨처음 배치입니다.\n계속하려면 원하는 다음 수를 둬보세요.';

  @override
  String get learnFirstPlaceTheKing => 'There are two traditional ways of setting up pieces before a game. We will be teaching the Oohashi (大橋) style, most commonly used by professionals. The king goes first. Move the king to the back rank’s center square.\n';

  @override
  String get learnDropAGold => 'Drop a gold on the left side of the king, then place another gold on the right.';

  @override
  String get learnThenPlaceASilver => 'Then place the silver next to the left-side gold, and a silver beside the right gold.';

  @override
  String get learnDropTheKnights => 'Drop the knights the same way you placed the silvers. Your opponent will be doing the Itou (伊藤) style.';

  @override
  String get learnDropTheLances => 'Drop the lances. Your opponent will start placing pawns left-to-right before the lances. This is the Itou style.';

  @override
  String get learnPlaceTheBishopThenRook => 'Place the bishop above the left knight, then the rook above the right knight. Of course, in real games there is no need to be in sync with your opponent during setup.';

  @override
  String get learnPlaceThePawns => 'Finally, on the 3rd rank, drop pawns the same way you placed the back rank pieces. The circle will be your guide.';

  @override
  String get learnPushingThe3rdPawn => 'Pushing the 3rd pawn to open the bishop’s diagonal is the most common first move. Make this move to continue.';

  @override
  String get learnBoardSetupComplete => '축하합니다! 쇼기판을 셋팅하는 법을 배우셨습니다!';

  @override
  String get learnRepetition => 'Repetition';

  @override
  String get learnFourfoldRepetitionIsADrawExcept => 'Fourfold repetition is a draw, EXCEPT...';

  @override
  String get learnRepetitionIntro => 'Fourfold repetition is a draw Perpetual check is a loss.';

  @override
  String get learnIfTheSamePositionOccurs => 'If the same position occurs 4 times in Shogi, it is an automatic draw. This situation is called sennichite (千日手). Make the only legal move.';

  @override
  String get learnPerpetualCheckIsALoss => 'But, perpetually checking the opponent’s king is a loss for the checking side. Unfortunately for your opponent, they don’t know! Make the only legal move.';

  @override
  String get learnBoardFlippedFindBestMove => 'The board was just flipped. What is the best move here?';

  @override
  String get learnRepetitionComplete => 'The idea behind perpetual check being a loss is to prevent anyone from forcing a draw.';

  @override
  String get learnAdvanced => '상급';

  @override
  String get learnPieceValue => '기물의 가치';

  @override
  String get learnEvaluatePieceStrength => '말의 강함을 대략 평가해봅시다';

  @override
  String get learnPieceValueIntroNew => 'Pieces with high mobility have a higher value.\nThe king is priceless! Losing it means losing the game.';

  @override
  String get learnPawnsAreTheLeastValuable => 'Pawns are the least valuable piece, followed by lances. Knights are slightly more valuable than lances.\nTake the most valuable piece.';

  @override
  String get learnKnightSilverGold => 'Knight < Silver < Gold\nTake the most valuable piece without losing your own.';

  @override
  String get learnGoldBishopRook => 'Gold < Bishop < Rook\nTake the most valuable piece.';

  @override
  String get learnTakeAllThePiecesStartingFromTheMost => 'Take all the pieces in order, starting from the most valuable until the least valuable!';

  @override
  String get learnAnExchangeIs => 'An exchange is when you capture a piece, and lose another. Which is a better exchange? Silver-for-rook, or gold-for-knight?';

  @override
  String get learnTheOpponentJustGaveAway => 'The opponent just gave away his valuable rook for free! Do you take it?';

  @override
  String get learnYourKingsValueIsInfinite => 'The king\'s value is infinite, compared to a rook. What is the best move here?';

  @override
  String get learnTwoGeneralsAreBetter => 'Two generals can be worth more than one major piece. A knight and lance can be better than a general. Find a way to sacrifice the bishop and win two generals.';

  @override
  String get learnRememberWhichPieceIsTheMostValuable => 'Do you remember which piece is the most valuable?';

  @override
  String get learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined => 'The king is more valuable than every other piece combined. It may be OK to sacrifice pieces to attack the opponent\'s king. Just don\'t forget your own king\'s safety as well!';

  @override
  String get learnWhatNext => '더 나아가기';

  @override
  String get learnYouKnowHowToPlayShogi => 'You know how to play shogi, congratulations! Do you want to become a stronger player?';

  @override
  String get learnRegister => '회원가입';

  @override
  String get learnGetAFreeLishogiAccount => '무료로 Lishogi 계정을 만들어보세요';

  @override
  String get learnExerciseYourTacticalSkills => '대처능력을 길러보세요';

  @override
  String get learnShogiResources => '쇼기 자료';

  @override
  String get learnCuratedShogiResources => '다양한 쇼기 자료를 볼 수 있습니다';

  @override
  String get learnPlayPeople => '다른 사람과 대국';

  @override
  String get learnOpponentsFromAroundTheWorld => '전세계 사람들과 대국해보세요';

  @override
  String get learnPlayMachine => '컴퓨터와 대국';

  @override
  String get learnTestYourSkillsWithTheComputer => '컴퓨터와의 대국으로 자신의 실력을 테스트해보세요';

  @override
  String get learnLetsGo => '시작합시다';

  @override
  String learnStageX(String param) {
    return '스테이지 $param';
  }

  @override
  String get learnAwesome => '좋아요!';

  @override
  String get learnExcellent => '훌륭합니다!';

  @override
  String get learnGreatJob => '잘 하셨어요!';

  @override
  String get learnPerfect => '완벽해요!';

  @override
  String get learnOutstanding => '대단해요!';

  @override
  String get learnWayToGo => '그렇죠!';

  @override
  String get learnYesYesYes => '그렇지!';

  @override
  String get learnYoureGoodAtThis => '잘 하시네요!';

  @override
  String get learnNailedIt => '바로 그거에요';

  @override
  String get learnRightOn => '맞습니다!';

  @override
  String learnStageXComplete(String param) {
    return '$param번 스테이지 완료';
  }

  @override
  String get learnNext => '다음';

  @override
  String get learnBackToMenu => '메뉴로 돌아가기';

  @override
  String get learnPuzzleFailed => '잘못된 수입니다';

  @override
  String get learnRetry => '다시';

  @override
  String get learnFailedToSaveScore => 'Failed to save your score';

  @override
  String get learnFailedToResetProgress => 'Failed to reset your progress';

  @override
  String get patronDonate => 'Donate';

  @override
  String get patronLishogiPatron => 'Lishogi Patron';

  @override
  String get patronBecomePatron => 'Become a Lishogi Patron';

  @override
  String perfStatPerfStats(String param) {
    return '$param stats';
  }

  @override
  String get perfStatViewTheGames => 'View the games';

  @override
  String get perfStatProvisional => 'provisional';

  @override
  String get perfStatNotEnoughRatedGames => 'Not enough rated games have been played to establish a reliable rating.';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Progression over the last $param games:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Rating deviation: $param.';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return 'Lower value means the rating is more stable. Above $param, the rating is considered provisional.';
  }

  @override
  String get perfStatTotalGames => 'Total games';

  @override
  String get perfStatRatedGames => 'Rated games';

  @override
  String get perfStatTournamentGames => 'Tournament games';

  @override
  String get perfStatBerserkedGames => 'Berserked games';

  @override
  String get perfStatTimeSpentPlaying => 'Time spent playing';

  @override
  String get perfStatAverageOpponent => 'Average opponent';

  @override
  String get perfStatVictories => 'Victories';

  @override
  String get perfStatDefeats => 'Defeats';

  @override
  String get perfStatDisconnections => 'Disconnections';

  @override
  String get perfStatNotEnoughGames => 'Not enough games played';

  @override
  String perfStatHighestRating(String param) {
    return 'Highest rating: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Lowest rating: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return 'from $param1 to $param2';
  }

  @override
  String get perfStatWinningStreak => 'Winning streak';

  @override
  String get perfStatLosingStreak => 'Losing streak';

  @override
  String perfStatLongestStreak(String param) {
    return 'Longest streak: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Current streak: $param';
  }

  @override
  String get perfStatBestRated => 'Best rated victories';

  @override
  String get perfStatWorstRated => 'Worst rated defeats';

  @override
  String get perfStatGamesInARow => 'Games played in a row';

  @override
  String get perfStatLessThanOneHour => 'Less than one hour between games';

  @override
  String get perfStatMaxTimePlaying => 'Max time spent playing';

  @override
  String get perfStatNow => 'now';

  @override
  String get piecesPawn => 'Pawn';

  @override
  String get piecesLance => 'Lance';

  @override
  String get piecesKnight => 'Knight';

  @override
  String get piecesSilver => 'Silver';

  @override
  String get piecesGold => 'Gold';

  @override
  String get piecesBishop => 'Bishop';

  @override
  String get piecesRook => 'Rook';

  @override
  String get piecesKing => 'King';

  @override
  String get piecesTokin => 'Tokin';

  @override
  String get piecesPromotedlance => 'Promoted lance';

  @override
  String get piecesPromotedknight => 'Promoted knight';

  @override
  String get piecesPromotedsilver => 'Promoted silver';

  @override
  String get piecesHorse => 'Horse';

  @override
  String get piecesDragon => 'Dragon';

  @override
  String get preferencesPreferences => '설정';

  @override
  String get preferencesGameDisplay => '게임 화면';

  @override
  String get preferencesBoardLayout => 'Game board layout';

  @override
  String get preferencesDefaultBoardLayout => 'Default';

  @override
  String get preferencesClearHands => 'Hide ghosts of pieces in hand';

  @override
  String get preferencesHandsBackground => 'Show background behind pieces in hand';

  @override
  String get preferencesPieceAnimation => '기물 움직임 애니메이션';

  @override
  String get preferencesBoardHighlightsLastDests => 'Board highlights - last move/drop';

  @override
  String get preferencesBoardHighlightsCheck => 'Board highlights - check';

  @override
  String get preferencesPieceDestinations => '기물 착지점 (유효한 움직임 및 미리두기)';

  @override
  String get preferencesDropDestinations => 'Drop destinations (valid drops and predrops)';

  @override
  String get preferencesBoardCoordinates => '보드 좌표 (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => '피스 움직임 기록';

  @override
  String get preferencesColorName => 'Name used for individual players';

  @override
  String get preferencesDisplayTouchSquareOverlay => 'Square highlight overlay on touch devices';

  @override
  String get preferencesZenMode => '젠 모드';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Show board resize handle';

  @override
  String get preferencesOnlyOnInitialPosition => 'Only on initial position';

  @override
  String get preferencesShogiClock => 'Shogi clock';

  @override
  String get preferencesTenthsOfSeconds => '1/10초 단위';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '남은 시간이 10초 미만일 때';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '시간이 위태로울 때 소리 재생';

  @override
  String get preferencesGiveMoreTime => '시간 더 주기';

  @override
  String get preferencesGameBehavior => 'Game behaviour';

  @override
  String get preferencesHowDoYouMovePieces => '기물을 어떻게 움직이나요?';

  @override
  String get preferencesClickTwoSquares => '현재 위치와 원하는 위치에 클릭하기';

  @override
  String get preferencesDragPiece => '드래그';

  @override
  String get preferencesBothClicksAndDrag => '아무 방법으로';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => '미리두기 (상대 턴일 때)';

  @override
  String get preferencesTakebacksWithOpponentApproval => '무르기 (상대 승인과 함께)';

  @override
  String get preferencesInCasualGamesOnly => '캐주얼 모드에서만';

  @override
  String get preferencesMoveConfirmation => '피스를 움직이기 전에 물음';

  @override
  String get preferencesInCorrespondenceGames => '긴 대국에서만';

  @override
  String get preferencesCorrespondenceAndUnlimited => '긴 대국과 무제한';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '기권 또는 무승부 제안시 물음';

  @override
  String get preferencesInputMovesWithTheKeyboard => '키보드 입력';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'Scroll on the board to replay moves';

  @override
  String get preferencesWesternNotation => 'Western notation';

  @override
  String get preferencesJapaneseNotation => 'Japanese notatation';

  @override
  String get preferencesKitaoKawasakiNotation => 'Kitao-Kawasaki notation';

  @override
  String get preferencesKifNotation => 'Kif notation';

  @override
  String get preferencesYorozuyaNotation => 'Yorozuya notation';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '설정이 저장되었습니다.';

  @override
  String get preferencesSmallMoves => 'Small moves';

  @override
  String get preferencesTraditional => 'Traditional';

  @override
  String get preferencesAudibleClocks => 'Clocks allowed to make sounds';

  @override
  String get preferencesSystemSound => 'System';

  @override
  String get preferencesMyClock => 'My clock';

  @override
  String get preferencesMyAndOpponentClock => 'My and my opponent\'s clock';

  @override
  String get preferencesAllClocks => 'All clocks';

  @override
  String get preferencesNoFlags => 'Hide all flags';

  @override
  String get preferencesNoRanks => 'Hide all ranks';

  @override
  String get puzzlePuzzleThemes => 'Puzzle themes';

  @override
  String get puzzleRecommended => 'Recommended';

  @override
  String get puzzlePhases => 'Phases';

  @override
  String get puzzleMotifs => 'Motifs';

  @override
  String get puzzleLengths => 'Lengths';

  @override
  String get puzzleMates => 'Mates';

  @override
  String get puzzleGoals => 'Goals';

  @override
  String get puzzleOrigin => 'Origin';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'Did you like this puzzle?';

  @override
  String get puzzleVoteToLoadNextOne => 'Vote to load the next one!';

  @override
  String puzzleYourPuzzleRatingX(String param) {
    return 'Your puzzle rating: $param';
  }

  @override
  String puzzleFindTheBestMoveForX(String param) {
    return 'Find the best move for $param.';
  }

  @override
  String get puzzleToGetPersonalizedPuzzles => 'To get personalized puzzles:';

  @override
  String puzzlePuzzleId(String param) {
    return 'Puzzle $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'Puzzle of the day';

  @override
  String get puzzleClickToSolve => 'Click to solve';

  @override
  String get puzzleBestMove => 'Best move!';

  @override
  String get puzzleKeepGoing => 'Keep going…';

  @override
  String get puzzlePuzzleSuccess => 'Success!';

  @override
  String get puzzlePuzzleComplete => 'Puzzle complete!';

  @override
  String get puzzleNotTheMove => 'That\'s not the move!';

  @override
  String get puzzleTrySomethingElse => 'Try something else.';

  @override
  String puzzleRatingX(String param) {
    return 'Rating: $param';
  }

  @override
  String get puzzleHidden => 'hidden';

  @override
  String puzzlePuzzleSource(String param) {
    return 'Source: $param';
  }

  @override
  String get puzzleContinueTraining => 'Continue training';

  @override
  String get puzzleDifficultyLevel => 'Difficulty level';

  @override
  String get puzzleNormal => 'Normal';

  @override
  String get puzzleEasier => 'Easier';

  @override
  String get puzzleEasiest => 'Easiest';

  @override
  String get puzzleHarder => 'Harder';

  @override
  String get puzzleHardest => 'Hardest';

  @override
  String get puzzleAddAnotherTheme => 'Add another theme';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'Jump to next puzzle immediately';

  @override
  String get puzzlePuzzleDashboard => 'Puzzle dashboard';

  @override
  String get puzzlePuzzleDashboardSubtitle => 'Train, analyse, improve';

  @override
  String get puzzleImprovementAreas => 'Improvement areas';

  @override
  String get puzzleImprovementAreasSubtitle => 'Train these to optimize your progress!';

  @override
  String get puzzleStrengths => 'Strengths';

  @override
  String get puzzleStrengthsSubtitle => 'You perform the best in these themes';

  @override
  String get puzzleHistory => 'Puzzle history';

  @override
  String get puzzleSolved => 'solved';

  @override
  String get puzzleFailed => 'failed';

  @override
  String get puzzleFromMyGames => 'From my games';

  @override
  String get puzzleLookupOfPlayer => 'Lookup puzzles from a player\'s games';

  @override
  String puzzleFromXGames(String param) {
    return 'Puzzles from $param\' games';
  }

  @override
  String get puzzleSubmissions => 'Puzzle submissions';

  @override
  String get puzzleSearchPuzzles => 'Search puzzles';

  @override
  String puzzleFromXGamesFound(String param1, String param2) {
    return '$param1 puzzles found in $param2 games';
  }

  @override
  String get puzzleMarkedForDeletion => 'This puzzle is marked for deletion';

  @override
  String get puzzleNothingToShow => 'Nothing to show.';

  @override
  String get puzzlePlayMorePuzzles => 'Nothing to show, go play some more puzzles!';

  @override
  String get puzzlePlayPuzzlesFirst => 'Nothing to show, go play some puzzles first!';

  @override
  String get puzzleMetricPlayed => 'played';

  @override
  String get puzzleMetricPerformance => 'performance';

  @override
  String get puzzleMetricSolved => 'solved';

  @override
  String get puzzleMetricToReplay => 'to replay';

  @override
  String get puzzleSubmitNewPuzzles => 'Submit new puzzles';

  @override
  String get puzzleSubmitIntro => 'If you found an interesting position and want to share the problem with others, you can submit it here.';

  @override
  String get puzzleSubmitOneSolution => 'A puzzle should have only one possible solution. You can check this on the analysis board with the engine set to output multiple pvs.';

  @override
  String get puzzleSubmitQueue => 'Puzzle will be verified by Lishogi together with generating solution and themes. Submitted puzzles are put into a queue and it might take days before they appear publicly.';

  @override
  String get puzzleSubmitRejection => 'Lishogi usually has to go through thousands of positions before a puzzle is found, so the puzzles you submit might be rejected.';

  @override
  String get puzzleSubmitAuthorship => 'Submit only puzzles you have authored, have the consent of the author or puzzles that are in public domain.';

  @override
  String get puzzlePuzzlesInSfen => 'Puzzles in SFEN format';

  @override
  String puzzleOneSfenPerLineX(String param) {
    return 'One SFEN per line (max $param)';
  }

  @override
  String get puzzleSource => 'Source';

  @override
  String get puzzleSourceHelp => 'Optional - will be shown next to the puzzle';

  @override
  String puzzleTooManySubmittedX(String param) {
    return 'You can submit at most $param positions per day. Try again later.';
  }

  @override
  String get puzzleNoPuzzlesFromGames => 'You have no puzzles in the database, but Lishogi still loves you very much.';

  @override
  String get puzzleNoSubmissions => 'You have not submitted any puzzles, but you can always change that.';

  @override
  String get puzzlePlayerGames => 'Player games';

  @override
  String get puzzlePlayerGamesDescription => 'Lookup puzzles generated from your games, or from another player\'s games.';

  @override
  String get puzzleNoMorePuzzles => 'No more puzzles available! Try another theme.';

  @override
  String get puzzleUnknownAuthor => 'Unknown author';

  @override
  String puzzleReplayingXPuzzles(String param) {
    return 'Replaying $param puzzles';
  }

  @override
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count times',
    );
    return '$_temp0';
  }

  @override
  String puzzleSubmissionsBeingVerified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puzzles you have submitted are being verified ($count puzzles in queue). Thank you!',
      one: 'Puzzles you have submitted are being verified ($count puzzle in queue). Thank you!',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbSubmittedByX(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puzzles submitted by $param2',
      one: '$count puzzle submitted by $param2',
    );
    return '$_temp0';
  }

  @override
  String puzzleNbInQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puzzles in queue',
      one: '$count puzzle in queue',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvantage => 'Advantage';

  @override
  String get puzzleThemeAdvantageDescription => 'Seize your chance to get a decisive advantage.';

  @override
  String get puzzleThemeCrushing => 'Crushing';

  @override
  String get puzzleThemeCrushingDescription => 'Spot the opponent blunder to obtain a crushing advantage.';

  @override
  String get puzzleThemeEquality => 'Equality';

  @override
  String get puzzleThemeEqualityDescription => 'Come back from a losing position, and secure a draw or a balanced position.';

  @override
  String get puzzleThemeEndgame => 'Endgame';

  @override
  String get puzzleThemeEndgameDescription => 'A tactic during the last phase of the game.';

  @override
  String get puzzleThemeFork => 'Fork';

  @override
  String get puzzleThemeForkDescription => 'A move where the moved piece attacks two opponent pieces at once.';

  @override
  String get puzzleThemeLong => 'Long puzzle';

  @override
  String get puzzleThemeLongDescription => 'Five moves to win.';

  @override
  String get puzzleThemeMate => 'Mate';

  @override
  String get puzzleThemeMateDescription => 'Win the game with style.';

  @override
  String get puzzleThemeMateIn1 => 'Mate in 1';

  @override
  String get puzzleThemeMateIn1Description => 'Deliver checkmate in one move.';

  @override
  String get puzzleThemeMateIn3 => 'Mate in 3';

  @override
  String get puzzleThemeMateIn3Description => 'Deliver checkmate in three moves.';

  @override
  String get puzzleThemeMateIn5 => 'Mate in 5';

  @override
  String get puzzleThemeMateIn5Description => 'Deliver checkmate in five moves.';

  @override
  String get puzzleThemeMateIn7 => 'Mate in 7';

  @override
  String get puzzleThemeMateIn7Description => 'Deliver checkmate in seven moves.';

  @override
  String get puzzleThemeMateIn9 => 'Mate in 9 or more';

  @override
  String get puzzleThemeMateIn9Description => 'Figure out a long mating sequence.';

  @override
  String get puzzleThemeMiddlegame => 'Middlegame';

  @override
  String get puzzleThemeMiddlegameDescription => 'A tactic during the second phase of the game.';

  @override
  String get puzzleThemeOneMove => 'One-move puzzle';

  @override
  String get puzzleThemeOneMoveDescription => 'A puzzle that is only one move long.';

  @override
  String get puzzleThemeOpening => 'Opening';

  @override
  String get puzzleThemeOpeningDescription => 'A tactic during the first phase of the game.';

  @override
  String get puzzleThemePin => 'Pin';

  @override
  String get puzzleThemePinDescription => 'A tactic involving pins, where a piece is unable to move without revealing an attack on a higher value piece.';

  @override
  String get puzzleThemeSacrifice => 'Sacrifice';

  @override
  String get puzzleThemeSacrificeDescription => 'A tactic involving giving up material in the short-term, to gain an advantage again after a forced sequence of moves.';

  @override
  String get puzzleThemeShort => 'Short puzzle';

  @override
  String get puzzleThemeShortDescription => 'Three moves to win.';

  @override
  String get puzzleThemeHealthyMix => 'Healthy mix';

  @override
  String get puzzleThemeHealthyMixDescription => 'A bit of everything. You don\'t know what to expect, so you remain ready for anything! Just like in real games.';

  @override
  String get puzzleThemeTsume => 'Tsume';

  @override
  String get puzzleThemeTsumeDescription => 'Your goal is to checkmate your opponent. Every move you make has to be a check.';

  @override
  String get puzzleThemeStrikingPawn => 'Striking pawn';

  @override
  String get puzzleThemeStrikingPawnDescription => 'A tactitc involving dropping a pawn in front of opponent\'s piece and attacking it.';

  @override
  String get puzzleThemeJoiningPawn => 'Joining pawn';

  @override
  String get puzzleThemeJoiningPawnDescription => 'A tactic in which a pawn is sacrificially dropped in front of opponent\'s piece.';

  @override
  String get puzzleThemeEdgeAttack => 'Edge attack';

  @override
  String get puzzleThemeEdgeAttackDescription => 'A tactic involving attacking opponent\'s first or ninth file.';

  @override
  String get puzzleThemeVeryLong => 'Very long puzzle';

  @override
  String get puzzleThemeVeryLongDescription => 'Seven moves or more to win.';

  @override
  String get puzzleThemeLishogiGames => 'From Lishogi games';

  @override
  String get puzzleThemeLishogiGamesDescription => 'Puzzles generated from games played on Lishogi.';

  @override
  String get puzzleThemeOtherSources => 'From other sources';

  @override
  String get puzzleThemeOtherSourcesDescription => 'Many thanks to everyone who submitted or allowed Lishogi to use these puzzles!';

  @override
  String get searchSearch => '검색';

  @override
  String get settingsSettings => '설정';

  @override
  String get settingsCloseAccount => '계정 폐쇄';

  @override
  String get settingsClosingIsDefinitive => '폐쇄 결정은 바꾸거나, 되돌릴 수 없습니다. 정말로 하실 건가요?';

  @override
  String get settingsCantOpenSimilarAccount => '대소문자가 다르더라도, 똑같은 이름으로 계정을 다시 열 수 없습니다.';

  @override
  String get settingsChangedMindDoNotCloseAccount => '마음이 바뀌었습니다, 계정을 폐쇄하지 않곘습니다';

  @override
  String get settingsCloseAccountExplanation => '정말로 계정을 닫고 싶으신가요? 게정 폐쇄는 되돌릴 수 없습니다. 절대로 다시 로그인 할 수 없습니다.';

  @override
  String get settingsThisAccountIsClosed => '계정이 폐쇄됩니다.';

  @override
  String get shogi => 'Shogi';

  @override
  String get playWithAFriend => '친구와 게임하기';

  @override
  String get playWithTheMachine => '체스 엔진과 게임하기';

  @override
  String get playOtherPlayers => 'Play other players';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '이 URL로 친구를 초대해 친구와 같이 체스를 두세요.';

  @override
  String get gameOver => '게임 종료';

  @override
  String get waitingForOpponent => '상대를 기다리는 중';

  @override
  String get waiting => '기다리는 중';

  @override
  String get yourTurn => '내 차례';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return 'Defeated $param1 level $param2';
  }

  @override
  String get level => '레벨';

  @override
  String levelX(String param) {
    return 'Level $param';
  }

  @override
  String get toggleTheChat => '채팅 끄기/켜기';

  @override
  String get chat => '채팅';

  @override
  String get page => 'Page';

  @override
  String get resign => '기권하기';

  @override
  String get checkmate => '체크메이트';

  @override
  String get stalemate => '스테일메이트';

  @override
  String get resignation => 'Resignation';

  @override
  String get check => 'Check';

  @override
  String get impasse => 'Impasse';

  @override
  String get repetition => 'Repetition';

  @override
  String get perpetualCheck => 'Perpetual check';

  @override
  String get royalsLost => 'All royal pieces lost';

  @override
  String get bareKing => 'Bare king';

  @override
  String get lionCaptured => 'The lion was captured';

  @override
  String get tryRule => 'Try rule';

  @override
  String get illegalMove => 'Illegal move';

  @override
  String xPlayedY(String param1, String param2) {
    return '$param1 played $param2';
  }

  @override
  String xIsPlayingY(String param1, String param2) {
    return '$param1 is playing $param2';
  }

  @override
  String xWon(String param) {
    return '$param won!';
  }

  @override
  String xLost(String param) {
    return '$param lost!';
  }

  @override
  String get gameWasDraw => 'Game was a draw!';

  @override
  String get winnerIsNotYetDecided => 'Winner is not yet decided.';

  @override
  String get gote => 'Gote';

  @override
  String get white => '백색';

  @override
  String get sente => 'Sente';

  @override
  String get black => '흑색';

  @override
  String get shitate => 'Shitate';

  @override
  String get uwate => 'Uwate';

  @override
  String get randomColor => '무작위';

  @override
  String get createAGame => '새 게임 만들기';

  @override
  String xIsVictorious(String param) {
    return '$param is victorious';
  }

  @override
  String youPlayAsX(String param) {
    return 'You play as $param';
  }

  @override
  String get itsYourTurn => '당신이 둘 차례입니다!';

  @override
  String get cheatDetected => 'Cheat Detected';

  @override
  String get newOpponent => '새 상대';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '상대가 재대결을 원합니다';

  @override
  String get joinTheGame => '게임 참가';

  @override
  String get registeredJoinTheGame => 'Only registered users can join games from other registered users';

  @override
  String get outsideYourRating => 'Your rating is outside the allowed range for this game';

  @override
  String get gameWasNotCreated => 'Game was not created';

  @override
  String get gamesOutsideYourRatingRange => 'Show games outside your rating range';

  @override
  String xPlays(String param) {
    return '$param to play';
  }

  @override
  String get opponentLeftChoices => '당신의 상대가 게임을 나갔습니다. 상대를 기다리거나 승리 또는 무승부 처리할 수 있습니다.';

  @override
  String get forceResignation => '승리 처리';

  @override
  String get forceDraw => '무승부 처리';

  @override
  String get talkInChat => '건전한 채팅을 해주세요!';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get noTeamAdsInChat => 'Please don\'t advertise teams in the chat.';

  @override
  String get voiceChat => 'Voice chat';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => '이 URL로 가장 먼저 들어온 사람과 체스를 두게 됩니다.';

  @override
  String xResigned(String param) {
    return '$param resigned';
  }

  @override
  String xLeftTheGame(String param) {
    return '$param left the game';
  }

  @override
  String xDidntMove(String param) {
    return '$param didn\'t move';
  }

  @override
  String xPlayedIllegalMove(String param) {
    return '$param played an illegal move';
  }

  @override
  String playbanWarningAbort(String param) {
    return 'Warning, $param. Aborting too many games will result in a temporary ban.';
  }

  @override
  String playbanWarningNoStart(String param) {
    return 'Warning, $param. Failing to start games will result in a temporary ban.';
  }

  @override
  String playbanWarningRageQuit(String param) {
    return 'Warning, $param. Leaving games without resigning will result in a temporary ban.';
  }

  @override
  String playbanWarningSitting(String param) {
    return 'Warning, $param. Letting time run out instead of resigning will result in a temporary ban.';
  }

  @override
  String playbanWarningSandbag(String param) {
    return 'Warning, $param. Losing games on purpose will result in a ban.';
  }

  @override
  String get requestAComputerAnalysis => '컴퓨터 분석 요청';

  @override
  String get computerAnalysis => '컴퓨터 분석';

  @override
  String get computerAnalysisAvailable => '컴퓨터 분석이 가능합니다.';

  @override
  String get analysis => '분석';

  @override
  String get analysisDescription => 'Analyse shogi positions and variations on an interactive shogi board';

  @override
  String depthX(String param) {
    return '$param수 앞 계산 완료';
  }

  @override
  String get serverAnalysis => 'Server analysis';

  @override
  String get usingServerAnalysis => '서버 분석 사용하기';

  @override
  String get loadingEngine => '엔진 로드 중 ...';

  @override
  String get engineFailedToLoad => 'Engine failed to load';

  @override
  String get cloudAnalysis => '클라우드 분석';

  @override
  String get localAnalysis => 'Local analysis';

  @override
  String get goDeeper => '더 깊게 분석하기';

  @override
  String get showThreat => '위험요소 표시하기';

  @override
  String get inLocalBrowser => '브라우저에서';

  @override
  String get toggleLocalEvaluation => '개인 컴퓨터에서 분석하기';

  @override
  String get promoteVariation => '게임 분석 후에 어떤 수에 대한 예상결과들을 확인하고 싶다면';

  @override
  String get makeMainLine => '주 라인으로 하기';

  @override
  String get deleteFromHere => '여기서부터 삭제';

  @override
  String get forceVariation => '변화 강제하기';

  @override
  String get move => '수';

  @override
  String get capture => 'Capture';

  @override
  String get close => '닫기';

  @override
  String get unknown => '알 수 없음';

  @override
  String averageRatingX(String param) {
    return '평균 레이팅: $param';
  }

  @override
  String get noGameFound => '게임을 찾을 수 없습니다.';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get returnToHomepage => 'Return to homepage';

  @override
  String get kif => 'KIF';

  @override
  String get csa => 'CSA';

  @override
  String get importKif => 'Import KIF';

  @override
  String get importCsa => 'Import CSA';

  @override
  String get delete => '삭제';

  @override
  String get deleteThisImportedGame => '가져온 게임을 삭제할까요?';

  @override
  String get replayMode => '게임 다시보기';

  @override
  String get realtimeReplay => '실시간';

  @override
  String get byCPL => '평가치변화';

  @override
  String get bestMoveArrow => '화살표로 최상의 수 표시하기';

  @override
  String get evaluationGauge => '평가치를 표시';

  @override
  String get multipleLines => '해석 라인 수';

  @override
  String get cpus => 'CPU 갯수';

  @override
  String get memory => '메모리';

  @override
  String get infiniteAnalysis => '무한분석';

  @override
  String get removesTheDepthLimit => '탐색 깊이 제한을 없애고 컴퓨터를 따뜻하게 해줍니다.';

  @override
  String get blunder => '심각한 실수';

  @override
  String get blunders => '치명적 실수';

  @override
  String get mistake => '실수';

  @override
  String get mistakes => '실수';

  @override
  String get inaccuracy => '잘못된 판단';

  @override
  String get inaccuracies => '사소한 실수';

  @override
  String get moveTimes => '이동 시간';

  @override
  String get flipBoard => '보드 돌리기';

  @override
  String get offerDraw => '무승부 요청';

  @override
  String get offerAdjournment => 'Offer adjournment';

  @override
  String get offerResumption => 'Offer resumption';

  @override
  String get acceptResumption => 'Accept resumption';

  @override
  String get draw => '무승부';

  @override
  String get gameAdjourned => 'Game was adjourned';

  @override
  String get gameResumed => 'Game was resumed';

  @override
  String get currentGames => '진행 중인 게임';

  @override
  String get viewInFullSize => '크게 보기';

  @override
  String get logOut => '로그아웃';

  @override
  String get signIn => '로그인';

  @override
  String get youNeedAnAccountToDoThat => '회원만이 접근할 수 있습니다.';

  @override
  String get signUp => '회원 가입';

  @override
  String get computersAreNotAllowedToPlay => '컴퓨터나 컴퓨터의 도움을 받는 플레이어는 대국이 금지되어 있습니다. 대국할 때 체스 엔진이나 관련 자료, 또는 주변 플레이어로부터 도움을 받지 마십시오. 또한, 다중 계정 사용은 권장하지 않으며 지나치게 많은 다중 계정을 사용할 시 계정이 차단될 수 있습니다.';

  @override
  String get games => '게임';

  @override
  String get forum => '포럼';

  @override
  String get forumDescription => 'Shogi discussions and feedback about Lishogi development';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1(이)가 $param2 쓰레드에 글을 씀';
  }

  @override
  String get latestForumPosts => '최근 포럼 글';

  @override
  String get players => '플레이어';

  @override
  String get friends => '친구들';

  @override
  String get discussions => '토론';

  @override
  String get today => '오늘';

  @override
  String get yesterday => '어제';

  @override
  String get minutesPerSide => '주어진 시간(분)';

  @override
  String get variant => '변형게임';

  @override
  String get variants => '변형';

  @override
  String get timeControl => '시간 제한';

  @override
  String get realTime => '짧은 대국';

  @override
  String get correspondence => '긴 대국';

  @override
  String get daysPerTurn => '한 수에 걸리는 일수';

  @override
  String get oneDay => '1일';

  @override
  String get time => '시간';

  @override
  String get rating => '레이팅';

  @override
  String get ratingStats => '레이팅 통계';

  @override
  String get username => '아이디';

  @override
  String get usernameOrEmail => '사용자 이름이나 이메일 주소';

  @override
  String get changeUsername => '사용자명 변경';

  @override
  String get changeUsernameNotSame => '글자의 대소문자 변경만 가능합니다 예: \"johndoe\" to \"JohnDoe\".';

  @override
  String get changeUsernameDescription => '닉네임 변경하기: 대/소문자의 변경만이 허용되며, 단 한번만 가능한 작업입니다.';

  @override
  String get password => '비밀번호';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get changeEmail => '메일 주소 변경';

  @override
  String get email => '메일';

  @override
  String get passwordReset => '비밀번호 초기화';

  @override
  String get loginByEmail => 'Log in by email';

  @override
  String get rank => '순위';

  @override
  String get rankGrade => 'Rank';

  @override
  String rankX(String param) {
    return '랭킹: $param';
  }

  @override
  String get gamesPlayed => '게임';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => '취소';

  @override
  String get start => 'Start';

  @override
  String get timeOut => '시간 초과';

  @override
  String get drawOfferSent => '무승부를 요청했습니다';

  @override
  String get drawOfferAccepted => '무승부 요청이 승낙 됐습니다';

  @override
  String get drawOfferCanceled => '무승부 요청을 취소했습니다';

  @override
  String get adjournmentOfferSent => 'Adjournment offer sent';

  @override
  String get adjournmentOfferCanceled => 'Adjournment offer cancelled';

  @override
  String get adjournmentOfferAccepted => 'Adjournment offer accepted';

  @override
  String get resumptionOfferSent => 'Resumption offer sent';

  @override
  String get resumptionOfferCanceled => 'Resumption offer cancelled';

  @override
  String xOffersDraw(String param) {
    return '$param offers draw';
  }

  @override
  String xDeclinesDraw(String param) {
    return '$param declines draw';
  }

  @override
  String get yourOpponentOffersADraw => '상대가 무승부를 요청했습니다';

  @override
  String xOffersAdjournment(String param) {
    return '$param offers adjournment';
  }

  @override
  String xDeclinesAdjournment(String param) {
    return '$param declines adjournment';
  }

  @override
  String get yourOpponentOffersAnAdjournment => 'Your opponent offers an adjournment';

  @override
  String xOffersResumption(String param) {
    return '$param proposes resumption';
  }

  @override
  String xDeclinesResumption(String param) {
    return '$param declines resumption';
  }

  @override
  String get yourOpponentProposesResumption => 'Your opponent proposes resumption';

  @override
  String xGetsMoreTime(String param) {
    return '$param gets more time';
  }

  @override
  String get lishogiHasBeenUpdated => 'Lishogi has been updated! Sorry for the inconvenience.';

  @override
  String get makeASealedMove => 'Make a move, that will be played after the game is resumed';

  @override
  String get waitingForASealedMove => 'Waiting for the opponent to make a sealed move';

  @override
  String get accept => '승낙';

  @override
  String get decline => '거절';

  @override
  String get playingRightNow => '대국 중';

  @override
  String get eventInProgress => '지금 대국 중';

  @override
  String get finished => '종료';

  @override
  String finishesX(String param) {
    return '$param 남음';
  }

  @override
  String get abortGame => '게임 중단';

  @override
  String get gameAborted => '게임 중단됨';

  @override
  String get rules => 'Rules';

  @override
  String get standard => '표준';

  @override
  String get minishogi => 'Minishogi';

  @override
  String get chushogi => 'Chushogi';

  @override
  String get annanshogi => 'Annanshogi';

  @override
  String get kyotoshogi => 'Kyotoshogi';

  @override
  String get checkshogi => 'Checkshogi';

  @override
  String get dobutsu => 'Dobutsu';

  @override
  String get standardDescription => 'Standard rules of shogi';

  @override
  String get minishogiDescription => 'Same rules as standard shogi, but played on a smaller 5x5 board';

  @override
  String get chushogiDescription => 'The most popular historical variant of shogi played on a 12x12 board';

  @override
  String get kyotoshogiDescription => 'Modern variant of shogi with alternating unique promotions on a 5x5 board';

  @override
  String get annanshogiDescription => 'Variant similar to standard shogi, where pieces move like friendly pieces behind them';

  @override
  String get checkshogiDescription => 'Just like standard shogi, but first to check opponent\'s king wins';

  @override
  String get dobutsuDescription => 'A beginner-friendly shogi variant on a very small board';

  @override
  String get unlimited => '무제한';

  @override
  String get mode => '모드';

  @override
  String get casual => '캐주얼';

  @override
  String get rated => '레이팅';

  @override
  String get casualTournament => '일반';

  @override
  String get ratedTournament => '레이팅';

  @override
  String get rematch => '재대결';

  @override
  String get rematchOfferSent => '재대결 요청을 보냈습니다';

  @override
  String get rematchOfferAccepted => '재대결 요청이 승낙됐습니다';

  @override
  String get rematchOfferCanceled => '재대결 요청이 취소됐습니다';

  @override
  String get rematchOfferDeclined => '재대결 요청이 거절됐습니다';

  @override
  String get viewRematch => '재대결 보러 가기';

  @override
  String get confirmMove => '수 확인';

  @override
  String get play => '플레이';

  @override
  String get inbox => '받은편지함';

  @override
  String get streamerManager => 'Streamer manager';

  @override
  String get coachManager => 'Coach manager';

  @override
  String get chatRoom => '채팅';

  @override
  String get loginToChat => '채팅에 로그인하기';

  @override
  String get youHaveBeenTimedOut => '채팅에서 로그아웃 되었습니다.';

  @override
  String get composeMessage => '메시지 작성';

  @override
  String get subject => '제목';

  @override
  String get send => '전송';

  @override
  String get incrementInSeconds => '턴 당 추가 시간(초)';

  @override
  String get byoyomiInSeconds => 'Byoyomi in seconds';

  @override
  String get numberOfPeriods => 'Number of periods';

  @override
  String get freeOnlineShogi => 'Free Online Shogi';

  @override
  String get exportGames => '게임 내보내기';

  @override
  String get export => 'Export';

  @override
  String get ratingRange => 'ELO 범위';

  @override
  String get thisAccountViolatedTos => 'This account violated the Lishogi Terms of Service';

  @override
  String get proposeATakeback => '무르기를 요청합니다';

  @override
  String get takebackPropositionSent => '무르기 요청을 보냈습니다';

  @override
  String get takebackPropositionDeclined => '무르기 요청이 거절됐습니다';

  @override
  String get takebackPropositionAccepted => '무르기 요청이 승낙됐습니다';

  @override
  String get takebackPropositionCanceled => '무르기 요청이 취소됐습니다';

  @override
  String get yourOpponentProposesATakeback => '상대가 무르기를 요청합니다';

  @override
  String get bookmarkThisGame => '이 게임을 즐겨찾기에 추가하기';

  @override
  String get tournament => '토너먼트';

  @override
  String get tournamentLeaderboard => 'Tournament leaderboard';

  @override
  String get tournaments => '토너먼트';

  @override
  String get myTournaments => 'My tournaments';

  @override
  String get tournamentPoints => '토너먼트 점수';

  @override
  String get viewTournament => '토너먼트 보기';

  @override
  String get backToTournament => '토너먼트로 돌아가기';

  @override
  String get thematic => '국면지정';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return '사용자의 임시 등급 $param는 임시적입니다.';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '귀하의 $param1 레이팅($param2)은 너무 높습니다.';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '$param1 랭크가 너무 높습니다. ($param2)';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '$param1 랭크가 너무 낮습니다. ($param2)';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2 레이팅 $param1 이상';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '$param2 레이팅 $param1 이하';
  }

  @override
  String mustBeInTeam(String param) {
    return '팀 $param 의 멤버에 한정';
  }

  @override
  String youAreNotInTeam(String param) {
    return '팀 $param 에 소속되지 않았습니다.';
  }

  @override
  String get backToGame => '게임으로 돌아가기';

  @override
  String get siteDescription => 'Free online shogi server. Play shogi in a clean interface. No registration, no ads, no plugin required. Play shogi with the computer, friends or random opponents.';

  @override
  String get shogiDescription => 'Shogi, also known as \"将棋\" in Japanese, is a two-player strategy board game that has been played in Japan for centuries. It is often referred to as \"Japanese chess\" due to its similarities to the Western game of chess, but has unique features that make it a distinct game in its own right.';

  @override
  String learnShogiHereX(String param) {
    return 'If you are not familiar with the rules of shogi, check out - $param.';
  }

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1(이)가 팀 $param2에 가입했습니다.';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1(이)가 팀 $param2(을)를 만들었습니다.';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param 님이 스트리밍을 시작했습니다';
  }

  @override
  String get averageElo => '평균 레이팅';

  @override
  String get location => '주소';

  @override
  String get filterGames => '필터';

  @override
  String get reset => '초기화';

  @override
  String get apply => '적용';

  @override
  String get save => '저장하기';

  @override
  String get leaderboard => '리더보드';

  @override
  String get leaderboards => 'Leaderboards';

  @override
  String get bestPlayersInVariousCategories => 'Best players in various categories';

  @override
  String topXPlayersInY(String param1, String param2) {
    return 'Top $param1 best players in $param2, sorted by rating';
  }

  @override
  String get pasteTheKifCsaStringHere => 'Paste the KIF or CSA text here';

  @override
  String get orUploadKifCsaFile => 'Or upload a KIF/CSA file';

  @override
  String get fromPosition => '정해진 보드판에서 시작';

  @override
  String get continueFromHere => '여기서부터 시작';

  @override
  String get toStudy => '연구';

  @override
  String get importGame => '게임 불러오기';

  @override
  String get importCategory => 'Import';

  @override
  String get importedGame => 'Game was imported.';

  @override
  String importedByX(String param) {
    return 'Imported by $param';
  }

  @override
  String get importGameKifCsaExplanation => 'Paste a game KIF or CSA to get a browsable replay, computer analysis, game chat and shareable URL.';

  @override
  String get thisIsAShogiCaptcha => 'This is a shogi CAPTCHA.';

  @override
  String get clickOnTheBoardToMakeYourMove => '보드를 클릭해서 체스 퍼즐을 풀고 당신이 사람임을 알려주세요.';

  @override
  String get captcha_fail => 'Please solve the shogi captcha.';

  @override
  String get notACheckmate => '체크메이트가 아닙니다.';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param to checkmate in one move';
  }

  @override
  String get retry => '재시도';

  @override
  String get reconnecting => '연결 재시도 중';

  @override
  String get noFriendsOnline => '접속 중인 친구가 없습니다';

  @override
  String get favoriteOpponents => '관심있는 상대';

  @override
  String get follow => '팔로우';

  @override
  String get following => '팔로잉';

  @override
  String get followingList => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => '팔로우 취소';

  @override
  String get block => '차단';

  @override
  String get blocked => '차단됨';

  @override
  String get unblock => '차단 해제';

  @override
  String get thanksForReport => 'Thanks for the report';

  @override
  String get reportedSomeoneBanned => 'Someone you reported was banned';

  @override
  String get moderatorsReportReview => 'The moderators will review it very soon, and take appropriate action.';

  @override
  String get blockSuggestions => 'In the meantime, you can block this user:';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1(이)가 $param2(을)를 팔로우했습니다';
  }

  @override
  String get more => '더보기';

  @override
  String get memberSince => '가입 시기:';

  @override
  String lastSeenActive(String param) {
    return '최근 로그인: $param';
  }

  @override
  String get challengeToPlay => '도전하기';

  @override
  String get viewChallenge => 'View challenge';

  @override
  String get noChallenges => 'No challenges';

  @override
  String get player => '플레이어';

  @override
  String get list => '목록';

  @override
  String get graph => '그래프';

  @override
  String get openTournaments => '시작 예정 토너먼트';

  @override
  String get duration => '경기 시간';

  @override
  String get winner => '승자';

  @override
  String get standing => '순위';

  @override
  String get createANewTournament => '새 토너먼트 생성';

  @override
  String get tournamentCalendar => '토너먼트 달력';

  @override
  String get conditionOfEntry => '참가조건:';

  @override
  String get advancedSettings => '고급 설정';

  @override
  String get safeTournamentName => '토너먼트 이름은 무난한 것으로 정해주십시오.';

  @override
  String get inappropriateNameWarning => '조금이라도 부적절한 이름일 경우에는 계정이 정지될 수도 있습니다.';

  @override
  String get emptyTournamentAnimalName => 'Leave empty to name the tournament after a random animal.';

  @override
  String get makePrivateTournament => '토너먼트를 비공개로 바꾸고, 비밀번호가 있어야만 들어갈 수 있습니다.';

  @override
  String get join => '참가하기';

  @override
  String get askToJoin => 'Ask to join';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get pause => 'Pause';

  @override
  String get denied => 'Denied';

  @override
  String get withdraw => '중단';

  @override
  String get points => '포인트';

  @override
  String get wins => '승리';

  @override
  String get losses => '패배';

  @override
  String get tournamentPairingsAreNowClosed => '토너먼트 매칭이 종료되었습니다.';

  @override
  String standByX(String param) {
    return '$param 님, 현재 매칭중입니다. 준비하십시오!';
  }

  @override
  String get waitingForPlayersToPair => 'Waiting for more players to start pairing...';

  @override
  String get youArePlaying => '참가중!';

  @override
  String get winRate => '승률';

  @override
  String get berserkRate => '버서크율';

  @override
  String get performance => '승점';

  @override
  String get tournamentComplete => '대회 종료';

  @override
  String get movesPlayed => '말 이동 횟수';

  @override
  String xWins(String param) {
    return '$param wins';
  }

  @override
  String get draws => '무승부';

  @override
  String get averageOpponent => '상대의 평균 승점';

  @override
  String get boardEditor => '보드 편집기';

  @override
  String get editorDescription => 'Load shogi positions or create your own shogi position on a shogi board editor';

  @override
  String get handicaps => 'Handicaps';

  @override
  String get handicap => 'Handicap';

  @override
  String get startPosition => '원래대로';

  @override
  String get clearBoard => '보드 지우기';

  @override
  String fillXHand(String param) {
    return 'Fill hand of $param';
  }

  @override
  String get isPrivate => '비공개';

  @override
  String reportXToModerators(String param) {
    return '$param 신고';
  }

  @override
  String gameCompletionRate(String param) {
    return '끝까지 플레이한 게임: $param';
  }

  @override
  String get profile => '프로필';

  @override
  String get editProfile => '프로필 수정';

  @override
  String get firstName => '이름';

  @override
  String get lastName => '성';

  @override
  String get biography => '소개';

  @override
  String get country => '국가';

  @override
  String get socialMediaLinks => '소셜 미디어 링크';

  @override
  String get watchLishogiTV => 'Watch Lishogi TV';

  @override
  String get watchLishogiTVDescription => 'Sit back, relax, and watch the best Lishogi players compete on Lishogi TV';

  @override
  String get previouslyOnLishogiTV => 'Previously on Lishogi TV';

  @override
  String get onlinePlayers => '접속한 플레이어';

  @override
  String get onlineBots => 'Online bots';

  @override
  String get activePlayers => '활동적인 플레이어';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '조심하세요, 레이팅 게임이며 시간 제한이 없습니다!';

  @override
  String get goodMove => '괜찮은 수입니다.';

  @override
  String get brilliantMove => 'Brilliant move';

  @override
  String get bestMove => '좋은 수입니다!';

  @override
  String get success => '성공!';

  @override
  String get thankYou => '감사합니다!';

  @override
  String fromGameLink(String param) {
    return '게임 $param에서';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => '수를 둔 다음에 자동으로 다음 게임에 이동';

  @override
  String get autoSwitch => '자동 전환';

  @override
  String get puzzles => '퍼즐';

  @override
  String get reportPuzzle => 'Report puzzle';

  @override
  String get reportPuzzleReason => 'Why should the puzzle be removed?';

  @override
  String get tournamentWinners => '토너먼트 승리자';

  @override
  String get name => '팀 이름';

  @override
  String get description => '설명';

  @override
  String get no => '아니오';

  @override
  String get yes => '예';

  @override
  String get help => '힌트:';

  @override
  String get createANewTopic => '새 토픽';

  @override
  String get yourTeamBoards => 'Your team boards';

  @override
  String get topics => '토픽';

  @override
  String get posts => '글';

  @override
  String get lastPost => '최근 글';

  @override
  String get replies => '답글';

  @override
  String get replyToThisTopic => '답글 달기';

  @override
  String get reply => '전송';

  @override
  String get message => '내용';

  @override
  String xIsTyping(String param) {
    return '$param is typing...';
  }

  @override
  String get loadMore => 'Load more';

  @override
  String get thisConversationIsBlocked => 'This conversation is blocked.';

  @override
  String xDoesNotAcceptNewMessages(String param) {
    return '$param doesn\'t accept new messages.';
  }

  @override
  String get messageTooLong => 'The message is too long.';

  @override
  String get messageNotSent => 'Your message was not sent.';

  @override
  String get tooManyMessagesNotSent => 'You are sending too many messages. Your message was not sent.';

  @override
  String get createTheTopic => '새 토픽 생성';

  @override
  String get reportAUser => '사용자 신고';

  @override
  String get user => '신고할 사용자 이름';

  @override
  String get reason => '이유';

  @override
  String get whatIsIheMatter => '무엇이 문제인가요?';

  @override
  String get cheat => '부정행위';

  @override
  String get insult => '모욕';

  @override
  String get troll => '분란 조장';

  @override
  String get other => '기타';

  @override
  String get reportDescriptionHelp => '게임 URL 주소를 붙여넣으시고 해당 사용자가 무엇을 잘못했는지 설명해 주세요.';

  @override
  String get error_provideOneCheatedGameLink => '부정행위가 존재하는 게임의 링크를 적어도 하나는 적어주세요.';

  @override
  String by(String param) {
    return '작성: $param';
  }

  @override
  String get thisTopicIsNowClosed => '이 토픽은 닫혔습니다.';

  @override
  String get notes => '노트';

  @override
  String get typePrivateNotesHere => '여기에 비밀 노트를 쓰세요';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Write a private note about this user';

  @override
  String get noNoteYet => 'No note yet';

  @override
  String get invalidUsernameOrPassword => '사용자 이름이나 비밀번호가 잘못되었습니다.';

  @override
  String get incorrectPassword => '잘못된 비밀번호입니다.';

  @override
  String get invalidAuthenticationCode => '무효한 인증코드';

  @override
  String get emailMeALink => '메일로 링크를 보내주세요';

  @override
  String get currentPassword => '현재 비밀번호';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get newPasswordAgain => '새 비밀번호 확인';

  @override
  String get clockInitialTime => '기본 시간';

  @override
  String get clockIncrement => '한 수당 증가하는 시간';

  @override
  String get clockByoyomi => 'Clock byoyomi';

  @override
  String get privacy => '보안';

  @override
  String get letOtherPlayersFollowYou => '다른 사람이 팔로우할 수 있게 함';

  @override
  String get letOtherPlayersChallengeYou => '다른 사람이 나에게 도전할 수 있게 함';

  @override
  String get letOtherPlayersInviteYouToStudy => '다른 플레이어들이 나를 학습에 초대할 수 있음';

  @override
  String get sound => '소리';

  @override
  String get none => '없음';

  @override
  String get fast => '빠르게';

  @override
  String get normal => '보통';

  @override
  String get slow => '느리게';

  @override
  String get compact => 'Compact';

  @override
  String get insideTheBoard => '보드 안쪽에';

  @override
  String get outsideTheBoard => '보드 바깥쪽에';

  @override
  String get edgeOfTheBoard => 'Edge of the board';

  @override
  String get onSlowGames => '느린 게임에서만';

  @override
  String get always => '항상';

  @override
  String get never => '안 함';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1가 $param2에 참가했습니다.';
  }

  @override
  String get victory => '승리';

  @override
  String get youWon => 'You won';

  @override
  String get defeat => '패배';

  @override
  String get youLost => 'You lost';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1: $param2 / $param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1: $param2 / $param3';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1: $param2 / $param3';
  }

  @override
  String get timeline => '타임라인';

  @override
  String get starting => '시작합니다:';

  @override
  String get ending => 'Ending:';

  @override
  String get allInformationIsPublicAndOptional => '모든 정보는 공개되며 선택 사항입니다.';

  @override
  String get biographyDescription => 'Talk about yourself, your interests, what you like in shogi, your favourite openings, players, ...';

  @override
  String get listBlockedPlayers => '이 플레이어를 차단';

  @override
  String get human => '인간';

  @override
  String get bots => 'Bots';

  @override
  String get computer => '인공지능';

  @override
  String get side => '진영';

  @override
  String get clock => '시간 제한';

  @override
  String get opponent => '상대';

  @override
  String get learnMenu => '배우기';

  @override
  String get studyMenu => '연구';

  @override
  String get community => '커뮤니티';

  @override
  String get tools => '도구';

  @override
  String get increment => '시간 증가';

  @override
  String get byoyomi => 'Byoyomi';

  @override
  String get periods => 'Periods';

  @override
  String get error_required => '필수 기입 사항입니다.';

  @override
  String get error_email => '이메일 주소가 유효하지 않습니다.';

  @override
  String get error_email_acceptable => '이 이메일 주소는 받을 수 없습니다.';

  @override
  String get error_email_unique => '이미 사용 중인 이메일 주소입니다.';

  @override
  String get error_email_different => '이미 등록된 이메일 주소입니다.';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return '레이팅이 ± $param 이하일 경우';
  }

  @override
  String get onlyFriends => '친구만';

  @override
  String get menu => '메뉴';

  @override
  String tpTimeSpentPlaying(String param) {
    return '플레이한 시간 : $param';
  }

  @override
  String get watchGames => '관람';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Lishogi TV에 나온 시간 : $param';
  }

  @override
  String get watch => '중계';

  @override
  String get streamersMenu => '스트리머';

  @override
  String get webmasters => '웹마스터';

  @override
  String aboutX(String param) {
    return '$param에 대해';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 is a free ($param2), libre, no-ads, open source shogi server.';
  }

  @override
  String get really => '정말입니다!';

  @override
  String get contribute => '기여하기';

  @override
  String get termsOfService => '이용 약관';

  @override
  String get sourceCode => '소스 코드';

  @override
  String get simultaneousExhibitions => '동시대국';

  @override
  String xSimul(String param) {
    return '$param simul';
  }

  @override
  String get simulComplete => 'Simul complete';

  @override
  String get backToSimul => 'Back to simul';

  @override
  String get host => '호스트';

  @override
  String hostColorX(String param) {
    return '호스트의 색: $param';
  }

  @override
  String get createdSimuls => '새롭게 생성된 동시대국';

  @override
  String get hostANewSimul => '새 동시대국을 생성하기';

  @override
  String get yourPendingSimuls => 'Your pending simuls';

  @override
  String get noSimulFound => '동시대국을 찾을 수 없습니다';

  @override
  String get noSimulExplanation => '존재하지 않는 동시대국입니다.';

  @override
  String get returnToSimulHomepage => '동시대국 홈으로 돌아가기';

  @override
  String get aboutSimul => '동시대국에서는 1인의 플레이어가 여러 플레이어와 대국을 벌입니다.';

  @override
  String get aboutSimulImage => '50명의 상대 중, 피셔는 47국을 승리하였고, 2국은 무승부였으며 1국만을 패배하였습니다.';

  @override
  String get aboutSimulRealLife => '이 동시대국의 개념은 실제 동시대국과 동일합니다. 실제로 1인 플레이어는 테이블을 넘기며 한 수씩 둡니다.';

  @override
  String get aboutSimulRules => '동시대국이 시작되면 모든 플레이어가 호스트와 게임을 합니다. 동시대국은 모든 플레이어와 게임이 끝나면 종료됩니다.';

  @override
  String get aboutSimulSettings => '동시대국은 캐주얼 전입니다. 재대결, 무르기, 시간추가를 할 수 없습니다.';

  @override
  String get whenCreateSimul => '동시대국을 생성하면 한 번에 여러 명의 플레이어와 게임하게 됩니다.';

  @override
  String get simulVariantsHint => '복수의 게임방식을 선택할 경우, 상대방 측에서 게임 방식을 선택하게 됩니다.';

  @override
  String get simulClockHint => '피셔 방식 제한시간 설정: 여러 명의 사람들과 둔다면 더 많은 시간이 필요할 것입니다.';

  @override
  String get simulAddExtraTime => '동시대국을 위하여 당신에게만 여분의 시간을 더할 수 있습니다.';

  @override
  String get simulHostExtraTime => '호스트 연장 시간';

  @override
  String get numberOfByoyomiPeriods => 'Number of byoyomi periods';

  @override
  String get hostColorForEachGame => 'Host colour for each game';

  @override
  String get onlyMembersOfTeam => 'Only members of team';

  @override
  String get noRestriction => 'No Restriction';

  @override
  String get estimatedStart => 'Estimated start time';

  @override
  String get simulDescription => 'Simul description';

  @override
  String get anythingTellParticipants => 'Anything you want to tell the participants?';

  @override
  String get lishogiTournaments => 'Lishogi tournaments';

  @override
  String get tournamentShields => 'Tournament shields';

  @override
  String get averageCentipawnLoss => '평균 CP(centipawn) 손실';

  @override
  String get keyboardShortcuts => '키보드 단축키';

  @override
  String get keyMoveBackwardOrForward => '뒤로/앞으로 가기';

  @override
  String get keyGoToStartOrEnd => '처음/끝으로 가기';

  @override
  String get keyShowOrHideComments => '댓글 표시/숨기기';

  @override
  String get keyEnterOrExitVariation => '변수 입력/취소';

  @override
  String get newTournament => '새로운 토너먼트';

  @override
  String get tournamentHomeTitle => 'Shogi tournaments featuring various time controls and variants';

  @override
  String get tournamentHomeDescription => 'Play fast-paced shogi tournaments! Join an official scheduled tournament, or create your own. Bullet, Blitz, Classical and more options available for endless shogi fun.';

  @override
  String get tournamentNotFound => '토너먼트를 찾을 수 없습니다';

  @override
  String get tournamentDoesNotExist => '존재하지 않는 토너먼트입니다.';

  @override
  String get tournamentMayHaveBeenCanceled => '모든 플레이어가 퇴장하여 취소된 게임일 수 있습니다.';

  @override
  String get returnToTournamentsHomepage => '토너먼트 홈으로 돌아가기';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return 'Monthly $param rating distribution';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return '당신의 $param1 레이팅은 $param2입니다.';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return '당신은 $param1의 $param2 플레이어보다 더 뛰어납니다.';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1는 $param2의 $param3 플레이어보다 더 뛰어납니다.';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return '아직 확정된 $param 레이팅을 갖지 않으셨습니다.';
  }

  @override
  String get yourRating => '당신의 레이팅';

  @override
  String get cumulative => '누적 유저 비율';

  @override
  String get glicko2Rating => 'Glicko-2 레이팅';

  @override
  String get checkYourEmail => '메일을 확인해 주세요.';

  @override
  String get weHaveSentYouAnEmailClickTheLink => '메일을 보냈습니다. 메일에서 링크를 클릭해서 계정을 활성화해 주세요.';

  @override
  String get ifYourEmailMatchesWeHaveSentYouALink => 'If your email address matches an eligible account, we\'ve sent you an email with a link.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => '메일을 확인할 수 없다면, 스팸 메일함이나 다른 폴더에 메일이 있지 않은지 확인해 주세요.';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '이곳에 등록하면 당신은 이곳의 $param 약관에 동의하시는 것입니다.';
  }

  @override
  String get networkLagBetweenYouAndLishogi => 'Network lag between you and Lishogi';

  @override
  String get timeToProcessAMoveOnLishogiServer => 'Time to process a move on Lishogi\'s server';

  @override
  String get downloadImported => '불러온 기보 다운로드';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '마우스 스크롤을 돌림으로써 수를 진행할 수 있습니다.';

  @override
  String get analysisShapesHowTo => 'Shift + 왼쪽/오른쪽 클릭으로 원이나 화살표를 보드 상에 그릴 수 있습니다.';

  @override
  String get letOtherPlayersMessageYou => '다른 사람들이 당신에게 메시지를 보낼 수 있도록 합니다.';

  @override
  String get shareYourInsightsData => 'Share your shogi insights data';

  @override
  String get kidMode => '어린이 모드';

  @override
  String get kidModeExplanation => '안전을 위해 그런것입니다. 아이 모드에서는 모든 통신이 비활성화됩니다. 당신의 아이들이나 학생들을 다른 인터넷 사용자들에서 보호하게 이 모드를 키십시오.';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return 'In kid mode, the Lishogi logo gets a $param icon, so you know your kids are safe.';
  }

  @override
  String get enableKidMode => '아이 모드 활성화하기';

  @override
  String get disableKidMode => '아이 모드 비활성화하기';

  @override
  String get security => '보안';

  @override
  String alternativelyYouCanX(String param) {
    return '$param를 하셔도 됩니다.';
  }

  @override
  String get revokeAllSessions => '모든 세션 비활성화';

  @override
  String get features => 'Features';

  @override
  String get builtForTheLoveOfShogiNotMoney => 'Built for the love of shogi, not money';

  @override
  String get everybodyGetsAllFeaturesForFree => '모두가 모든 기능을 무료로 이용할 수 있습니다';

  @override
  String get correspondenceShogi => 'Correspondence shogi';

  @override
  String get viewTheSolution => '해답 보기';

  @override
  String xHostsY(String param1, String param2) {
    return '$param2가 $param1를 시작했습니다.';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param2가 $param1에 참여했습니다.';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1(이)가 $param2를 좋아합니다.';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return '$param1 님이 연구 $param2 (을) 를 만들었습니다.';
  }

  @override
  String get lobby => '로비';

  @override
  String get presets => 'Presets';

  @override
  String get anonymous => '익명 플레이어';

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String yourScore(String param) {
    return '당신의 점수는 $param입니다.';
  }

  @override
  String get language => '언어';

  @override
  String get background => '배경';

  @override
  String get light => '밝게';

  @override
  String get dark => '어둡게';

  @override
  String get systemBackground => 'System';

  @override
  String get transparent => '투명하게';

  @override
  String get customTheme => 'Custom theme';

  @override
  String get backgroundImageUrl => '배경 이미지 URL:';

  @override
  String get backgroundColor => 'Background colour:';

  @override
  String get gridColor => 'Grid colour:';

  @override
  String get gridWidth => 'Grid width:';

  @override
  String get board => 'Board';

  @override
  String get grid => 'Grid';

  @override
  String get gridSlim => 'Slim';

  @override
  String get gridThick => 'Thick';

  @override
  String get gridVeryThick => 'Very thick';

  @override
  String get hands => 'Hands';

  @override
  String get boardTheme => '보드 테마';

  @override
  String get pieceSet => '기물 세트';

  @override
  String get embedInYourWebsite => '웹사이트에 공유하기';

  @override
  String get usernameAlreadyUsed => '이미 사용중인 사용자 이름입니다. 다른 이름을 사용해주세요.';

  @override
  String get usernamePrefixInvalid => '유저 이름의 첫 글자는 알파벳이어야 합니다.';

  @override
  String get usernameSuffixInvalid => '유저 이름의 끝 글자는 알파벳이나 숫자여야 합니다.';

  @override
  String get usernameCharsInvalid => '유저 이름에는 알파벳, 숫자, 언더스코어 ( _ ), 하이픈 ( - ) 만을 사용할 수 있습니다.';

  @override
  String get usernameUnacceptable => '사용자 이름을 사용할 수 없습니다.';

  @override
  String get directlySupportLishogi => 'Directly support Lishogi';

  @override
  String get shogiBasics => 'Shogi basics';

  @override
  String get coaches => '코치';

  @override
  String get invalidNotation => 'Invalid notation';

  @override
  String get invalidSfen => 'Invalid SFEN';

  @override
  String error_minLength(String param) {
    return '최소 길이는 $param입니다.';
  }

  @override
  String error_maxLength(String param) {
    return '최대 길이는 $param입니다.';
  }

  @override
  String error_min(String param) {
    return '크기가 최소 $param이여야합니다.';
  }

  @override
  String error_max(String param) {
    return '크기가 최대 $param이여야합니다.';
  }

  @override
  String get error_unknown => '오류';

  @override
  String get custom => '사용자 지정';

  @override
  String get notifications => '알림';

  @override
  String get challenges => '도전';

  @override
  String perfRatingX(String param) {
    return '레이팅: $param';
  }

  @override
  String get practiceWithComputer => '컴퓨터와 연습하기';

  @override
  String anotherWasX(String param) {
    return '다른 수는 $param';
  }

  @override
  String bestWasX(String param) {
    return '최선의 수는 $param';
  }

  @override
  String get youBrowsedAway => '중간에 그만두셨습니다';

  @override
  String get resumePractice => '연습을 계속하기';

  @override
  String get theGameIsADraw => '무승부 게임입니다.';

  @override
  String get computerThinking => '컴퓨터 생각 중…';

  @override
  String get seeBestMove => '최상의 수 보기';

  @override
  String get hideBestMove => '최상의 수 숨기기';

  @override
  String get getAHint => '힌트 보기';

  @override
  String get evaluatingYourMove => '이동하신 수를 평가 중입니다…';

  @override
  String xWinsGame(String param) {
    return '$param wins';
  }

  @override
  String get learnFromYourMistakes => '실수에서 배우기';

  @override
  String get learnFromThisMistake => '이 실수에서 배우기';

  @override
  String get skipThisMove => '이 수 넘기기';

  @override
  String get next => '다음으로';

  @override
  String get prev => 'Previous';

  @override
  String xWasPlayed(String param) {
    return '$param 이 두어짐';
  }

  @override
  String findBetterMoveForX(String param) {
    return 'Find a better move for $param';
  }

  @override
  String get resumeLearning => '학습 계속하기';

  @override
  String get youCanDoBetter => '더 잘할 수 있어요';

  @override
  String tryAnotherMoveForX(String param) {
    return 'Try another move for $param';
  }

  @override
  String get solution => '해답';

  @override
  String get waitingForAnalysis => '분석을 기다리는 중';

  @override
  String noMistakesFoundForX(String param) {
    return 'No mistakes found for $param';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return 'Done reviewing $param mistakes';
  }

  @override
  String get doItAgain => '다시 하시길 바랍니다';

  @override
  String reviewXMistakes(String param) {
    return 'Review $param mistakes';
  }

  @override
  String get advantage => '이득';

  @override
  String get registerToSendChallenges => '시합을 공유하려면 가입하십시오';

  @override
  String youCannotChallengeX(String param) {
    return '$param와는 대국할 수 없습니다.';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param님이 대국을 수락하지 않았습니다.';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return '당신의 레이팅 등급인 $param1과 상대의 레이팅 등급인 $param2과의 격차가 너무 큽니다.';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return '$param 가 아직 레이팅이 확정되지 않아서 도전하실 수 었습니다';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param님은 친구인 상대만 대국 요청을 수락합니다.';
  }

  @override
  String get conditionalPremoves => '수 예측';

  @override
  String get addCurrentVariation => '현재의 변화를 추가';

  @override
  String get playVariationToCreateConditionalPremoves => '기물을 움직여 조건적인 수를 만들기';

  @override
  String get noConditionalPremoves => '조건적인 수가 없습니다';

  @override
  String playX(String param) {
    return '$param 를 둠';
  }

  @override
  String get sorry => '죄송합니다 :(';

  @override
  String get weHadToTimeYouOutForAWhile => '짧은 시간동안 정지를 받으셨습니다.';

  @override
  String timeoutExpires(String param) {
    return '타임아웃은 $param 후에 후에 만료됩니다.';
  }

  @override
  String get why => '왜 그런가요?';

  @override
  String get pleasantShogiExperience => 'We aim to provide a pleasant shogi experience for everyone.';

  @override
  String get goodPractice => '그러기 위해서는, 우리는 모든 플레이어가 좋은 관행을 따르도록 보장해야 합니다.';

  @override
  String get potentialProblem => '잠재적인 문제가 감지되었을 때는, 우리는 이 메시지를 표시합니다.';

  @override
  String get howToAvoidThis => '이것을 어떻게 피할 수 있나요?';

  @override
  String get playEveryGame => '시작한 모든 게임을 플레이하세요.';

  @override
  String get tryToWin => '당신이 플레이하는 모든 게임에서 이기도록 (아니면 적어도 비기도록) 노력하세요.';

  @override
  String get resignLostGames => '패배한 게임에서는 기권하세요(시간이 흐르게 두지 마세요).';

  @override
  String get temporaryInconvenience => '일시적인 불편에 사과드리며,';

  @override
  String get wishYouGreatGames => 'lishogi.org에서 좋은 게임 즐기시기 바랍니다.';

  @override
  String get thankYouForReading => '읽어 주셔서 감사합니다!';

  @override
  String get lifetimeScore => '통산 전적';

  @override
  String get currentMatchScore => '현재 경기 점수';

  @override
  String get agreementAssistance => 'I agree that I will at no time receive assistance during my games (from a shogi computer, book, database or another person).';

  @override
  String get agreementNice => '나는 항상 다른 플레이어들을 존중하겠습니다.';

  @override
  String get agreementAccount => '나는 다중 계정을 만들지 않겠습니다.';

  @override
  String get agreementPolicy => '나는 모든 Lishogi 정책을 따르겠습니다.';

  @override
  String agreeWithX(String param) {
    return 'I agree with: $param';
  }

  @override
  String get searchOrStartNewDiscussion => '대화 찾기 또는 새 대화 시작하기';

  @override
  String get edit => '편집';

  @override
  String get veryFastShogi => 'Very fast shogi';

  @override
  String get fastShogi => 'Fast shogi';

  @override
  String get puzzleDesc => 'Shogi tactics trainer';

  @override
  String get important => '중요!';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return '$param1에 원하시는 답변이 있을 수 있습니다.';
  }

  @override
  String get inTheFAQ => 'F.A.Q';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '$param1에서 엔진 사용이나 부적절한 행동을 신고하십시오.';
  }

  @override
  String get useTheReportForm => '사용자 신고';

  @override
  String toRequestSupport(String param1) {
    return '$param1에서 리체스에 문의하실 수 있습니다.';
  }

  @override
  String get tryTheContactPage => '연락처';

  @override
  String get thisTopicIsArchived => '이 주제는 보존되어서 댓글을 남기실 수 없습니다.';

  @override
  String joinTheTeamXToPost(String param1) {
    return '이 포럼에 글을 올리시려면 $param1에 가입하셔야 합니다.';
  }

  @override
  String teamNamedX(String param1) {
    return '팀 $param1';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '이 포럼에 글을 올리시기에는 게임 수가 부족합니다.';

  @override
  String get subscribe => '구독';

  @override
  String get unsubscribe => '구독 취소';

  @override
  String get notationSystem => 'Notation';

  @override
  String get invadingPieces => 'Invading pieces';

  @override
  String get enteringKing => 'Entering king';

  @override
  String get totalImpasseValue => 'Total value';

  @override
  String get postGameStudy => 'Post-game study';

  @override
  String get postGameStudies => 'Post-game studies';

  @override
  String get postGameStudyExplanation => 'Post-game studies are listed in their own category and allow directly offering rematch or seeking a new game.';

  @override
  String get postGameStudiesOfGame => 'Post-game studies of this game';

  @override
  String get studyWithOpponent => 'Study with opponent';

  @override
  String get studyOfPlayers => 'Study of players';

  @override
  String get studyWith => 'Study with:';

  @override
  String get optional => 'Optional';

  @override
  String get standardStudy => 'Standard study';

  @override
  String welcomeToX(String param) {
    return 'Welcome to $param!';
  }

  @override
  String get hangOn => 'Hang on!';

  @override
  String gameInProgressWithX(String param) {
    return 'You have a game in progress with $param.';
  }

  @override
  String get or => 'or';

  @override
  String get gameInProgressDescription => 'You can\'t start a new game until this one is finished.';

  @override
  String get challengeDeclined => 'Challenge declined';

  @override
  String get challengeAccepted => 'Challenge accepted';

  @override
  String get challengeCanceled => 'Challenge canceled';

  @override
  String get challengeCorrespondenceDescription => 'Correspondence challenges stay active, even when you leave this page.';

  @override
  String get openChallenge => 'Open challenge';

  @override
  String get challengeDescription => 'Join the challenge or watch the game';

  @override
  String challengeFromX(String param) {
    return 'Challenge from $param';
  }

  @override
  String xChallengesY(String param1, String param2) {
    return '$param1 challenges $param2';
  }

  @override
  String pressXtoFocus(String param) {
    return 'Press $param to focus';
  }

  @override
  String pressXtoSubmit(String param) {
    return 'Press $param to submit';
  }

  @override
  String get clickGame => 'Click to replay, analyse, and discuss the game!';

  @override
  String get analyse => 'Analyse';

  @override
  String get back => 'Back';

  @override
  String get preview => 'Preview';

  @override
  String get variantNotSupported => 'Variant not supported';

  @override
  String get readyToPlay => 'Ready to play';

  @override
  String get generalShogiDiscussionForum => 'General Shogi Discussion';

  @override
  String get gameAnalysisForum => 'Game Analysis';

  @override
  String get lishogiFeedbackForum => 'Lishogi Feedback';

  @override
  String get offTopicDiscussionForum => 'Off-Topic Discussion';

  @override
  String get kickPlayer => 'Kick player';

  @override
  String get managePlayers => 'Manage players';

  @override
  String get notReversible => 'Not reversible';

  @override
  String get shareMainlineUrl => 'Share mainline URL';

  @override
  String get tourCreated => 'Created';

  @override
  String get tourRecent => 'Recently played';

  @override
  String get tourFormat => 'Format';

  @override
  String get tourUpcoming => 'Upcoming';

  @override
  String get bestResults => 'Best results';

  @override
  String get stats => 'Stats';

  @override
  String get dateStartedNewest => 'Date started (newest)';

  @override
  String get timeAlmostUp => 'Time is almost up!';

  @override
  String gameAgainstX(String param) {
    return 'Game vs $param';
  }

  @override
  String get pageReload => 'Page needs to be reloaded';

  @override
  String get acceptPlayersStartSimul => 'Once you\'ve accepted two or more players, you can start the simul.';

  @override
  String get acceptRandomCandidate => 'Accept random candidate';

  @override
  String get simulIsFull => 'Full';

  @override
  String get exploreSiteAndHaveFun => 'Explore the site and have fun :)';

  @override
  String get hakoiriMusumeExplanation => 'Help the king escape through the bottom opening of the board by sliding the pieces.';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String xJoinedTheGame(String param) {
    return '$param joined the game';
  }

  @override
  String get connectingToTheGame => 'Connecting to the game';

  @override
  String bestMoveWasX(String param) {
    return 'Best move was $param';
  }

  @override
  String get mateCreatedDescription => 'Checkmate is now unavoidable';

  @override
  String get mateDelayedDescription => 'Not the best checkmate sequence';

  @override
  String get mateLostDescription => 'Lost forced checkmate sequence';

  @override
  String get dotSymbol => '.';

  @override
  String get colonSymbol => ':';

  @override
  String get tournamentCandidates => 'Tournament candidates';

  @override
  String get kickedAndDeniedPlayers => 'Kicked and denied players';

  @override
  String get noPlayersJoinedYet => 'No players joined yet';

  @override
  String get tourClosed => 'Closed';

  @override
  String get proMode => 'Professional mode';

  @override
  String get proModeDescription => 'Illegal moves result in a loss, premoves are disabled, checks are not highlighted and only certain piece sets are allowed';

  @override
  String get icon => 'Icon';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get ranks => 'Ranks';

  @override
  String get youRankedUp => 'You ranked up!';

  @override
  String get ranksAfterStable => 'Ranks are awarded only after stable rating is reached.';

  @override
  String get oneUrlPerLine => 'One URL per line.';

  @override
  String get translate => 'Translate';

  @override
  String get translationUnavailable => 'Translation unavailable';

  @override
  String get newPlayerIntro => 'Welcome to lishogi. If you\'re new here, this quick overview will help you get started and discover what the site offers.';

  @override
  String get newPlayerRegisterCta => 'Create an account to unlock all features';

  @override
  String get newPlayerPreferences => 'Customize the look and feel of the site - piece sets, boards, notation, sounds and more.';

  @override
  String get newPlayerLearn => 'Learn how each piece moves, understand the basic rules, and practice with guided lessons.';

  @override
  String get newPlayerPlayPeople => 'Play rated or casual games against other players, or challenge your friends.';

  @override
  String get newPlayerPlayAi => 'Practice against the computer and choose a difficulty that matches your level.';

  @override
  String get newPlayerTournaments => 'Play in shogi tournaments against other players or organize your own tournaments.';

  @override
  String get newPlayerPuzzles => 'Improve your skills by solving shogi puzzles.';

  @override
  String get newPlayerStudies => 'Studies and lessons created by the community - or create and share your own.';

  @override
  String get allLanguages => 'All languages';

  @override
  String get begForDonations => 'Everything on Lishogi is free for everyone forever. If you can, please consider donating to help the project.';

  @override
  String get chooseFileOrDrag => 'Choose a file or drag it here';

  @override
  String get profilePicture => 'Picture';

  @override
  String get documentation => 'Documentation';

  @override
  String get lishogiUsername => 'Lishogi username';

  @override
  String get nothingHere => 'Nothing here, yet.';

  @override
  String mentionedYouInX(String param) {
    return 'mentioned you in « $param ».';
  }

  @override
  String xMentionedYouInY(String param1, String param2) {
    return '$param1 mentioned you in « $param2 ».';
  }

  @override
  String invitedYouToX(String param) {
    return 'invited you to « $param ».';
  }

  @override
  String xInvitedYouToY(String param1, String param2) {
    return '$param1 invited you to « $param2 ».';
  }

  @override
  String get youAreNowPartOfTeam => 'You are now part of the team.';

  @override
  String youHaveJoinedTeamX(String param) {
    return 'You have joined « $param ».';
  }

  @override
  String get tournamentComingUp => 'Tournament you signed up for is coming up';

  @override
  String get doNotForget => 'Do not forget!';

  @override
  String adjournedGameWithX(String param) {
    return 'Adjourned game with $param';
  }

  @override
  String get lostAgainstCheater => 'You lost to a cheater';

  @override
  String refundXPointsPerfY(String param1, String param2) {
    return 'Refund: $param1 $param2 rating points.';
  }

  @override
  String get noNotifications => 'No notifications.';

  @override
  String get browserNoNotificationPopups => 'Browser does not support notification popups';

  @override
  String get notificationPopupsDisabled => 'Notification popups disabled by browser setting';

  @override
  String get failedToLoadNotifications => 'Failed to load notifications';

  @override
  String get failedToClearNotifications => 'Failed to clear notifications';

  @override
  String get failedToLoadChallenges => 'Failed to load challenges';

  @override
  String get failedToDeclineChallenge => 'Failed to decline the challenge';

  @override
  String get failedToCancelChallenge => 'Failed to cancel the challenge';

  @override
  String get failedToUpdateSubscription => 'Failed to update the subscription';

  @override
  String get failedToSaveCategories => 'Failed to save categories';

  @override
  String get imageStillUploading => 'The image is still uploading, please wait before saving.';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get orInviteLishogiUser => 'Or invite a Lishogi user';

  @override
  String get website => 'Website';

  @override
  String get dragToResize => 'Drag to resize';

  @override
  String get noPlayerFound => 'No player found';

  @override
  String get failure => 'Failure';

  @override
  String get counters => 'Counters';

  @override
  String get highlights => 'Highlights';

  @override
  String get aboutHeading => 'About';

  @override
  String get navigation => 'Navigation';

  @override
  String get enableBlindMode => 'Accessibility: Enable blind mode';

  @override
  String get disableBlindMode => 'Accessibility: Disable blind mode';

  @override
  String get reportSpamOrOffensiveLanguage => 'Report spam or offensive language';

  @override
  String get userNotFound => 'User not found';

  @override
  String get poorConnection => 'Poor connection';

  @override
  String get decentConnection => 'Decent connection';

  @override
  String get goodConnection => 'Good connection';

  @override
  String get excellentConnection => 'Excellent connection';

  @override
  String xChampion(String param) {
    return '$param Champion!';
  }

  @override
  String xTopTwo(String param) {
    return '$param Top 2!';
  }

  @override
  String xTopThree(String param) {
    return '$param Top 3 player!';
  }

  @override
  String xTopTen(String param) {
    return '$param Top 10 player!';
  }

  @override
  String congratulationsRatingThreshold(String param) {
    return 'Congratulations for breaking the $param rating threshold!';
  }

  @override
  String get titleVerificationReason => 'To ensure honest players aren\'t falsely accused of cheating, we request titled players to identify themselves. You can confirm your title and decide to remain anonymous. We will not reveal your identity.';

  @override
  String titleVerificationContact(String param) {
    return 'Please contact us by email at $param. You can also contact a moderator on lishogi.org.';
  }

  @override
  String get gotItThanks => 'Got it, thanks!';

  @override
  String get noOfficialTitle => 'I don\'t have an official title';

  @override
  String get closedAccount => 'CLOSED';

  @override
  String get emailUsage => 'We will only use it for your account, such as signup confirmation, login links and password reset.';

  @override
  String get magicLinkExplanation => 'We will send you an email containing a link to log you in.';

  @override
  String almostThereX(String param1, String param2) {
    return 'Almost there, $param1! Now check your email ($param2) for signup confirmation.';
  }

  @override
  String get clickHereForHelp => 'Click here for help';

  @override
  String get torExitNode => 'Tor exit node';

  @override
  String get oops => 'Oops';

  @override
  String get torCannotSignup => 'Sorry, you can\'t sign up to Lishogi through Tor!';

  @override
  String get torPlayAnonymously => 'You can play, train and use almost all Lishogi features as an anonymous user.';

  @override
  String get notReceivingIt => 'Not receiving it?';

  @override
  String get makeSureEmailIsCorrect => 'Make sure your email address is correct:';

  @override
  String get changeIt => 'Change it';

  @override
  String get waitUpToFiveMinutes => 'Wait up to 5 minutes.';

  @override
  String get emailMayTakeAWhile => 'Depending on your email provider, it can take a while to arrive.';

  @override
  String get stillNotGettingIt => 'Still not getting it?';

  @override
  String get didYouMakeSureEmailIsCorrect => 'Did you make sure your email address is correct?';

  @override
  String get didYouWaitFiveMinutes => 'Did you wait 5 minutes?';

  @override
  String ifSoX(String param) {
    return 'If so, $param.';
  }

  @override
  String get proceedToHelpPage => 'proceed to this page to solve the issue';

  @override
  String get mustAgreeToPolicies => 'You must agree to the Lishogi policies listed below:';

  @override
  String get newPasswordsDontMatch => 'The new passwords don\'t match';

  @override
  String get signupFailed => 'Sign up failed. Please try again.';

  @override
  String get waitFewSecondsAndTryAgain => 'Please wait a few seconds and try again.';

  @override
  String get formExpired => 'This form has expired. Please try again.';

  @override
  String get linkInvalidOrExpired => 'This link is invalid or has expired. Please request a new one.';

  @override
  String get linkInvalidOrOtherAccount => 'This link is no longer valid, or is for a different account.';

  @override
  String get usernameAlreadyChanged => 'You have already changed your username';

  @override
  String get pleaseWaitBeforeTryingAgain => 'Please wait some time before trying again.';

  @override
  String errorOccurredX(String param) {
    return 'Error occurred - $param';
  }

  @override
  String get reopenYourAccount => 'Reopen your account';

  @override
  String get reopenAccountIntro => 'If you closed your account, but have since changed your mind, you can reopen it here.';

  @override
  String get reopenAccountConditions => 'You need the email address the account had when you closed it. Reopening does not work if a moderator closed the account, if the account was restricted, or if another account now uses that email address.';

  @override
  String get reopenAccountCaptcha => 'Solve the shogi captcha below, and we will send you an email containing a link to reopen your account.';

  @override
  String get emailOfTheAccount => 'Email address associated with the account';

  @override
  String get noAccountWithUsername => 'No account found with this username.';

  @override
  String get accountAlreadyActive => 'This account is already active.';

  @override
  String loggedInDevicesX(String param1, String param2) {
    return 'This is a list of devices and applications that are logged into your account. If you notice any suspicious activity, make sure to $param1 and $param2.';
  }

  @override
  String get checkYourRecoveryEmail => 'check your recovery email address';

  @override
  String get changeYourPassword => 'change your password';

  @override
  String get currentSession => 'CURRENT';

  @override
  String thirdPartyAppPermissionsX(String param) {
    return 'Third party application with permissions: $param';
  }

  @override
  String get thirdPartyAppPublicData => 'Third party application using only public data.';

  @override
  String lastUsedX(String param) {
    return 'Last used $param';
  }

  @override
  String get revoke => 'Revoke';

  @override
  String get failedToRevokeAccess => 'Failed to revoke access';

  @override
  String get emailConfirmHelp => 'Help with email confirmation';

  @override
  String get didNotReceiveConfirmation => 'You signed up, but didn\'t receive your confirmation email?';

  @override
  String get whatUsernameDidYouCreate => 'What username did you create?';

  @override
  String noUserByNameX(String param) {
    return 'We couldn\'t find any user by this name: $param.';
  }

  @override
  String youCanUseItToX(String param) {
    return 'You can use it to $param.';
  }

  @override
  String get createNewAccount => 'create a new account';

  @override
  String emailSentToX(String param) {
    return 'We have sent an email to $param.';
  }

  @override
  String get emailTakesTime => 'It can take some time to arrive.';

  @override
  String get waitTenMinutes => 'Wait 10 minutes and refresh your email inbox.';

  @override
  String get checkSpamFolder => 'Also check your spam folder, it might end up there. If so, mark it as NOT spam.';

  @override
  String get sendUsThisEmail => 'If everything else fails, then send us this email:';

  @override
  String copyAndSendToX(String param) {
    return 'Copy and paste the above text and send it to $param';
  }

  @override
  String get weWillComeBackToYou => 'We will come back to you shortly to help you complete your signup.';

  @override
  String userXIsConfirmed(String param) {
    return 'The user $param is successfully confirmed.';
  }

  @override
  String youCanX(String param) {
    return 'You can $param.';
  }

  @override
  String loginRightNowAsX(String param) {
    return 'login right now as $param';
  }

  @override
  String get noConfirmationNeeded => 'You do not need a confirmation email.';

  @override
  String accountXIsClosed(String param) {
    return 'The account $param is closed.';
  }

  @override
  String accountXHasNoEmail(String param) {
    return 'The account $param doesn\'t have an email.';
  }

  @override
  String visitTheX(String param) {
    return 'Visit the $param.';
  }

  @override
  String get contactPage => 'contact page';

  @override
  String youOrXTooManyGames(String param) {
    return 'You or $param have too many ongoing games.';
  }

  @override
  String alreadyPlayingX(String param) {
    return 'You are already playing $param';
  }

  @override
  String get failedToCreateRematch => 'Sorry, couldn\'t create the rematch.';

  @override
  String get thereIsAGameInProgress => 'There is a game in progress!';

  @override
  String get accessDenied => '403 - Access denied!';

  @override
  String get notAuthorizedToAccessPage => 'You tried to visit a page you\'re not authorized to access.';

  @override
  String get simultaneousExhibition => 'Simultaneous exhibition';

  @override
  String get simulLabel => 'SIMUL';

  @override
  String nbWinsShort(String param) {
    return '$param W';
  }

  @override
  String nbDrawsShort(String param) {
    return '$param D';
  }

  @override
  String nbLossesShort(String param) {
    return '$param L';
  }

  @override
  String nbOngoingShort(String param) {
    return '$param ongoing';
  }

  @override
  String get aboutSimulImageAlt => 'Simul IRL with Bobby Fischer';

  @override
  String get postEdited => 'edited';

  @override
  String get deleteTopic => 'Delete topic';

  @override
  String get deleteTopicConfirm => 'Delete the whole topic with all its replies?';

  @override
  String get postErased => 'erased';

  @override
  String xReactedWithY(String param1, String param2) {
    return '$param1 reacted with $param2';
  }

  @override
  String get cannotPostToCategory => 'You cannot post to this category';

  @override
  String postLengthXToY(String param1, String param2) {
    return 'A post must have between $param1 and $param2 characters.';
  }

  @override
  String get postNoLongerExists => 'Post no longer exists.';

  @override
  String get notAuthorizedToEditPost => 'You are not authorized to modify this post.';

  @override
  String get postCannotBeEdited => 'Post can no longer be edited';

  @override
  String get editWasNotSaved => 'Your edit was not saved:';

  @override
  String get tooManyRequests => 'Too many requests. Try again later.';

  @override
  String get failedToDeletePost => 'Failed to delete the post';

  @override
  String get failedToReact => 'Failed to send forum post reaction';

  @override
  String get importFailed => 'The game could not be imported, please try again later.';

  @override
  String get tooManyImports => 'Too many games imported, please try again later.';

  @override
  String get invalidClock => 'Invalid clock';

  @override
  String get variantTimeControlUnavailable => 'Can\'t play that time control with this variant';

  @override
  String get noRatedUnlimited => 'Can\'t create rated unlimited in lobby';

  @override
  String get invalidHandicap => 'Invalid handicap';

  @override
  String get chooseColorForHandicap => 'Choose a colour for a handicap game';

  @override
  String get invalidCharacters => 'Invalid characters';

  @override
  String get mustNotContainLishogi => 'Must not contain \"lishogi\"';

  @override
  String get atLeastOneVariant => 'At least one variant';

  @override
  String get customPositionOneVariant => 'Custom position allowed only with one variant';

  @override
  String get customPositionInvalid => 'Custom position is not valid';

  @override
  String get tooManySimuls => 'Too many simuls created, please try again later.';

  @override
  String get dateMustBeInFuture => 'The date must be set in the future';

  @override
  String get tooManyTournaments => 'Too many tournaments created, please try again later.';

  @override
  String get newTeamBattle => 'New Team Battle';

  @override
  String get entryConditions => 'Entry conditions';

  @override
  String get askToJoinHelp => 'Players can only join after you approve their request';

  @override
  String get maxPlayers => 'Max players allowed to join';

  @override
  String get maxPlayersHelp => 'Cannot be higher than format default';

  @override
  String get minimumRatedGames => 'Minimum rated games';

  @override
  String get minimumRating => 'Minimum rating';

  @override
  String get maximumWeeklyRating => 'Maximum weekly rating';

  @override
  String get ratedTournamentHelp => 'Games are rated and impact players ratings';

  @override
  String get tournamentChatHelp => 'Let players discuss in a chat room';

  @override
  String get positionHelp => 'Paste a valid SFEN to start every game from a given position.';

  @override
  String positionHelpEditorX(String param) {
    return 'You can use the $param to generate a SFEN position, then paste it here.';
  }

  @override
  String get positionHelpEditorLink => 'board editor';

  @override
  String get positionHelpEmpty => 'Leave empty to start games from the normal initial position.';

  @override
  String get leaveEmptyToStartNow => 'Leave empty to start now';

  @override
  String get tournamentDescriptionHelp => 'Anything special you want to tell the participants? Try to keep it short.';

  @override
  String get cannotReceiveChallenges => 'You cannot receive challenges from all users';

  @override
  String get notOrganizedByLishogi => 'This tournament is NOT organized by Lishogi.';

  @override
  String get notResponsibleForPrizes => 'If it has prizes, Lishogi is NOT responsible for paying them.';

  @override
  String get tourFinishInFuture => 'Finish date needs to be in the future';

  @override
  String get tourVariantLocked => 'Can\'t change variant after players have joined';

  @override
  String get tourClockLocked => 'Can\'t change clock control after players have joined';

  @override
  String get tourRatedLocked => 'Can\'t change rated mode after players have joined';

  @override
  String get tourProModeLocked => 'Can\'t change to professional mode after players have joined';

  @override
  String get tourFormatLocked => 'Can\'t change format after tournament is created';

  @override
  String get tourCandidatesLocked => 'Can\'t change tournament from \'candidates only\' to open, if candidates list is not empty';

  @override
  String get tourDurationLocked => 'Can\'t change tournament duration after tournament ends';

  @override
  String get tourInvalidPosition => 'Invalid starting position';

  @override
  String get tourInvalidDuration => 'Provide valid duration';

  @override
  String get tourEndTooEarly => 'End date needs to come at least 20 minutes after start date';

  @override
  String get tourCannotBeRated => 'Games with this time control cannot be rated';

  @override
  String get tourNoArenaCorrespondence => 'Cannot have correspondence in arena format';

  @override
  String get tourDurationTooShort => 'Increase tournament duration, or decrease game clock';

  @override
  String get tourDurationTooLong => 'Reduce tournament duration';

  @override
  String get tourTeamBattleArenaOnly => 'Team battle supports only arena format';

  @override
  String get tourTeamBattleNoCandidates => 'Team battle doesn\'t support candidates only option';

  @override
  String get tourInvalidMaxPlayers => 'Invalid max players - limit must be less than format default (faq) and greater than 1';

  @override
  String get tourInvalidRatings => 'Invalid ratings';

  @override
  String xTournamentStats(String param) {
    return '$param tournament stats';
  }

  @override
  String get rankAvgExplanation => 'The rank avg is a percentage of your ranking. Lower is better.';

  @override
  String get rankAvgExample => 'For instance, being ranked 3 in a tournament of 100 players = 3%. Being ranked 10 in a tournament of 1000 players = 1%.';

  @override
  String averagesAreX(String param) {
    return 'All averages on this page are $param.';
  }

  @override
  String get medians => 'medians';

  @override
  String get pointsAvg => 'Points avg';

  @override
  String get pointsSum => 'Points sum';

  @override
  String get rankAvg => 'Rank avg';

  @override
  String get totalRow => 'Total';

  @override
  String xHasNotCreatedTournaments(String param) {
    return '$param hasn\'t created any tournament yet!';
  }

  @override
  String xHasNotPlayedTournaments(String param) {
    return '$param hasn\'t played in any tournament yet!';
  }

  @override
  String xHasNotJoinedTournaments(String param) {
    return '$param hasn\'t joined any tournament yet!';
  }

  @override
  String xUpcomingTournaments(String param) {
    return '$param upcoming tournaments';
  }

  @override
  String gameWithXIsOver(String param) {
    return 'Your game with $param is over.';
  }

  @override
  String xPlayedAMove(String param) {
    return '$param played a move';
  }

  @override
  String get takebackOffer => 'Takeback offer';

  @override
  String xProposesTakeback(String param) {
    return '$param proposes a takeback';
  }

  @override
  String get drawOffer => 'Draw offer';

  @override
  String aboutToLoseOnTimeAgainstX(String param) {
    return 'You are about to lose on time against $param';
  }

  @override
  String xChallengesYou(String param) {
    return '$param challenges you!';
  }

  @override
  String xAcceptsYourChallenge(String param) {
    return '$param accepts your challenge!';
  }

  @override
  String get navigateMoveTree => 'Navigate the move tree';

  @override
  String get analysisOptions => 'Analysis options';

  @override
  String get toggleLocalAnalysis => 'Toggle local computer analysis';

  @override
  String get toggleAllAnalysis => 'Toggle all computer analysis';

  @override
  String get computerArrows => 'Computer arrows';

  @override
  String get playComputerBestMove => 'Play computer best move';

  @override
  String get focusChat => 'Focus chat';

  @override
  String get showHelpDialog => 'Show this help dialog';

  @override
  String get studyActions => 'Study actions';

  @override
  String get mouseTricks => 'Mouse tricks';

  @override
  String cannotImportNotationX(String param) {
    return 'Cannot import notation - $param';
  }

  @override
  String get failedToSavePremoves => 'Failed to save conditional premoves. Reload the page to check the saved ones.';

  @override
  String get moveAnnotation => 'Move annotation';

  @override
  String get noEngineSupported => 'No engine supported';

  @override
  String get cannotAnalysePosition => 'Cannot analyse this position';

  @override
  String get cloud => 'Cloud';

  @override
  String fileSizeLimitX(String param) {
    return 'File size must not exceed ${param}MB.';
  }

  @override
  String get onlyJpgAndPng => 'Only JPG and PNG images are allowed.';

  @override
  String get uploadFailed => 'Upload failed. Please try again.';

  @override
  String get uploading => 'Uploading…';

  @override
  String uploadHintX(String param) {
    return 'JPG, PNG; Max ${param}MB';
  }

  @override
  String get uploadCoverImage => 'Upload cover image';

  @override
  String get coverImagePreview => 'Cover image preview';

  @override
  String get removeImage => 'Remove image';

  @override
  String unknownCommandX(String param) {
    return 'Unknown command: \"$param\". Type /help for the list of commands';
  }

  @override
  String get cliCommands => 'Commands';

  @override
  String get globalHotkeys => 'Global hotkeys';

  @override
  String get watchSomeonePlay => 'Watch someone play';

  @override
  String get challengeSomeone => 'Challenge someone to play';

  @override
  String get changeBackgroundTheme => 'Change the background theme';

  @override
  String get watchSomeoneStream => 'Watch someone stream';

  @override
  String get searchForUser => 'Search for a user';

  @override
  String get typeACommand => 'Type a command';

  @override
  String get focusChatInput => 'Focus the chat input';

  @override
  String get closeModals => 'Close modals like this one';

  @override
  String get clickToExpand => 'Click to expand';

  @override
  String get blocking => 'Blocking...';

  @override
  String get failedToBlock => 'Failed to block';

  @override
  String get failedToSavePreference => 'Failed to save preference';

  @override
  String get failedToLoadPage => 'Failed to load the page. Please try again.';

  @override
  String get fontColor => 'Font:';

  @override
  String colorNumberX(String param) {
    return 'Color #$param:';
  }

  @override
  String get notSupportedByBrowser => 'Your browser does not support this';

  @override
  String get helpTranslateLishogi => 'Help translate Lishogi';

  @override
  String keyboardX(String param) {
    return 'Keyboard: $param';
  }

  @override
  String get imageUrlHint => 'Use https:// or // and fewer than 350 bytes.';

  @override
  String get currentTournamentRank => 'Current tournament rank';

  @override
  String get voiceChatRequiresMediaDevices => 'Voice chat requires navigator.mediaDevices';

  @override
  String get voiceChatOff => 'off';

  @override
  String get voiceChatConnecting => 'connecting';

  @override
  String get voiceChatOn => 'on';

  @override
  String get voiceChatFailed => 'failed';

  @override
  String get searchTournamentPlayers => 'Search tournament players';

  @override
  String get tournamentIsStarting => '토너먼트가 곧 시작됩니다';

  @override
  String cannotChallengeX(String param) {
    return 'Cannot challenge player - $param';
  }

  @override
  String get tourFull => 'Full';

  @override
  String get waitingToRejoin => 'Waiting to be able to re-join the tournament';

  @override
  String get openJoining => 'Open joining';

  @override
  String get closeJoining => 'Close joining';

  @override
  String get topGames => '최고 레이팅 게임';

  @override
  String maxGamesReachedX(String param) {
    return 'Maximum number of games reached: $param';
  }

  @override
  String currentPerfRating(String param1, String param2) {
    return 'Current $param1 rating: $param2.';
  }

  @override
  String get initialPosition => 'Initial position';

  @override
  String get tourNotInProgress => 'The tournament is not in progress';

  @override
  String get arrangementHasGame => 'This pairing already has a game';

  @override
  String get arrangementPlayerLeft => 'One of the players has left the tournament';

  @override
  String get failedToCreateChallenge => 'Couldn\'t create the challenge';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '당신의 상대가 게임을 나갔습니다. $count 초 후에 승리를 주장할 수 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String nbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명의 플레이어',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 게임',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 즐겨찾기',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '매 $count분 순위가 새로고침됩니다.',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '퍼즐 $count개',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '나와 $count번 대국 함',
    );
    return '$_temp0';
  }

  @override
  String xGetsNbMoreSeconds(int count, String param1) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param1 gets $count more seconds',
      one: '$param1 gets $count more second',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번의 레이팅 대국',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번 승리',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번 패배',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번 비김',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '플레이 중인 게임 $count개',
    );
    return '$_temp0';
  }

  @override
  String nbAdjourned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adjourned',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초 더 주기',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 토너먼트 포인트',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 연구',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '레이팅전 $count 국 이상',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 레이팅전 $count 국 이상',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 랭크 게임을 $count회 더 플레이해야합니다.',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '불러온 게임 $count개',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '팔로워 $count명',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '팔로잉 $count명',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count회 플레이',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 게임 플레이 중',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최대 $count자.',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '차단한 사람 $count명',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 포럼 글',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisMonth(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 players this month.',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 언어 지원!',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 초 안에 첫 수를 두십시오.',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 종류의 조건 수를 설정',
    );
    return '$_temp0';
  }

  @override
  String nbCandidatePlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidate players',
    );
    return '$_temp0';
  }

  @override
  String nbAcceptedPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accepted players',
    );
    return '$_temp0';
  }

  @override
  String nbOngoingGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ongoing games',
      one: '$count ongoing game',
    );
    return '$_temp0';
  }

  @override
  String ratingOverNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rating over $param2 games',
      one: '$count rating over $param2 game',
    );
    return '$_temp0';
  }

  @override
  String bannedForXMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Banned from playing for $count minutes. Reason: Too many aborts, unplayed games, or rage quits.',
      one: 'Banned from playing for $count minute. Reason: Too many aborts, unplayed games, or rage quits.',
    );
    return '$_temp0';
  }

  @override
  String xAndNbOthers(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count and $param2 others',
      one: '$count and $param2 other',
    );
    return '$_temp0';
  }

  @override
  String userDescription(int count, String param2, String param3) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count played $param2 games since $param3.',
      one: '$count played $param2 game since $param3.',
    );
    return '$_temp0';
  }

  @override
  String nbComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '$count comment',
    );
    return '$_temp0';
  }

  @override
  String get stormMoveToStart => 'Move to start';

  @override
  String get stormPuzzlesSolved => 'puzzles solved';

  @override
  String get stormNewDailyHighscore => 'New daily highscore!';

  @override
  String get stormNewWeeklyHighscore => 'New weekly highscore!';

  @override
  String get stormNewMonthlyHighscore => 'New monthly highscore!';

  @override
  String get stormNewAllTimeHighscore => 'New all-time highscore!';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'Previous highscore was $param';
  }

  @override
  String get stormPlayAgain => 'Play again';

  @override
  String stormHighscoreX(String param) {
    return 'Highscore: $param';
  }

  @override
  String get stormScore => 'Score';

  @override
  String get stormMoves => 'Moves';

  @override
  String get stormAccuracy => 'Accuracy';

  @override
  String get stormCombo => 'Combo';

  @override
  String get stormTime => 'Time';

  @override
  String get stormTimePerMove => 'Time per move';

  @override
  String get stormHighestSolved => 'Highest solved';

  @override
  String get stormPuzzlesPlayed => 'Puzzles played';

  @override
  String get stormNewRun => 'New run (hotkey: Space)';

  @override
  String get stormEndRun => 'End run (hotkey: Enter)';

  @override
  String get stormHighscores => 'Highscores';

  @override
  String get stormViewBestRuns => 'View best runs';

  @override
  String get stormBestRunOfDay => 'Best run of day';

  @override
  String get stormRuns => 'Runs';

  @override
  String get stormNoPuzzlesAvailable => 'No puzzles are available right now.';

  @override
  String get stormAllTime => 'All-time';

  @override
  String get stormFailedPuzzles => 'Failed puzzles';

  @override
  String get stormSlowPuzzles => 'Slow puzzles';

  @override
  String get stormThisRunHasExpired => 'This run has expired!';

  @override
  String get stormThisRunWasOpenedInAnotherTab => 'This run was opened in another tab!';

  @override
  String get stormRunFromAnotherTabSaved => 'A run from another tab was saved, so this run would not count.';

  @override
  String get stormClickToReload => 'Click to reload';

  @override
  String get stormRunNotSaved => 'This run was not saved.';

  @override
  String get stormRunNotSavedNotVerified => 'This run was not saved: it ended before it could be verified.';

  @override
  String get stormRunMayNotBeSaved => 'This run may not be saved: the request to the server failed. Check your connection.';

  @override
  String stormXRuns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count runs',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count runs of $param2',
    );
    return '$_temp0';
  }

  @override
  String get streamerLishogiStreamers => 'Lishogi streamers';

  @override
  String get studyPrivate => '개인';

  @override
  String get studyMyStudies => '나의 연구';

  @override
  String get studyStudiesIContributeTo => 'Studies I contribute to';

  @override
  String get studyMyPublicStudies => '내 공개 연구';

  @override
  String get studyMyPrivateStudies => '내 개인 연구';

  @override
  String get studyMyFavoriteStudies => '내가 즐겨찾는 연구';

  @override
  String get studyAllStudies => '모든 연구';

  @override
  String studyStudiesCreatedByX(String param) {
    return 'Studies created by $param';
  }

  @override
  String studyStudyByX(String param) {
    return 'A shogi study by $param';
  }

  @override
  String get studyNoneYet => '아직 없음';

  @override
  String get studyHot => '인기있는';

  @override
  String get studyDateAddedNewest => 'Date added (newest)';

  @override
  String get studyDateAddedOldest => 'Date added (oldest)';

  @override
  String get studyRecentlyUpdated => '최근에 업데이트된 순';

  @override
  String get studyMostPopular => '인기 많은 순';

  @override
  String get studyAddNewChapter => '새 챕터 추가하기';

  @override
  String get studyAddMembers => '멤버 추가';

  @override
  String get studyInviteToTheStudy => 'Invite to the study';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Please only invite people you know, and who actively want to join this study.';

  @override
  String get studySearchByUsername => '사용자 이름으로 검색';

  @override
  String get studySpectator => 'Spectator';

  @override
  String get studyContributor => 'Contributor';

  @override
  String get studyKick => 'Kick';

  @override
  String get studyLeaveTheStudy => 'Leave the study';

  @override
  String get studyYouAreNowAContributor => 'You are now a contributor';

  @override
  String get studyYouAreNowASpectator => 'You are now a spectator';

  @override
  String get studyTags => 'Tags';

  @override
  String get studyLike => 'Like';

  @override
  String get studyNewTag => 'New tag';

  @override
  String get studyCommentThisPosition => 'Comment on this position';

  @override
  String get studyCommentThisMove => 'Comment on this move';

  @override
  String get studyAnnotateWithGlyphs => 'Annotate with glyphs';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '분석되기 너무 짧은 챕터입니다.';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Only the study contributors can request a computer analysis.';

  @override
  String get studyGetAFullComputerAnalysis => 'Get a full server-side computer analysis of the mainline.';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Make sure the chapter is complete. You can only request analysis once.';

  @override
  String get studyAnalysisRequestDeclined => 'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'All SYNC members remain on the same position';

  @override
  String get studyShareChanges => 'Share changes with spectators and save them on the server';

  @override
  String get studyFirst => 'First';

  @override
  String get studyPrevious => '이전';

  @override
  String get studyNext => '다음';

  @override
  String get studyLast => '마지막';

  @override
  String get studyShareAndExport => 'Share & export';

  @override
  String get studyCloneStudy => 'Clone';

  @override
  String get studyChapterKif => 'Chapter KIF';

  @override
  String get studyChapterCsa => 'Chapter CSA';

  @override
  String get studyStudyUrl => 'Study URL';

  @override
  String get studyCurrentChapterUrl => 'Current chapter URL';

  @override
  String get studyCurrentGameUrl => 'Current game URL';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => 'You can paste this in the forum to embed';

  @override
  String get studyStartAtInitialPosition => 'Start at initial position';

  @override
  String studyStartAtX(String param) {
    return 'Start at $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'Embed in your website or blog';

  @override
  String get studyReadMoreAboutEmbedding => 'Read more about embedding';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Only public studies can be embedded!';

  @override
  String get studyOpen => 'Open';

  @override
  String get studyStudyNotFound => 'Study not found';

  @override
  String get studyEditChapter => 'Edit chapter';

  @override
  String get studyNewChapter => 'New chapter';

  @override
  String get studyOrientation => 'Orientation';

  @override
  String get studyAnalysisMode => 'Analysis mode';

  @override
  String get studyPinnedChapterComment => 'Pinned chapter comment';

  @override
  String get studySaveChapter => 'Save chapter';

  @override
  String get studyClearAnnotations => 'Clear annotations';

  @override
  String get studyDeleteChapter => 'Delete chapter';

  @override
  String get studyDeleteThisChapter => 'Delete this chapter? There is no going back!';

  @override
  String get studyClearAllCommentsInThisChapter => 'Clear all comments, glyphs and drawn shapes in this chapter?';

  @override
  String get studyRightUnderTheBoard => 'Right under the board';

  @override
  String get studyNoPinnedComment => 'None';

  @override
  String get studyNormalAnalysis => 'Normal analysis';

  @override
  String get studyHideNextMoves => 'Hide next moves';

  @override
  String get studyInteractiveLesson => 'Interactive lesson';

  @override
  String studyChapterX(String param) {
    return '챕터 $param';
  }

  @override
  String get studyEmpty => 'Empty';

  @override
  String get studyStartFromInitialPosition => 'Start from initial position';

  @override
  String get studyEditor => 'Editor';

  @override
  String get studyStartFromCustomPosition => 'Start from custom position';

  @override
  String get studyLoadAGameByUrl => 'Load games by URLs';

  @override
  String get studyLoadAPositionFromSfen => 'Load a position from SFEN';

  @override
  String get studyAutomatic => 'Automatic';

  @override
  String get studyUrlOfTheGame => 'URL of the games, one per line';

  @override
  String studyLoadAGameFromX(String param1) {
    return 'Load games from $param1';
  }

  @override
  String get studyCreateChapter => 'Create chapter';

  @override
  String get studyCreateStudy => 'Create study';

  @override
  String get studyEditStudy => 'Edit study';

  @override
  String get studyVisibility => 'Visibility';

  @override
  String get studyPublic => 'Public';

  @override
  String get studyUnlisted => 'Unlisted';

  @override
  String get studyInviteOnly => 'Invite only';

  @override
  String get studyAllowCloning => 'Allow cloning';

  @override
  String get studyNobody => 'Nobody';

  @override
  String get studyOnlyMe => 'Only me';

  @override
  String get studyContributors => 'Contributors';

  @override
  String get studyMembers => 'Members';

  @override
  String get studyEveryone => 'Everyone';

  @override
  String get studyEnableSync => 'Enable sync';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Yes: keep everyone on the same position';

  @override
  String get studyNoLetPeopleBrowseFreely => 'No: let people browse freely';

  @override
  String get studyStart => 'Start';

  @override
  String get studyClearChat => 'Clear chat';

  @override
  String get studyDeleteTheStudyChatHistory => 'Delete the study chat history? There is no going back!';

  @override
  String get studyDeleteStudy => 'Delete study';

  @override
  String get studyDeleteTheEntireStudy => 'Delete the entire study? There is no going back!';

  @override
  String get studyWhereDoYouWantToStudyThat => 'Where do you want to study that?';

  @override
  String get studyStudyTopics => 'Study topics';

  @override
  String get studyTopicsDescription => 'Topics to organize your studies with';

  @override
  String get studyMyTopics => 'My topics';

  @override
  String get studyPopularTopics => 'Popular topics';

  @override
  String get studyManageTopics => 'Manage topics';

  @override
  String get studyStartTag => 'Start';

  @override
  String get studyEndTag => 'End';

  @override
  String get studySiteTag => 'Site';

  @override
  String get studyEventTag => 'Event';

  @override
  String get studyTimeControlTag => 'Time control';

  @override
  String studyXTeamTag(String param) {
    return '$param team';
  }

  @override
  String get studyOpeningTag => 'Opening';

  @override
  String get studyProblemNameTag => 'Problem name';

  @override
  String get studyProblemIdTag => 'Problem Id';

  @override
  String get studyDateOfPublicationTag => 'Date of publication';

  @override
  String get studyComposerTag => 'Composer';

  @override
  String get studyPublicationTag => 'Publication';

  @override
  String get studyCollectionTag => 'Collection';

  @override
  String get studyLengthTag => 'Length';

  @override
  String get studyPrizeTag => 'Prize';

  @override
  String get studyInitHelp => 'Help the player find the initial move, with a comment.';

  @override
  String get studyIntroGamebook => 'Introduce the gamebook with a comment';

  @override
  String get studyPutFirstMove => 'Put the opponent\'s first move on the board.';

  @override
  String get studyExplainMove => 'Explain the opponent move, and help the player find the next move, with a comment.';

  @override
  String get studyReflectOnMove => 'You may reflect on the player\'s correct move, with a comment; or leave empty to jump immediately to the next move.';

  @override
  String get studyVariationMoves => 'Add variation moves to explain why specific other moves are wrong.';

  @override
  String get studyExplainWrongMove => 'Explain why this move is wrong in a comment';

  @override
  String get studyOrPromote => 'Or promote it as the mainline if it is the right move.';

  @override
  String get studyOtherMove => 'When any other wrong move is played:';

  @override
  String get studyExplainAllWrong => 'Explain why all other moves are wrong';

  @override
  String get studyHintOnDemand => 'Optional, on-demand hint for the player:';

  @override
  String get studyPlayerTip => 'Give the player a tip so they can find the right move';

  @override
  String get studyPlayQuestion => 'What would you play in this position?';

  @override
  String get studyInterestingMove => 'Interesting move';

  @override
  String get studyDubiousMove => 'Dubious move';

  @override
  String get studyOnlyMove => 'Only move';

  @override
  String get studyZugzwang => 'Zugzwang';

  @override
  String get studyEqualPosition => 'Equal position';

  @override
  String get studyUnclearPosition => 'Unclear position';

  @override
  String studyXIsSlightlyBetter(String param) {
    return '$param is slightly better';
  }

  @override
  String studyXIsBetter(String param) {
    return '$param is better';
  }

  @override
  String studyXIsWinning(String param) {
    return '$param is winning';
  }

  @override
  String get studyNovelty => 'Novelty';

  @override
  String get studyDevelopment => 'Development';

  @override
  String get studyInitiative => 'Initiative';

  @override
  String get studyAttack => 'Attack';

  @override
  String get studyCounterplay => 'Counterplay';

  @override
  String get studyTimeTrouble => 'Time trouble';

  @override
  String get studyWithCompensation => 'With compensation';

  @override
  String get studyWithTheIdea => 'With the idea';

  @override
  String studyXStudy(String param) {
    return '$param\'s study';
  }

  @override
  String get studyPrivateStudyNoAccess => 'Sorry! This study is private, you cannot access it.';

  @override
  String get studyCloneCreatesPrivate => 'This will create a new private study with the same chapters.';

  @override
  String get studyCloneOwner => 'You will be the owner of that new study.';

  @override
  String get studyCloneSeparate => 'The two studies can be updated separately.';

  @override
  String get studyCloneDeleting => 'Deleting one study will not delete the other study.';

  @override
  String get studyCloneTheStudy => 'Clone the study';

  @override
  String get studySelectMoveToComment => 'Select a move to comment';

  @override
  String get studyPressRecToComment => 'Press REC to comment moves';

  @override
  String get studyOnlyMembersCanComment => 'Only the study members can comment on moves';

  @override
  String get studyPressRecToAnnotate => 'Press REC to annotate moves';

  @override
  String get studySelectMoveToAnnotate => 'Select a move to annotate';

  @override
  String get studyDeletePinnedComment => 'Delete permanent description?';

  @override
  String get studyAnalysisDisabled => 'You disabled computer analysis.';

  @override
  String studyChapterLimitX(String param) {
    return 'You have reached the limit of $param chapters per study. Please create a new study.';
  }

  @override
  String studyDeleteCommentOfX(String param) {
    return 'Delete $param\'s comment?';
  }

  @override
  String studyXOnY(String param1, String param2) {
    return '$param1 on $param2';
  }

  @override
  String get studyOnlyOwnerCanInvite => 'Only the study owner or study creators can invite';

  @override
  String studyMaxMembersX(String param) {
    return 'Max study members reached: $param';
  }

  @override
  String get studyNoSuchUser => 'No such user';

  @override
  String get studyAlreadyMember => 'Already a member';

  @override
  String get studyUserDoesNotWantToJoin => 'This user does not want to join';

  @override
  String get studyNoStudyInvitations => 'This user doesn\'t accept study invitations';

  @override
  String get studyOnlyFriendsInvitations => 'This user only accepts study invitations from friends';

  @override
  String get studyCannotInviteYourself => 'You can\'t invite yourself';

  @override
  String get studyGameNotFinished => 'The game doesn\'t exist or isn\'t finished yet';

  @override
  String get studyGameNotFinishedOrNotPlayer => 'The game doesn\'t exist, isn\'t finished yet or you are not a player in it';

  @override
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 챕터',
    );
    return '$_temp0';
  }

  @override
  String teamBattleOfXTeamsYLeaders(String param1, String param2) {
    return 'Battle of $param1 teams and $param2 leaders';
  }

  @override
  String get teamPickYourTeam => 'Pick your team';

  @override
  String get teamWhichTeam => 'Which team will you represent in this battle?';

  @override
  String teamNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '멤버 $count명',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Two-factor authentication';

  @override
  String get tfaAuthenticationCode => 'Authentication code';

  @override
  String get tfaOpenAppToViewCode => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';
}
