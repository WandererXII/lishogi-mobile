// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get mobileAbortTraining => 'Abort training';

  @override
  String get mobileAbout => '关于';

  @override
  String get mobileAcceptRematch => 'Accept rematch';

  @override
  String get mobileAccount => '账户';

  @override
  String get mobileAccountPreferences => '账户设置';

  @override
  String get mobileAccountPreferencesHelp => '这些设置将应用于您的 Lishogi 账户，并在所有设备上生效。';

  @override
  String get mobileAddAccount => 'Add account';

  @override
  String get mobileAddToStudy => '添加到研习';

  @override
  String get mobileAllGames => '所有对局';

  @override
  String get mobileAllowTakebacksAndHints => '允许悔棋和提示';

  @override
  String get mobileAmoledBlack => 'Amoled 纯黑';

  @override
  String get mobileAnalyseImport => 'Open on the analysis board';

  @override
  String get mobileAppLogs => '应用日志';

  @override
  String get mobileAreYouSure => '您确定吗？';

  @override
  String get mobileBackgroundImage => '背景图像';

  @override
  String get mobileBlindfold => '盲棋';

  @override
  String get mobileBoardHighlights => '棋盘高亮（最后一步与将军）';

  @override
  String get mobileBoardPositionLandscape => '横屏模式下的棋盘位置';

  @override
  String get mobileBoardReset => '恢复默认';

  @override
  String get mobileBoardSettings => '棋盘设置';

  @override
  String get mobileBotCannotChat => 'Bot accounts cannot send nor receive messages.';

  @override
  String get mobileCalculatingMoves => '正在计算着法...';

  @override
  String get mobileCanBeDisabledDuringGame => '可在对局中通过棋盘菜单禁用';

  @override
  String get mobileCancelRematchOffer => '取消重赛请求';

  @override
  String get mobileCancelTakebackOffer => '取消悔棋请求';

  @override
  String get mobileCannotFilterByUnstableRating => '由于您的等级分尚不稳定，暂时无法按等级分进行筛选。\n进行排位对局将提高稳定性。';

  @override
  String get mobileChallengeCreated => '挑战已创建：对局开始时您将收到通知。\n您可以在首页选项卡中访问它。';

  @override
  String get mobileChallengeDeclineCasual => '请向我发起休闲挑战';

  @override
  String get mobileChallengeDeclineGeneric => '我目前不接受挑战';

  @override
  String get mobileChallengeDeclineLater => '我现在不方便对弈，请稍后再邀请';

  @override
  String get mobileChallengeDeclineNoBot => '我不接受来自机器人的挑战';

  @override
  String get mobileChallengeDeclineOnlyBot => '我只接受来自机器人的挑战';

  @override
  String get mobileChallengeDeclineRated => '请向我发起排位挑战';

  @override
  String get mobileChallengeDeclineStandard => '我目前不接受变体挑战';

  @override
  String get mobileChallengeDeclineTimeControl => '我不接受此时限设置的挑战';

  @override
  String get mobileChallengeDeclineTooFast => '这个时限对我来说太快了，请发起一个更慢的对局挑战';

  @override
  String get mobileChallengeDeclineTooSlow => '这个时限对我来说太慢了，请发起一个更快的对局挑战';

  @override
  String get mobileChallengeDeclineVariant => '我现在不愿意下这个变体';

  @override
  String get mobileChallengeFromPosition => '从局面发起挑战';

  @override
  String mobileChallengeX(String param) {
    return '挑战 $param';
  }

  @override
  String get mobileChapterMoves => 'Chapter moves (USI)';

  @override
  String get mobileChapterName => '章节名称';

  @override
  String get mobileChooseCustomBackground => '选择自定义背景';

  @override
  String get mobileClearButton => '清空';

  @override
  String get mobileClearMoves => '清空着法记录';

  @override
  String get mobileCloseAccountForeverLabel => '永久关闭：使其无法重新打开';

  @override
  String get mobileCloseAccountForeverWarning => '防止以后重新打开账户。如果勾选此框，即使是管理员也无法应您的要求重新打开您的账户！';

  @override
  String get mobileCloseYourAccount => '关闭您的账户';

  @override
  String get mobileCollapseVariations => '折叠变着';

  @override
  String get mobileColorBlue => 'Blue';

  @override
  String get mobileColorGreen => 'Green';

  @override
  String get mobileColorRed => 'Red';

  @override
  String get mobileColorYellow => 'Yellow';

  @override
  String get mobileComputerAnalysisDisabled => '电脑分析已禁用';

  @override
  String get mobileConversationBlocked => 'This conversation is blocked.';

  @override
  String get mobileCoordinatesFindSquare => '寻找棋格';

  @override
  String get mobileCoordinatesNameSquare => '棋格坐标';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => '您有 30 秒时间来尽可能多地正确匹配棋格！';

  @override
  String get mobileCopied => '复制成功！';

  @override
  String get mobileCopyMainLine => 'Copy main line (USI)';

  @override
  String get mobileCopyToClipboard => '复制到剪贴板';

  @override
  String get mobileCopyVariation => 'Copy variation (USI)';

  @override
  String get mobileCorrespondenceClearSavedMove => '清除已保存的着法';

  @override
  String get mobileCorrespondenceGameUpdates => '通信棋更新';

  @override
  String get mobileCustomizeButton => '自定义';

  @override
  String get mobileCustomizeHomeTip => '提示：您可以在主屏幕上添加更多小组件，或移除不需要的！';

  @override
  String get mobileCustomizeHomeTipDismiss => '取消';

  @override
  String get mobileDangerZone => '危险操作';

  @override
  String get mobileDeclineRematch => 'Decline rematch';

  @override
  String get mobileDeleteAccountConfirmText => '我了解已删除的账户无法恢复';

  @override
  String get mobileDeleteAccountWarning => '一旦您删除账户，它将从 Lishogi 中移除，且我们的管理员将无法为您恢复。';

  @override
  String get mobileDeleteAllLogsConfirmation => '您确定要删除所有日志吗？';

  @override
  String get mobileDeleteConversation => 'Delete conversation';

  @override
  String get mobileDeleteConversationConfirm => 'Are you sure you want to delete this conversation?';

  @override
  String get mobileDeleteYourAccount => '删除您的账户';

  @override
  String get mobileDimBoard => 'Dim board in dark mode';

  @override
  String mobileDimBoardHint(String param) {
    return 'Not available while “$param” is on';
  }

  @override
  String get mobileDisplayModeCompact => '简洁模式';

  @override
  String get mobileDisplayModeDetailed => '详细模式';

  @override
  String get mobileDownloadAnnotated => '下载有评注的 PGN';

  @override
  String get mobileDownloadMyGames => '下载我的对局';

  @override
  String get mobileDownloadRaw => '下载无评注的 PGN';

  @override
  String get mobileDoYouAcceptChallenge => '您接受挑战吗？';

  @override
  String get mobileDrawRate => '和局率';

  @override
  String get mobileEnable => '启用';

  @override
  String get mobileEngineDescription => 'Free and open source engine for shogi and many other board games.';

  @override
  String get mobileEngineSettings => '引擎设置';

  @override
  String get mobileEvenGame => 'Even game';

  @override
  String get mobileFeedbackButton => '问题反馈';

  @override
  String get mobileFetchPuzzles => 'Tap to fetch new puzzles.';

  @override
  String get mobileFilters => '筛选';

  @override
  String get mobileFlipClock => '翻转计时器';

  @override
  String get mobileFlipPiecesAfterMove => '走棋后翻转棋子和对手信息';

  @override
  String get mobileFollowUs => 'To get updates, follow us on social media.';

  @override
  String get mobileGameAsGIF => '保存对局为 GIF';

  @override
  String get mobileGameInformation => 'Game information';

  @override
  String get mobileGetFeedbackOnMoves => '获取着法反馈';

  @override
  String mobileGoodDay(String param) {
    return '日安，$param';
  }

  @override
  String get mobileGoodDayWithoutName => '日安';

  @override
  String mobileGoodEvening(String param) {
    return '晚上好，$param';
  }

  @override
  String get mobileGoodEveningWithoutName => '晚上好';

  @override
  String get mobileGoodMoveButThereIsBetter => '好着，但有更好的着法';

  @override
  String get mobileGoOnlineForPuzzles => 'No more puzzles. Go online to get more.';

  @override
  String get mobileHello => '您好';

  @override
  String get mobileHideEvaluation => 'Hide evaluation';

  @override
  String get mobileHomeTab => '首页';

  @override
  String get mobileHttpLogs => '网络日志';

  @override
  String get mobileInlineNotation => '紧凑棋谱';

  @override
  String get mobileInvalidGame => 'This is not a valid position or game.';

  @override
  String get mobileKidModeIsEnabled => '儿童模式已启用';

  @override
  String get mobileLess => '收起';

  @override
  String get mobileLoadPosition => '载入局面';

  @override
  String get mobileLocalDatabaseSize => '本地数据库大小';

  @override
  String get mobileManagedAccountCannotBeClosed => '您的账户已被托管，无法被关闭。';

  @override
  String get mobileMoveOnRelease => '松开时走棋';

  @override
  String get mobileMoveOnReleaseSubtitle => '通过点击移动棋子时，抬起手指即完成走棋，您可以滑动以更改目标棋格。';

  @override
  String get mobileMovesCopied => 'Moves copied.';

  @override
  String get mobileMustBeLoggedIn => '您需要登录才能浏览此页面';

  @override
  String get mobileNbOfflinePuzzles => '离线谜题';

  @override
  String get mobileNewDirectMessage => '新的私信';

  @override
  String get mobileNewGame => '新的对局';

  @override
  String get mobileNextChapter => '下一章';

  @override
  String get mobileNextGame => 'Go to the next game';

  @override
  String get mobileNextMistake => '下一个错着';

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
  String get mobileNoSearchResults => '无结果';

  @override
  String get mobileNotFollowingAnyUser => '您尚未关注任何用户';

  @override
  String get mobileNothingToSeeHere => '目前这里什么都没有。';

  @override
  String get mobileOkButton => '确定';

  @override
  String get mobileOngoing => '进行中';

  @override
  String get mobileOnlyExistingConversations => '仅现有的对话';

  @override
  String get mobileOrLetYourOpponentScanQrCode => '或让对方扫描此二维码';

  @override
  String get mobileOverTheBoard => '离线棋盘';

  @override
  String get mobilePasteFromClipboard => '从剪贴板粘贴';

  @override
  String get mobilePasteGameHere => 'Paste a position (SFEN) or moves (USI), for example:';

  @override
  String get mobilePasteSfenHere => 'Paste the SFEN text here';

  @override
  String get mobilePerfShortCorrespondence => '通讯棋';

  @override
  String get mobilePerfShortPuzzle => '谜题';

  @override
  String get mobilePlayerJoined => 'Joined the game';

  @override
  String get mobilePlayerLeft => 'Left the game';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '用户名包含“$param”的棋手';
  }

  @override
  String get mobilePositionLeft => '左侧';

  @override
  String get mobilePositionRight => '右侧';

  @override
  String get mobilePracticeMode => '练习模式';

  @override
  String get mobilePracticeSettings => 'Practice settings';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大拖动的棋子';

  @override
  String get mobilePreviousPage => '上一页';

  @override
  String get mobilePuzzleDownVote => '踩';

  @override
  String get mobilePuzzleHistoryDescription => '回顾您的历史解题记录';

  @override
  String get mobilePuzzleNoPuzzlesToShow => '暂无数据显示，请先去解决一些谜题吧！';

  @override
  String get mobilePuzzlesTab => '谜题';

  @override
  String get mobilePuzzleStormConfirmEndRun => '您想结束本轮挑战吗？';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '暂无内容，请调整筛选条件';

  @override
  String get mobilePuzzleStormNothingToShow => '暂无内容，请先进行几轮 Tsume Storm 挑战。';

  @override
  String get mobilePuzzleStormSubtitle => '在 3 分钟内尽可能多地解答谜题';

  @override
  String get mobilePuzzleThemesSubtitle => 'Choose the theme of your puzzles.';

  @override
  String get mobilePuzzleUpVote => '赞';

  @override
  String get mobileQuickPairing => '快速匹配';

  @override
  String get mobileRecentGames => '最近对局';

  @override
  String get mobileRecentSearches => '最近搜索';

  @override
  String get mobileRemoveBookmark => '移除书签';

  @override
  String get mobileReport => 'Report';

  @override
  String mobileResignAsX(String param) {
    return 'Are you sure you want to resign as $param?';
  }

  @override
  String get mobileResignTheGame => '认输';

  @override
  String get mobileResult => 'Result';

  @override
  String get mobileResume => '继续';

  @override
  String get mobileSearchTime => '搜索时间';

  @override
  String get mobileSearchTimeDescription => '设置评估新局面的时间';

  @override
  String get mobileSelectAStudy => '选择研习';

  @override
  String get mobileServerAnalysis => '服务器分析';

  @override
  String get mobileServerDown => 'Lishogi is down. We expect to be back very soon. Thanks for your patience.';

  @override
  String get mobileServerMaintenance => 'Lishogi is undergoing scheduled maintenance. We expect to be back very soon.';

  @override
  String get mobileSessionExpired => 'Your session has expired, please sign in again.';

  @override
  String get mobileSettingsClockPosition => '棋钟位置';

  @override
  String get mobileSettingsCustomBackgroundPresets => '预设方案';

  @override
  String get mobileSettingsDraggedPieceTarget => '拖动棋子落点标记';

  @override
  String get mobileSettingsDraggedTargetCircle => '圆形';

  @override
  String get mobileSettingsDraggedTargetSquare => '方形';

  @override
  String get mobileSettingsDrawnShapeColor => '绘制图形颜色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '该颜色将用于通过双指绘制的图形。';

  @override
  String get mobileSettingsHomeWidgets => '首页小组件';

  @override
  String get mobileSettingsImmersiveMode => '沉浸模式';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '在对局时隐藏系统界面。如果屏幕边缘的系统导航手势打扰到您，则可使用此选项。适用于对局和谜题界面。';

  @override
  String get mobileSettingsPickAnImage => '选择图像';

  @override
  String get mobileSettingsPickAnImageBlur => '模糊图像';

  @override
  String get mobileSettingsPickAnImageHelp => '自定义背景仅在深色模式下生效，建议使用深色图像。';

  @override
  String get mobileSettingsPickAnImageHideBoard => '隐藏棋盘';

  @override
  String get mobileSettingsPickAnImageShowBoard => '显示棋盘';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑动切换其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '点击或拖动';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '点击两个棋格';

  @override
  String get mobileSettingsPreferencesSaved => '您的偏好设置已保存到您的 Lishogi 账户中，它们将在您的所有设备上同步。';

  @override
  String get mobileSettingsShapeDrawing => '棋盘标记';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '使用双指绘制图形：一指按住空白格，另一指拖动即可绘制。';

  @override
  String get mobileSettingsShowBorder => '显示边框';

  @override
  String get mobileSettingsTouchFeedback => '触控反馈';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '启用后，移动或吃子时设备将短暂振动。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareChallengeUrl => '分享挑战链接';

  @override
  String get mobileShareGameURL => '分享对局链接';

  @override
  String get mobileShareMoves => 'Share moves (USI)';

  @override
  String get mobileSharePositionAsSfen => 'Share position as SFEN';

  @override
  String get mobileSharePuzzle => '分享此谜题';

  @override
  String get mobileShogiEngine => 'Shogi engine';

  @override
  String get mobileShowComments => '显示评论';

  @override
  String get mobileShowEngineLines => '显示引擎线路';

  @override
  String get mobileShowEvaluationGauge => '显示局面评估';

  @override
  String get mobileShowPassword => '显示密码';

  @override
  String get mobileShowPieces => 'Show pieces';

  @override
  String get mobileShowResult => '显示结果';

  @override
  String get mobileShowVariationArrows => '显示变着指示';

  @override
  String get mobileSmallBoard => '小棋盘';

  @override
  String get mobileSomethingWentWrong => '出现错误';

  @override
  String get mobileSortFriends => '好友排序';

  @override
  String mobileSpectatorsX(String param) {
    return 'Spectators ($param)';
  }

  @override
  String get mobileStartingIn => '即将开始';

  @override
  String get mobileStopShowingThreat => '停止显示威胁';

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
  String get mobileStormThisMonth => '本月';

  @override
  String get mobileStormThisWeek => '本周';

  @override
  String get mobileStormWrongMove => 'When you play a wrong move, the combo bar is depleted, and you lose 10 seconds.';

  @override
  String get mobileStudiesOffline => 'Studies are not available offline.';

  @override
  String get mobileStudyYouCompletedThisLesson => '恭喜！您已完成本课程。';

  @override
  String get mobileSwitchAccount => 'Switch account';

  @override
  String get mobileSystemColors => '跟随系统';

  @override
  String get mobileTakeback => '悔棋';

  @override
  String get mobileTeamStandings => 'Team standings';

  @override
  String get mobileTheme => '主题';

  @override
  String get mobileThreads => '线程数';

  @override
  String get mobileThreadsDescription => '更多线程将消耗更多电量以提升分析能力';

  @override
  String get mobileTimeagoRightNow => '正在进行';

  @override
  String get mobileToggleGlyphAnnotations => '开启着法评注';

  @override
  String get mobileTooManyLoginAttempts => '尝试次数过多，请稍后重试。';

  @override
  String get mobileTournamentCompleted => '已完成';

  @override
  String get mobileTournamentFAQ => '竞技场锦标赛常见问题';

  @override
  String get mobileTournamentJumpToMyPage => '跳转到我的页面';

  @override
  String get mobileUnlike => 'Stop liking';

  @override
  String get mobileUnsavedChanges => 'Your changes will be lost.';

  @override
  String mobileUnsupportedVariant(String param) {
    return '此版本不支持 $param 变体';
  }

  @override
  String get mobileVariantNotSupported => 'This variant is not supported yet.';

  @override
  String get mobileViewGame => '查看对局';

  @override
  String get mobileViewLicenses => '查看许可';

  @override
  String get mobileWaitingForOpponentToJoin => '等待对手加入...';

  @override
  String get mobileWatchTab => '观看';

  @override
  String get mobileWereSorryToSeeYouGo => '我们很遗憾看到您的离开。';

  @override
  String mobileWouldYouLikeToXInstead(String param) {
    return '您是否想改为$param？';
  }

  @override
  String get mobileYouCannotChallengeYourself => '您无法向自己发起挑战';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 好友在线',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 已尝试',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 可重新尝试',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周后',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 分钟',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周前',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => '动态';

  @override
  String get activityHostedALiveStream => '主持了直播';

  @override
  String get activitySignedUp => '在lishogi.org上注册帐户';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '该用户已作为$param2赞助lishogi.org$count个月',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解答了$count道训练题',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了$count局$param2棋',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$param2发布$count条留言',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了 $count 手棋',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 局通信棋局中',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '结束了$count盘通信棋',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '开始关注$count个用户',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新增$count个关注者',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '主持了$count场车轮战',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参与了$count场车轮战',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '创建了$count个新的研讨室',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参与了$count场锦标赛',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $param4 里下了 $count 盘棋，排名第 $param1 位 (前 $param2%)',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入了 $count 个团队',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaIsItRated => '锦标赛有积分吗？';

  @override
  String get arenaIsRated => '本锦标赛将会计分并影响您的排名。';

  @override
  String get arenaIsNotRated => '本锦标赛*不*计分，所以它*不*会影响您的排名。';

  @override
  String get arenaSomeRated => '有些锦标赛是计分的并会影响您的排名。';

  @override
  String get arenaHowAreScoresCalculated => '分数是如何计算的？';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '赢局的基础分数是2 分，平局的基础分数是1分，输局不得分。连续胜利两局将开始双倍计分，并以火焰图标作为提示。接下来的对局将继续双倍积分，直至出现负局。也就是说，在双倍计分的情况下一场赢局值 4 分，而一场平局值2分。输局仍然不得分。 \n\n例如两场胜利紧接着一场平局得 6 分： 2 + 2 + (2 x 1)。';

  @override
  String get arenaBerserk => '神速锦标赛';

  @override
  String get arenaBerserkAnswer => '如果棋手在棋局开始时点击“神速”按钮，他／她将损失一半的时间，但战胜该局将多得1分。\n\n如果时限设置包括加秒，那么启动神速会导致神速方加秒被取消。(唯一的例外是1+2, 在这个情况下启动神速会把神速方的时限变为1+0)。\n\n在零局时的棋局， (如0+1、0+2等) 神速功能被禁用。\n\n只有在棋局中起码走过7步棋的情况下启动神速才有加分。';

  @override
  String get arenaHowIsTheWinnerDecided => '赢家是如何决定的？';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => '在锦标赛时限结束时积分最多的玩家将成为获胜者。\n\n当两个或以上的玩家积分相同时，锦标赛将采取突破僵局制。';

  @override
  String get arenaHowDoesPairingWork => '棋手是怎么配对的？';

  @override
  String get arenaHowDoesPairingWorkAnswer => '在锦标赛开始时系统会根据棋手积分进行配对。当一局结束时请回到锦标赛主页。您会被与您锦标赛名次接近的棋手配对。这尽可降低棋手在主页的等待时间。然而您不一定会和锦标赛所有其他棋手下棋。\n\n为了下更多的棋局以得到更多的锦标赛积分请尽量快地下完每一盘棋并回到主页。';

  @override
  String get arenaHowDoesItEnd => '锦标赛如何结束？';

  @override
  String get arenaHowDoesItEndAnswer => '锦标赛有倒计时。当它到零的时候锦标赛名次不再变动，赢家就确定了。此时未下完的棋局必须下完但这些棋局不计入锦标赛分数。';

  @override
  String get arenaOtherRules => '其他重要规则';

  @override
  String get arenaThereIsACountdown => '第一次移动有时间限制。规定时间内未能采取行动将会转由对手操作。';

  @override
  String get arenaThisIsPrivate => '这是一个私人锦标赛';

  @override
  String arenaShareUrl(String param) {
    return '分享本链接让其他人加入本锦标赛：$param';
  }

  @override
  String arenaDrawStreak(String param) {
    return '连和场数：当棋手在竞技场中连续和棋时，只有第一次和棋会被计数，或是下着超过 $param 步的和局。连和场数只能被胜利打破，而不是输棋或和棋。';
  }

  @override
  String get arenaNoBerserkAllowed => '禁止使用狂战士弈法';

  @override
  String get arenaNoArenaStreaks => '无连胜奖励';

  @override
  String get arenaAveragePerformance => '平均表现';

  @override
  String get arenaAverageScore => '平均得分';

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
      other: '前 $count 次移动玩家并不会获得任何积分。',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看所有$count团队',
    );
    return '$_temp0';
  }

  @override
  String get coachAlphabetical => 'Alphabetical';

  @override
  String get contactContact => '联系';

  @override
  String get contactContactLishogi => '联系 Lishogi';

  @override
  String get coordinatesCoordinates => '坐标';

  @override
  String get coordinatesCoordinateTraining => '坐标训练';

  @override
  String coordinatesAverageScoreAsXY(String param1, String param2) {
    return '$param1方平均得分：$param2';
  }

  @override
  String get coordinatesKnowingTheShogiBoard => '了解棋盘坐标是一门很重要的将棋技能：';

  @override
  String get coordinatesMostShogiCourses => '所有将棋课程和练习都使用某种将棋符号。你可以从日语课程和西方课程之间挑选。';

  @override
  String get coordinatesTalkToYourShogiFriends => '这能让你更便捷地与棋友交谈，因为你们都懂这门“将棋语言”。';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '快速识别格子可以高效的分析对局。';

  @override
  String get coordinatesASquareNameAppears => '棋盘中间出现格子的名称之后，您必须点击正确的格子。在30秒内认出尽可能多的格子！';

  @override
  String get coordinatesStartTraining => '开始训练';

  @override
  String get learnLearnShogi => '学习将棋';

  @override
  String get learnByPlaying => '边学边玩！';

  @override
  String learnProgressX(String param) {
    return '进度：$param';
  }

  @override
  String get learnResetMyProgress => '重置我的进度';

  @override
  String get learnYouWillLoseAllYourProgress => '您的进度将被清空！';

  @override
  String get learnPlay => '开始吧！';

  @override
  String get learnShogiPieces => '将棋棋驹';

  @override
  String get learnTheIntroduction => '入门';

  @override
  String get learnIntroBasics => '让我们学习基础知识。';

  @override
  String get learnIntroIntro => '将棋之旅由此展开。';

  @override
  String get learnClickHereAfterYouveChosen => '在您选择了您喜欢的棋子设计后，点击此处。';

  @override
  String get learnChoosePieceDesign => '为了确保您能分辨棋子，请做好棋子设定。\n点击右上方的齿轮或您的用户名，再点击棋子设定。';

  @override
  String get learnPromotionZone => '在己方棋子出入敌阵（靠近对手的三段）时，可以选择是否升变。';

  @override
  String get learnSenteGoesFirst => '将棋先行方称先手，后行方称后手。先手有时用黑色表示，而后手则用白色。请作为先手下一步棋以继续。';

  @override
  String get learnIntroCompleteTwo => '你已经学会不少基础知识了！接下来我们一起学习棋子的移动方法。';

  @override
  String get learnTheRook => '飞车';

  @override
  String get learnItMovesInStraightLines => '走直线';

  @override
  String get learnRookIntro => '飞车很强大，你准备好掌握它了吗？';

  @override
  String get learnRookGoal => '点击飞车将它移动到星星上！';

  @override
  String get learnGrabAllTheStarsRemember => '吃掉所有的星星！记得看看棋盘之外。';

  @override
  String get learnRookPromotion => '飛車升变成龍王。别忘了走出升变区时也可以升变。';

  @override
  String get learnRookSummary => '飛車可以向上下左右随意移动。';

  @override
  String get learnDragonSummaryTwo => '成龙既可以像未升变的飞车一样移动，也可以斜向走一格，这使它加强了不少。';

  @override
  String get learnGrabAllTheStars => '吃掉所有的星星！';

  @override
  String get learnTheFewerMoves => '移动的次数越少，获得的分数越多！';

  @override
  String get learnRookComplete => '恭喜！你已经学会了如何运用飞车。';

  @override
  String get learnTheBishop => '角行';

  @override
  String get learnItMovesDiagonally => '它沿对角线方向移动';

  @override
  String get learnBishopIntro => '接下来我们学习如何移动角行！';

  @override
  String get learnEhThereIsNoPiece => '怎么回事？棋盘上怎么一枚棋子都没有？你看棋盘外面是什么——一枚角行！对面被你吃掉的棋子最后都会放在这里。你可以把它打回到棋盘里，然后像之前一样，吃掉所有星星。';

  @override
  String get learnBishopPromotion => '角行升变后更强，变成叫“龍馬”的子。';

  @override
  String get learnBishopSummary => '角行可以随意斜向移动。';

  @override
  String get learnHorseSummary => '龍馬可以像没变的角行走，但也可以向上下左右走一格。';

  @override
  String get learnBishopComplete => '恭喜！你已经成功学会了如何运用角行！';

  @override
  String get learnTheKing => '王将';

  @override
  String get learnTheMostImportantPiece => '最重要的棋子';

  @override
  String get learnKingIntro => '您是国王。若在战斗中阵亡，本场游戏就输了。';

  @override
  String get learnTheKingIsSlow => '玉将相当慢。';

  @override
  String get learnKingSummary => '玉将可以向任何方向走，但只能走一格。';

  @override
  String get learnKingComplete => '您会掌控统帅者了！';

  @override
  String get learnTheKnight => '桂马';

  @override
  String get learnItMovesInAnLShape => '他向 L 形走，但只向前！';

  @override
  String get learnKnightIntro => '给您一个挑战。桂馬是个。。。棘手的子。';

  @override
  String get learnKnightsHaveAFancyWay => '桂馬的跳动方是华丽的。';

  @override
  String get learnKnightSummary => '桂馬可以像 L 形向前跳，但只能向两格后一格左右。它的移动也不被其它子限制——它就会跳过它们。';

  @override
  String get learnPknightSummary => '成桂的走法跟桂馬一点都不相同，但您可以注意到它像金将行走一样，所以确保您充分了解金将。';

  @override
  String get learnKnightPromotion => '桂馬也可以升变。它的走法升变后有大变化，所以请注意。';

  @override
  String get learnKnightComplete => '恭喜！您已掌握了马。';

  @override
  String get learnThePawn => '步兵';

  @override
  String get learnItMovesForwardOnly => '前进！';

  @override
  String get learnPawnIntro => '步兵很弱小，但是潜力无限。';

  @override
  String get learnPawnsMoveOneSquareOnly => '步兵可以向前走一步，他们同样方式吃子。';

  @override
  String get learnPawnPromotion => '步兵也可以升变，升变后的移动方式和金将相同。';

  @override
  String get learnPawnComplete => '恭喜！步兵对你来说已没有问题了。';

  @override
  String get learnPawnSummary => '步兵倒是很好理解，勇往直前。';

  @override
  String get learnTokinSummary => '这种移动方式你应该已经很熟悉了。';

  @override
  String get learnTheLance => '香车';

  @override
  String get learnItMovesStraightForward => '只能前行。';

  @override
  String get learnLanceIntro => '明智地运用它。';

  @override
  String get learnLancesAreStraighforward => '一个劲往前走就是了，对你来说应该没什么难度。';

  @override
  String get learnLancePromotion => '香車升变后移动方法不一样，但您已经见过——与金将相同。';

  @override
  String get learnLanceSummary => '向前走，这很容易。';

  @override
  String get learnPlanceSummaryTwo => '成香（升变之后的香车）的行动方式与金将如出一辙。';

  @override
  String get learnLanceComplete => '太棒了！';

  @override
  String get learnTheGold => '金将';

  @override
  String get learnItMovesInAnyDirectionExceptDiagonallyBack => '除了斜后方，金将可以向任何方向移动一格。';

  @override
  String get learnGoldIntro => '金将的移动方式可能没法一下子记住，但是肯定难不倒你。';

  @override
  String get learnGoldDoesntPromote => '金将和玉将没法升变。';

  @override
  String get learnGoldSummary => '试着记住这些移动方法，许多移动方法在升变后有相同的移动方法。';

  @override
  String get learnGoldComplete => '恭喜！您做到了。';

  @override
  String get learnTheSilver => '银将';

  @override
  String get learnItMovesEitherForwardOrDiagonallyBack => '银将可以向前或向斜后方移动。';

  @override
  String get learnSilverIntro => '又一个不按常理移动的棋子，不过这是最后一个了。真的！';

  @override
  String get learnSilverPromotion => '银将升变后的移动方法与金将相同。';

  @override
  String get learnSilverSummary => '只要稍事联系，你肯定能记住这些移动方法。';

  @override
  String get learnPsilverSummary => '跟金将一样，这种移动方法以后会很常见。';

  @override
  String get learnSilverComplete => '恭喜！';

  @override
  String get learnFundamentals => '基础';

  @override
  String get learnCapture => '吃子';

  @override
  String get learnTakeTheEnemyPieces => '吃掉对方的棋子';

  @override
  String get learnCaptureIntro => '寻找对方没有保护的棋子并吃掉它们。';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => '吃掉对面的所有棋子！\n也千万别被对面吃掉。';

  @override
  String get learnCaptureComplete => '恭喜！你已经学会使用将棋驹进行对局了！';

  @override
  String get learnPieceDrops => '打入';

  @override
  String get learnReuseCapturedPieces => '把吃掉的棋子利用起来！';

  @override
  String get learnDropIntro => '跟以前一样，对面的子都吃掉，同时别被对面吃掉！';

  @override
  String get learnCapturedPiecesCanBeDropped => '你吃掉的棋子可以在你的回合被打回棋盘！';

  @override
  String get learnDropLimitations => '不能把棋子打在另一个子上，或者是把其打到无法行动的位置。被打到敌阵的棋子不能直接升变。\n把对面吃光！';

  @override
  String get learnYouCannotHaveTwoUnpromotedPawns => '同一行里不能同时存在两个未升变的步兵。';

  @override
  String get learnProtection => '保护';

  @override
  String get learnKeepYourPiecesSafe => '确保您的棋子安全';

  @override
  String get learnProtectionIntro => '请找到被对手威胁的棋子并保护它们。';

  @override
  String get learnProtectionComplete => '恭喜！每一个您因为保护而没有失去的棋子等同于一个您吃到的棋子。';

  @override
  String get learnEscape => '您的棋子有被吃掉的危险。请移开受到威胁的棋子。';

  @override
  String get learnNoEscape => '您的棋子无法逃脱,\n但是可以用别的棋子去保护。';

  @override
  String get learnMakeSureAllSafe => '保护好你的棋子！';

  @override
  String get learnDontForgetYouCanDropToDefend => '别忘了，你可以通过把棋子打入场内来防守！';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => '请不要让敌方吃掉\n任何不受保护的棋子。';

  @override
  String get learnCheckInOne => '一步将';

  @override
  String get learnAttackTheOpponentsKing => '攻击对手的王';

  @override
  String get learnCheckInOneIntro => '攻击对手的王是将军。对方必须应将。';

  @override
  String get learnCheckInOneGoal => '向对手的王\n一步将！';

  @override
  String get learnCheckInOneComplete => '恭喜！您成功地将对手将军，迫使对方应将。';

  @override
  String get learnOutOfCheck => '应将';

  @override
  String get learnDefendYourKing => '保护己方王将';

  @override
  String get learnOutOfCheckIntro => '您被将军了。您必须将王移开或用其他棋子来阻挡将军。';

  @override
  String get learnIfYourKingIsAttacked => '如果王将（玉将）被攻击，你就必须得优先解除它受到的威胁。';

  @override
  String get learnEscapeWithTheKing => '请将王将移开！';

  @override
  String get learnTheKingCannotEscapeButBlock => '王将无法移开，但您可以用其他棋子来阻挡将军。';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '可以通过吃掉攻击王将的敌子来应将。';

  @override
  String get learnGetOutOfCheck => '应将！';

  @override
  String get learnWatchOutForYourOpponentsReply => '注意观察你对手的行动！';

  @override
  String get learnOutOfCheckComplete => '恭喜！王将绝不能被吃掉，一定要保护好它！';

  @override
  String get learnMateInOne => '一步诘';

  @override
  String get learnDefeatTheOpponentsKing => '将死敌玉';

  @override
  String get learnMateInOneIntro => '对手无法应将时，你就赢下了这局。';

  @override
  String get learnToWinInShogi => '要赢下一局将棋，就要将死对面的王将。这在日语里被叫做「詰め」。';

  @override
  String get learnDropsCommonDeliverMate => '打入是很常见的将军方式。';

  @override
  String get learnAttackYourOpponentsKing => '请对敌玉进行将军使得对方无法应将。';

  @override
  String get learnChooseYourPieceCarefully => '小心选择你的棋子！';

  @override
  String get learnMateWithADroppedPawnIs => '在打入步兵的当下将死对方（打步诘，「打ち歩詰め」）在真实对局中是犯规的！';

  @override
  String get learnMateWithAPushedPawnIs => '而移动步兵造成将死就没问题了。';

  @override
  String get learnMateInOneComplete => '恭喜！这就是将棋赢局的方法！';

  @override
  String get learnIntermediate => '中级';

  @override
  String get learnBoardSetup => '序盘';

  @override
  String get learnHowTheGameStarts => '棋局是怎么开始的';

  @override
  String get learnBoardSetupIntro => '两军对峙，准备战斗。';

  @override
  String get learnThisIsTheInitialPosition => '这是每一盘将棋开局时的棋子摆法。\n请移动任意棋驹以继续。';

  @override
  String get learnFirstPlaceTheKing => '摆放棋子有两种传统顺序。这里演示的是职业棋手最为常用的大桥流。首先，把王将放到最后一排的最中间位置。\n';

  @override
  String get learnDropAGold => '在王将左侧摆放一枚金将，然后在右侧也同样摆放一枚金将。';

  @override
  String get learnThenPlaceASilver => '然后在左侧的金将外摆放银将，右侧同理。';

  @override
  String get learnDropTheKnights => '按照之前的方式，摆放桂马。你的对手会使用伊藤流继续摆放棋子。';

  @override
  String get learnDropTheLances => '接下来摆放香车。你的对手在摆放香车之前会从左至右依次摆放步兵。这就是伊藤流。';

  @override
  String get learnPlaceTheBishopThenRook => '把角行放在左边的桂马之前，然后把飞车放在右边的桂马之前。当然了，在真实的对局中，不用和对手同步摆放棋子。';

  @override
  String get learnPlaceThePawns => '最后，在第三行上，用同样的方法摆放步兵。这些圆圈会指示你。';

  @override
  String get learnPushingThe3rdPawn => '打开第三行、为角行清开道路是最常见的初手。打出这一步来继续。';

  @override
  String get learnBoardSetupComplete => '恭喜！您已经了解如何摆棋子。';

  @override
  String get learnRepetition => '千日手';

  @override
  String get learnFourfoldRepetitionIsADrawExcept => '同样手法循环四次将被视为平局，除非……';

  @override
  String get learnRepetitionIntro => '四次重复是平局，而四次重复王手则会被判负。';

  @override
  String get learnIfTheSamePositionOccurs => '在将棋中，如果双方以同样的着法重复四次，则自动被判为和局。这种情况叫千日手。接下来请下出不犯规的一着。';

  @override
  String get learnPerpetualCheckIsALoss => '但是，如果以重复的着法打出四次王手，则打出王手的一方会被判负。可你的对手却不知道！接下来请下出不犯规的一着。';

  @override
  String get learnBoardFlippedFindBestMove => '现在棋盘转过来了，最好的一步应该怎么走呢？';

  @override
  String get learnRepetitionComplete => '“王手千日手”判负是为了防止有人通过千日手强制和棋。';

  @override
  String get learnAdvanced => '进阶';

  @override
  String get learnPieceValue => '子力价值';

  @override
  String get learnEvaluatePieceStrength => '对子力进行估值';

  @override
  String get learnPieceValueIntroNew => '高机动性的棋子更有价值。\n王将的价值是无法度量的！丢掉王将就等于丢掉一局。';

  @override
  String get learnPawnsAreTheLeastValuable => '步兵是价值最低的棋子，其次是香车，而桂马的价值要更高一些。\n接下来吃掉最有价值的棋子。';

  @override
  String get learnKnightSilverGold => '桂马<银将<金将\n吃掉最有价值的棋子，但小心别被对面吃掉。';

  @override
  String get learnGoldBishopRook => '金将<角行<飞车\n吃掉最有价值的棋子。';

  @override
  String get learnTakeAllThePiecesStartingFromTheMost => '按照价值从高到低的顺序，吃掉场上所有棋子！';

  @override
  String get learnAnExchangeIs => '用己方的棋子为代价吃掉对方的棋子，称为交换。用银将换飞车和用金将换桂马，哪个比较合算？';

  @override
  String get learnTheOpponentJustGaveAway => '对手白送了你一枚大驹！你要吃掉吗？';

  @override
  String get learnYourKingsValueIsInfinite => '跟飞车比起来，王将可重要得多。接下来怎么走比较好呢？';

  @override
  String get learnTwoGeneralsAreBetter => '两枚金驹加起来的价值可能会超过一枚大驹。而香车和桂马加起来也可能比一枚金驹更有用。想办法用一枚角行吃下对手的两枚金驹。';

  @override
  String get learnRememberWhichPieceIsTheMostValuable => '你还记得价值最高的是哪枚棋子吗？';

  @override
  String get learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined => '王将自己的价值比其他所有棋驹加起来都高。牺牲自己的棋子来攻击对方王将也是可以接受的。但同时要注意保护好自己的王将！';

  @override
  String get learnWhatNext => '下一步';

  @override
  String get learnYouKnowHowToPlayShogi => '恭喜！你已经学会下将棋了！你还想更精进一步吗？';

  @override
  String get learnRegister => '注册';

  @override
  String get learnGetAFreeLishogiAccount => '创建一个免费的 Lishogi 账户';

  @override
  String get learnExerciseYourTacticalSkills => '磨砺你的棋艺';

  @override
  String get learnShogiResources => '将棋资料';

  @override
  String get learnCuratedShogiResources => '我们用心整理的将棋资料';

  @override
  String get learnPlayPeople => '对战棋手';

  @override
  String get learnOpponentsFromAroundTheWorld => '世界各地的对手';

  @override
  String get learnPlayMachine => '对战电脑';

  @override
  String get learnTestYourSkillsWithTheComputer => '测试一下自己的棋艺';

  @override
  String get learnLetsGo => '开始！';

  @override
  String learnStageX(String param) {
    return '阶段$param';
  }

  @override
  String get learnAwesome => '真不错！';

  @override
  String get learnExcellent => '非常好！';

  @override
  String get learnGreatJob => '干的好！';

  @override
  String get learnPerfect => '完美！';

  @override
  String get learnOutstanding => '优秀！';

  @override
  String get learnWayToGo => '太棒了！';

  @override
  String get learnYesYesYes => '这样才对！';

  @override
  String get learnYoureGoodAtThis => '你就是这块料！';

  @override
  String get learnNailedIt => '正确！';

  @override
  String get learnRightOn => '好极了！';

  @override
  String learnStageXComplete(String param) {
    return '阶段$param完成';
  }

  @override
  String get learnNext => '下一个';

  @override
  String get learnBackToMenu => '返回菜单';

  @override
  String get learnPuzzleFailed => '解题失败!';

  @override
  String get learnRetry => '重试';

  @override
  String get learnFailedToSaveScore => 'Failed to save your score';

  @override
  String get learnFailedToResetProgress => 'Failed to reset your progress';

  @override
  String get patronDonate => '捐赠';

  @override
  String get patronLishogiPatron => 'Lishogi 赞助者';

  @override
  String get patronBecomePatron => '成为 Lishogi 赞助者';

  @override
  String perfStatPerfStats(String param) {
    return '$param 战绩';
  }

  @override
  String get perfStatViewTheGames => '查看棋局';

  @override
  String get perfStatProvisional => '暂定';

  @override
  String get perfStatNotEnoughRatedGames => '因计分局不足而无法测定可靠的评级';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return '最新 $param 局后的变化:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return '积分偏差: $param';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return '偏差越低，表示积分越稳定。偏差高于 $param，积分将会被评为暂定。';
  }

  @override
  String get perfStatTotalGames => '棋局总数';

  @override
  String get perfStatRatedGames => '积分局数';

  @override
  String get perfStatTournamentGames => '锦标赛局数';

  @override
  String get perfStatBerserkedGames => '神速局数';

  @override
  String get perfStatTimeSpentPlaying => '弈棋总时间';

  @override
  String get perfStatAverageOpponent => '平均对手';

  @override
  String get perfStatVictories => '胜';

  @override
  String get perfStatDefeats => '负';

  @override
  String get perfStatDisconnections => '断线';

  @override
  String get perfStatNotEnoughGames => '棋局不足';

  @override
  String perfStatHighestRating(String param) {
    return '最高等级分: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return '最低等级分: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '自 $param1 至 $param2';
  }

  @override
  String get perfStatWinningStreak => '连胜';

  @override
  String get perfStatLosingStreak => '连败';

  @override
  String perfStatLongestStreak(String param) {
    return '最长纪录: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return '当前纪录: $param';
  }

  @override
  String get perfStatBestRated => '最佳胜利';

  @override
  String get perfStatWorstRated => '最差负败';

  @override
  String get perfStatGamesInARow => '连续对局';

  @override
  String get perfStatLessThanOneHour => '棋局间隔一个小时以内';

  @override
  String get perfStatMaxTimePlaying => '最长连续对局时间';

  @override
  String get perfStatNow => '现在';

  @override
  String get piecesPawn => '步';

  @override
  String get piecesLance => '香车';

  @override
  String get piecesKnight => '桂马';

  @override
  String get piecesSilver => '银将';

  @override
  String get piecesGold => '金将';

  @override
  String get piecesBishop => '角行';

  @override
  String get piecesRook => '飞车';

  @override
  String get piecesKing => '玉';

  @override
  String get piecesTokin => '成金';

  @override
  String get piecesPromotedlance => '成香';

  @override
  String get piecesPromotedknight => '成桂';

  @override
  String get piecesPromotedsilver => '成银';

  @override
  String get piecesHorse => '龙马';

  @override
  String get piecesDragon => '龙王';

  @override
  String get preferencesPreferences => '偏好设置';

  @override
  String get preferencesGameDisplay => '棋局显示';

  @override
  String get preferencesBoardLayout => '版面布局';

  @override
  String get preferencesDefaultBoardLayout => 'Default';

  @override
  String get preferencesClearHands => '隐藏手中的幽灵棋驹';

  @override
  String get preferencesHandsBackground => '在手中棋驹之后显示背景图像';

  @override
  String get preferencesPieceAnimation => '棋子动画';

  @override
  String get preferencesBoardHighlightsLastDests => '棋盘高亮 - 最近一次移动或打入';

  @override
  String get preferencesBoardHighlightsCheck => '棋盘高亮 - 王手';

  @override
  String get preferencesPieceDestinations => '棋子走到位置（有效着与预先走棋）';

  @override
  String get preferencesDropDestinations => '棋子打入位置（有效着与预先走棋）';

  @override
  String get preferencesBoardCoordinates => '棋盘坐标（A-H, 1-8）';

  @override
  String get preferencesMoveListWhilePlaying => '对局进行时显示可走着';

  @override
  String get preferencesColorName => '人类玩家使用的名称';

  @override
  String get preferencesDisplayTouchSquareOverlay => '在触摸屏设备上，为按钮添加方形高亮';

  @override
  String get preferencesZenMode => '禅意模式';

  @override
  String get preferencesDisplayBoardResizeHandle => '展示棋盘大小调整柄';

  @override
  String get preferencesOnlyOnInitialPosition => '仅初始局面';

  @override
  String get preferencesShogiClock => '将棋钟';

  @override
  String get preferencesTenthsOfSeconds => '显示十分之一秒';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '当剩余时间小于10秒';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '时间不足时声音提醒';

  @override
  String get preferencesGiveMoreTime => '给对方更多时间';

  @override
  String get preferencesGameBehavior => '对局行为';

  @override
  String get preferencesHowDoYouMovePieces => '您想通过什么方式走棋？';

  @override
  String get preferencesClickTwoSquares => '点起始位置和终止位置';

  @override
  String get preferencesDragPiece => '拖棋子';

  @override
  String get preferencesBothClicksAndDrag => '两者都行';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => '预先走棋（在对手的回合走棋）';

  @override
  String get preferencesTakebacksWithOpponentApproval => '悔棋（需要对手同意）';

  @override
  String get preferencesInCasualGamesOnly => '仅限于无积分对局';

  @override
  String get preferencesMoveConfirmation => '确认走棋';

  @override
  String get preferencesInCorrespondenceGames => '通信棋局';

  @override
  String get preferencesCorrespondenceAndUnlimited => '通信和无限';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '认输以及提出和棋需要确认';

  @override
  String get preferencesInputMovesWithTheKeyboard => '用键盘输入棋步';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => '在棋盘上滚动鼠标滚轮以查看回放';

  @override
  String get preferencesWesternNotation => '西式记谱法';

  @override
  String get preferencesJapaneseNotation => '日式记谱法';

  @override
  String get preferencesKitaoKawasakiNotation => '北尾—川崎记谱法';

  @override
  String get preferencesKifNotation => 'Kif 记谱法';

  @override
  String get preferencesYorozuyaNotation => 'Yorozuya notation';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '您的设置已保存。';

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
  String get puzzlePuzzleThemes => '主题';

  @override
  String get puzzleRecommended => '推荐';

  @override
  String get puzzlePhases => '阶段';

  @override
  String get puzzleMotifs => '战术';

  @override
  String get puzzleLengths => '长度';

  @override
  String get puzzleMates => '杀王';

  @override
  String get puzzleGoals => '目标';

  @override
  String get puzzleOrigin => '来源';

  @override
  String get puzzleDidYouLikeThisPuzzle => '你喜欢这个训练题吗？';

  @override
  String get puzzleVoteToLoadNextOne => '投票以加载下一题！';

  @override
  String puzzleYourPuzzleRatingX(String param) {
    return '本次解题的评分：$param';
  }

  @override
  String puzzleFindTheBestMoveForX(String param) {
    return '找出$param的最佳着';
  }

  @override
  String get puzzleToGetPersonalizedPuzzles => '获取个性化谜题';

  @override
  String puzzlePuzzleId(String param) {
    return '$param号训练题目';
  }

  @override
  String get puzzlePuzzleOfTheDay => '每日一题';

  @override
  String get puzzleClickToSolve => '点击解题';

  @override
  String get puzzleBestMove => '最佳着！';

  @override
  String get puzzleKeepGoing => '请继续……';

  @override
  String get puzzlePuzzleSuccess => '成功!';

  @override
  String get puzzlePuzzleComplete => '解题完成';

  @override
  String get puzzleNotTheMove => '不是最佳着法';

  @override
  String get puzzleTrySomethingElse => '尝试其他着法';

  @override
  String puzzleRatingX(String param) {
    return '积分：$param';
  }

  @override
  String get puzzleHidden => '隐藏';

  @override
  String puzzlePuzzleSource(String param) {
    return '来源：$param';
  }

  @override
  String get puzzleContinueTraining => '继续训练';

  @override
  String get puzzleDifficultyLevel => '难度';

  @override
  String get puzzleNormal => '一般';

  @override
  String get puzzleEasier => '容易';

  @override
  String get puzzleEasiest => '最容易';

  @override
  String get puzzleHarder => '更难';

  @override
  String get puzzleHardest => '最难';

  @override
  String get puzzleAddAnotherTheme => '添加新的主题';

  @override
  String get puzzleJumpToNextPuzzleImmediately => '解题后立即跳至下一个';

  @override
  String get puzzlePuzzleDashboard => '训练题仪表板';

  @override
  String get puzzlePuzzleDashboardSubtitle => '训练，分析，提高';

  @override
  String get puzzleImprovementAreas => '进步范围';

  @override
  String get puzzleImprovementAreasSubtitle => '训练这些主题来提升你的表现！';

  @override
  String get puzzleStrengths => '长处';

  @override
  String get puzzleStrengthsSubtitle => '你最擅长这些主题';

  @override
  String get puzzleHistory => '解题历史';

  @override
  String get puzzleSolved => '成功';

  @override
  String get puzzleFailed => '失败';

  @override
  String get puzzleFromMyGames => '来自于我的对局';

  @override
  String get puzzleLookupOfPlayer => '从其他玩家的对局中发掘题目';

  @override
  String puzzleFromXGames(String param) {
    return '来自 $param 对局的题目';
  }

  @override
  String get puzzleSubmissions => '谜题提交';

  @override
  String get puzzleSearchPuzzles => '搜索题目';

  @override
  String puzzleFromXGamesFound(String param1, String param2) {
    return '从 $param2 找到了 $param1 个题目';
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
      other: '已被尝试$count次',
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
  String get puzzleThemeAdvantage => '优势';

  @override
  String get puzzleThemeAdvantageDescription => '抓紧获取优势的良机。';

  @override
  String get puzzleThemeCrushing => '压倒性优势';

  @override
  String get puzzleThemeCrushingDescription => '发现对手的失误以获得压倒性的优势。';

  @override
  String get puzzleThemeEquality => '均势';

  @override
  String get puzzleThemeEqualityDescription => '将败势的局面逆转而返回和棋或均势。';

  @override
  String get puzzleThemeEndgame => '残局';

  @override
  String get puzzleThemeEndgameDescription => '对局最后阶段的战术。';

  @override
  String get puzzleThemeFork => '捉双';

  @override
  String get puzzleThemeForkDescription => '当一个棋子同时攻击对方的两个棋子。';

  @override
  String get puzzleThemeLong => '长谜题';

  @override
  String get puzzleThemeLongDescription => '五步胜。';

  @override
  String get puzzleThemeMate => '杀王';

  @override
  String get puzzleThemeMateDescription => '漂亮地收拾棋局。';

  @override
  String get puzzleThemeMateIn1 => '一步杀';

  @override
  String get puzzleThemeMateIn1Description => '一步之内实现杀棋。';

  @override
  String get puzzleThemeMateIn3 => '三步杀';

  @override
  String get puzzleThemeMateIn3Description => '三步之内实现杀棋。';

  @override
  String get puzzleThemeMateIn5 => '五步杀';

  @override
  String get puzzleThemeMateIn5Description => '五步之内实现杀棋。';

  @override
  String get puzzleThemeMateIn7 => '七步杀';

  @override
  String get puzzleThemeMateIn7Description => '七步之内实现杀棋。';

  @override
  String get puzzleThemeMateIn9 => '九步杀以上';

  @override
  String get puzzleThemeMateIn9Description => '指出很长的一套杀棋着法。';

  @override
  String get puzzleThemeMiddlegame => '中盘';

  @override
  String get puzzleThemeMiddlegameDescription => '对局第二阶段的战术。';

  @override
  String get puzzleThemeOneMove => '一步谜题';

  @override
  String get puzzleThemeOneMoveDescription => '只有一步长的谜题。';

  @override
  String get puzzleThemeOpening => '开局';

  @override
  String get puzzleThemeOpeningDescription => '对局第一阶段的战术。';

  @override
  String get puzzleThemePin => '牵制';

  @override
  String get puzzleThemePinDescription => '一种涉及牵制的策略，一个棋子不能移动否则背后更高价值棋子将被攻击。';

  @override
  String get puzzleThemeSacrifice => '弃子';

  @override
  String get puzzleThemeSacrificeDescription => '涉及在短期内弃子的策略，以便在强制执行一系列着法后再次获得优势。';

  @override
  String get puzzleThemeShort => '短谜题';

  @override
  String get puzzleThemeShortDescription => '三步胜。';

  @override
  String get puzzleThemeHealthyMix => '综合训练';

  @override
  String get puzzleThemeHealthyMixDescription => '每个主题中选取一些。您不知道会出现什么，因此得时刻打起精神！ 就像在真实游戏中一样。';

  @override
  String get puzzleThemeTsume => '诘将棋';

  @override
  String get puzzleThemeTsumeDescription => '将死对手。每步棋必须打将（王手）。';

  @override
  String get puzzleThemeStrikingPawn => '叩步（叩きの歩）';

  @override
  String get puzzleThemeStrikingPawnDescription => '把步兵打入在敌子的正前方以威胁它。';

  @override
  String get puzzleThemeJoiningPawn => '继步（継ぎ歩）';

  @override
  String get puzzleThemeJoiningPawnDescription => '在敌子的正前方弃兵的一种战术。';

  @override
  String get puzzleThemeEdgeAttack => '端攻';

  @override
  String get puzzleThemeEdgeAttackDescription => '涉及攻击对方一路或九路的战术。';

  @override
  String get puzzleThemeVeryLong => '超长谜题';

  @override
  String get puzzleThemeVeryLongDescription => '七步胜以上。';

  @override
  String get puzzleThemeLishogiGames => '取于lishogi对局';

  @override
  String get puzzleThemeLishogiGamesDescription => '从在lishogi平台上的对局抽取而产生的训练题。';

  @override
  String get puzzleThemeOtherSources => '来自外部';

  @override
  String get puzzleThemeOtherSourcesDescription => '非常感谢所有提供或允许lishogi使用这些训练题的慷慨贡献者！';

  @override
  String get searchSearch => '搜索';

  @override
  String get settingsSettings => '设置';

  @override
  String get settingsCloseAccount => '删除帐户';

  @override
  String get settingsClosingIsDefinitive => '删除账号是不可回退的决定。您真的确定吗？';

  @override
  String get settingsCantOpenSimilarAccount => '注册一个新账号与目前账号只有大小写差别是不允许。';

  @override
  String get settingsChangedMindDoNotCloseAccount => '我改主意了，不要关闭帐号';

  @override
  String get settingsCloseAccountExplanation => '您确定要删除您的账号？删除账号是一个不可回退的决定。 您将再也不能使用此账号登录。';

  @override
  String get settingsThisAccountIsClosed => '此帐户已被关闭。';

  @override
  String get shogi => '将棋';

  @override
  String get playWithAFriend => '和朋友下棋';

  @override
  String get playWithTheMachine => '和电脑下棋';

  @override
  String get playOtherPlayers => 'Play other players';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '邀人下棋，请分享这个网址';

  @override
  String get gameOver => '棋局结束';

  @override
  String get waitingForOpponent => '等待对手';

  @override
  String get waiting => '等待中';

  @override
  String get yourTurn => '你的回合';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return '击败了等级$param2的$param1';
  }

  @override
  String get level => '级别';

  @override
  String levelX(String param) {
    return '等级$param';
  }

  @override
  String get toggleTheChat => '聊天开关';

  @override
  String get chat => '聊天';

  @override
  String get page => '页面';

  @override
  String get resign => '认输';

  @override
  String get checkmate => '将死';

  @override
  String get stalemate => '逼和';

  @override
  String get resignation => 'Resignation';

  @override
  String get check => '将军';

  @override
  String get impasse => '死局';

  @override
  String get repetition => '重复';

  @override
  String get perpetualCheck => '千日手';

  @override
  String get royalsLost => '王将和太子均被吃';

  @override
  String get bareKing => '裸玉';

  @override
  String get lionCaptured => 'The lion was captured';

  @override
  String get tryRule => 'Try rule';

  @override
  String get illegalMove => 'Illegal move';

  @override
  String xPlayedY(String param1, String param2) {
    return '$param1 玩过 $param2';
  }

  @override
  String xIsPlayingY(String param1, String param2) {
    return '$param1 正在玩 $param2';
  }

  @override
  String xWon(String param) {
    return '$param 胜！';
  }

  @override
  String xLost(String param) {
    return '$param 负！';
  }

  @override
  String get gameWasDraw => '平局！';

  @override
  String get winnerIsNotYetDecided => '尚未决出胜者。';

  @override
  String get gote => '后手';

  @override
  String get white => '白方';

  @override
  String get sente => '先手';

  @override
  String get black => '黑方';

  @override
  String get shitate => '下手';

  @override
  String get uwate => '上手';

  @override
  String get randomColor => '随机选色';

  @override
  String get createAGame => '创建对局';

  @override
  String xIsVictorious(String param) {
    return '$param 胜利';
  }

  @override
  String youPlayAsX(String param) {
    return '你是$param';
  }

  @override
  String get itsYourTurn => '轮到你了！';

  @override
  String get cheatDetected => '检测到作弊';

  @override
  String get newOpponent => '新对手';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '你的对手想和你再玩一局';

  @override
  String get joinTheGame => '加入对局';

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
    return '为$param';
  }

  @override
  String get opponentLeftChoices => '你的对手可能已离开棋局。你可以宣布胜利，和棋，或继续等待。';

  @override
  String get forceResignation => '宣布胜利';

  @override
  String get forceDraw => '和棋';

  @override
  String get talkInChat => '聊天请注意文明用语。';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get noTeamAdsInChat => 'Please don\'t advertise teams in the chat.';

  @override
  String get voiceChat => 'Voice chat';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => '第一个访问此网址的人将与你下棋。';

  @override
  String xResigned(String param) {
    return '$param 投子认负';
  }

  @override
  String xLeftTheGame(String param) {
    return '$param 离开了对局';
  }

  @override
  String xDidntMove(String param) {
    return '$param 没有走棋';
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
  String get requestAComputerAnalysis => '请求电脑分析';

  @override
  String get computerAnalysis => '电脑分析';

  @override
  String get computerAnalysisAvailable => '电脑分析可用';

  @override
  String get analysis => '分析面板';

  @override
  String get analysisDescription => '在互动式将棋盘上分析将棋落子位置及其变化';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get serverAnalysis => '在线分析';

  @override
  String get usingServerAnalysis => '正在使用服务器分析';

  @override
  String get loadingEngine => '引擎载入中...';

  @override
  String get engineFailedToLoad => 'Engine failed to load';

  @override
  String get cloudAnalysis => '云分析';

  @override
  String get localAnalysis => '本地分析';

  @override
  String get goDeeper => '深入分析';

  @override
  String get showThreat => '显示威胁';

  @override
  String get inLocalBrowser => '在本地浏览器';

  @override
  String get toggleLocalEvaluation => '切换到本地分析';

  @override
  String get promoteVariation => '提升变着';

  @override
  String get makeMainLine => '做为主线';

  @override
  String get deleteFromHere => '从此处开始删除';

  @override
  String get forceVariation => '强制变着';

  @override
  String get move => '走棋';

  @override
  String get capture => '吃子';

  @override
  String get close => '关闭';

  @override
  String get unknown => '结局未知';

  @override
  String averageRatingX(String param) {
    return '平均积分：$param';
  }

  @override
  String get noGameFound => '没找到符合要求的棋局';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get returnToHomepage => 'Return to homepage';

  @override
  String get kif => 'KIF';

  @override
  String get csa => 'CSA';

  @override
  String get importKif => '导入KIF';

  @override
  String get importCsa => '导入CSA';

  @override
  String get delete => '删除';

  @override
  String get deleteThisImportedGame => '删除此导入的棋局？';

  @override
  String get replayMode => '回放模式';

  @override
  String get realtimeReplay => '实时回放';

  @override
  String get byCPL => '按CPL';

  @override
  String get bestMoveArrow => '箭头指示最佳着';

  @override
  String get evaluationGauge => '估值函数表';

  @override
  String get multipleLines => '多线搜索';

  @override
  String get cpus => 'CPU';

  @override
  String get memory => '内存';

  @override
  String get infiniteAnalysis => '无限分析';

  @override
  String get removesTheDepthLimit => '取消深度限制，使您的电脑发热';

  @override
  String get blunder => '漏着';

  @override
  String get blunders => '漏着';

  @override
  String get mistake => '错着';

  @override
  String get mistakes => '错着';

  @override
  String get inaccuracy => '轻微失误';

  @override
  String get inaccuracies => '轻微失误';

  @override
  String get moveTimes => '走棋时间';

  @override
  String get flipBoard => '翻转棋盘';

  @override
  String get offerDraw => '提出和棋';

  @override
  String get offerAdjournment => '提出暂停';

  @override
  String get offerResumption => 'Offer resumption';

  @override
  String get acceptResumption => 'Accept resumption';

  @override
  String get draw => '和棋';

  @override
  String get gameAdjourned => '棋局已暂停';

  @override
  String get gameResumed => '棋局已恢复';

  @override
  String get currentGames => '当前对局';

  @override
  String get viewInFullSize => '放大观看';

  @override
  String get logOut => '登出';

  @override
  String get signIn => '登录';

  @override
  String get youNeedAnAccountToDoThat => '请登录以完成该操作';

  @override
  String get signUp => '注册';

  @override
  String get computersAreNotAllowedToPlay => '电脑与电脑辅助棋手不允许参加对弈。下棋时，请不要从国际象棋引擎、数据库或其他棋手得到帮助。另外，强烈建议您不要创建备用账号。过度使用多余的账号会导致账号被封禁。';

  @override
  String get games => '棋局';

  @override
  String get forum => '论坛';

  @override
  String get forumDescription => '将棋相关讨论，以及对 Lishogi 开发的反馈。';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1发文：$param2';
  }

  @override
  String get latestForumPosts => '最新论坛帖子';

  @override
  String get players => '棋手';

  @override
  String get friends => '棋友';

  @override
  String get discussions => '讨论组';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get minutesPerSide => '每方分钟数';

  @override
  String get variant => '变体';

  @override
  String get variants => '变体';

  @override
  String get timeControl => '时间限制';

  @override
  String get realTime => '实时棋局';

  @override
  String get correspondence => '非实时棋局';

  @override
  String get daysPerTurn => '每步允许天数';

  @override
  String get oneDay => '1 天';

  @override
  String get time => '时间限制';

  @override
  String get rating => '积分';

  @override
  String get ratingStats => '积分数据';

  @override
  String get username => '用户名';

  @override
  String get usernameOrEmail => '用户名 / 邮箱';

  @override
  String get changeUsername => '更改用户名';

  @override
  String get changeUsernameNotSame => '只能更改字母大小写。例如，将“johndoe”改为“JohnDoe”。';

  @override
  String get changeUsernameDescription => '更改用户名。注意只能更改一次，之后只能更改用户名字母的大小写。';

  @override
  String get password => '密码';

  @override
  String get changePassword => '更改密码';

  @override
  String get changeEmail => '更改电子邮件地址';

  @override
  String get email => '电子邮箱';

  @override
  String get passwordReset => '密码重置';

  @override
  String get loginByEmail => '通过邮箱登陆';

  @override
  String get rank => '排名';

  @override
  String get rankGrade => 'Rank';

  @override
  String rankX(String param) {
    return '排名：$param';
  }

  @override
  String get gamesPlayed => '棋局';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => '取消';

  @override
  String get start => 'Start';

  @override
  String get timeOut => '超时';

  @override
  String get drawOfferSent => '和棋请求已发送';

  @override
  String get drawOfferAccepted => '对方同意和棋';

  @override
  String get drawOfferCanceled => '和棋请求已取消';

  @override
  String get adjournmentOfferSent => '已发送休战邀请';

  @override
  String get adjournmentOfferCanceled => '休战邀请已取消';

  @override
  String get adjournmentOfferAccepted => '休战邀请已接受';

  @override
  String get resumptionOfferSent => 'Resumption offer sent';

  @override
  String get resumptionOfferCanceled => 'Resumption offer cancelled';

  @override
  String xOffersDraw(String param) {
    return '$param 提议和棋';
  }

  @override
  String xDeclinesDraw(String param) {
    return '$param 拒绝和棋';
  }

  @override
  String get yourOpponentOffersADraw => '你的对手提出和棋';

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
  String get makeASealedMove => '下一步棋，在对局恢复后会自动生效';

  @override
  String get waitingForASealedMove => '等待对手下封手前最后一步';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒绝';

  @override
  String get playingRightNow => '正在对局';

  @override
  String get eventInProgress => '正在进行';

  @override
  String get finished => '已结束';

  @override
  String finishesX(String param) {
    return '结束：$param';
  }

  @override
  String get abortGame => '中止本局';

  @override
  String get gameAborted => '棋局已中止';

  @override
  String get rules => 'Rules';

  @override
  String get standard => '标准将棋';

  @override
  String get minishogi => '小将棋';

  @override
  String get chushogi => '中将棋';

  @override
  String get annanshogi => '安南将棋';

  @override
  String get kyotoshogi => '京都将棋';

  @override
  String get checkshogi => '诘将棋';

  @override
  String get dobutsu => 'Dobutsu';

  @override
  String get standardDescription => '将棋的标准规则';

  @override
  String get minishogiDescription => '规则与本将棋相同，但是使用了较小的5*5棋盘';

  @override
  String get chushogiDescription => '历史上最受欢迎的将棋变种，使用12*12的棋盘';

  @override
  String get kyotoshogiDescription => '将棋的现代变种，使用5*5的棋盘，有多种独特的棋子变换。';

  @override
  String get annanshogiDescription => '本将棋的相似变体，其中的棋子走法与正后邻格的己方棋子相同（如有）。';

  @override
  String get checkshogiDescription => '先将死对方即可取胜，与标准将棋无异。';

  @override
  String get dobutsuDescription => 'A beginner-friendly shogi variant on a very small board';

  @override
  String get unlimited => '无限时间';

  @override
  String get mode => '模式';

  @override
  String get casual => '休闲';

  @override
  String get rated => '排位';

  @override
  String get casualTournament => '休闲';

  @override
  String get ratedTournament => '排位';

  @override
  String get rematch => '重赛';

  @override
  String get rematchOfferSent => '重赛请求已发送';

  @override
  String get rematchOfferAccepted => '重赛请求已接受';

  @override
  String get rematchOfferCanceled => '重赛请求已取消';

  @override
  String get rematchOfferDeclined => '重赛请求被拒绝';

  @override
  String get viewRematch => '观看重赛';

  @override
  String get confirmMove => '确认步着';

  @override
  String get play => '下棋';

  @override
  String get inbox => '收件箱';

  @override
  String get streamerManager => 'Streamer 管理';

  @override
  String get coachManager => '教练管理';

  @override
  String get chatRoom => '聊天室';

  @override
  String get loginToChat => '聊天请登录';

  @override
  String get youHaveBeenTimedOut => '您暂时被禁言。';

  @override
  String get composeMessage => '撰写信息';

  @override
  String get subject => '主题';

  @override
  String get send => '发送';

  @override
  String get incrementInSeconds => '步时';

  @override
  String get byoyomiInSeconds => '读秒秒数';

  @override
  String get numberOfPeriods => '读秒次数';

  @override
  String get freeOnlineShogi => '免费在线象棋';

  @override
  String get exportGames => '导出棋局';

  @override
  String get export => '导出';

  @override
  String get ratingRange => '对方积分范围';

  @override
  String get thisAccountViolatedTos => '该账户违反了Lishogi服务条款';

  @override
  String get proposeATakeback => '请求悔棋';

  @override
  String get takebackPropositionSent => '悔棋请求已发送';

  @override
  String get takebackPropositionDeclined => '悔棋请求被拒绝';

  @override
  String get takebackPropositionAccepted => '同意悔棋';

  @override
  String get takebackPropositionCanceled => '悔棋请求已取消';

  @override
  String get yourOpponentProposesATakeback => '对手请求悔棋';

  @override
  String get bookmarkThisGame => '收藏此棋局';

  @override
  String get tournament => '锦标赛';

  @override
  String get tournamentLeaderboard => '锦标赛排行榜';

  @override
  String get tournaments => '锦标赛';

  @override
  String get myTournaments => 'My tournaments';

  @override
  String get tournamentPoints => '锦标赛积分';

  @override
  String get viewTournament => '观看锦标赛';

  @override
  String get backToTournament => '回到锦标赛主页';

  @override
  String get thematic => '从常见开局开始的锦标赛';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return '您的$param积分是暂时的';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '您的 $param1 积分 ($param2) 过高';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '您本周最高 $param1 积分 ($param2) 过高';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '您的 $param1 积分 ($param2) 过低';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2积分必须至少$param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '$param2积分不能超过$param1';
  }

  @override
  String mustBeInTeam(String param) {
    return '您必须属于 $param 队';
  }

  @override
  String youAreNotInTeam(String param) {
    return '您不属于 $param 队';
  }

  @override
  String get backToGame => '返回棋局';

  @override
  String get siteDescription => '免费在线将棋平台。简洁界面上下棋。免注册，无广告，无需插件。与电脑，朋友或随机对一局。';

  @override
  String get shogiDescription => '将军棋是一种双人战略棋盘游戏，在日本已经有几个世纪的历史。它通常被称为 \"日本象棋\"。';

  @override
  String learnShogiHereX(String param) {
    return '如果你不熟悉象棋的规则，请查看 - $param。';
  }

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1加入$param2队';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1组建$param2队';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param 开始直播';
  }

  @override
  String get averageElo => '平均积分';

  @override
  String get location => '位置';

  @override
  String get filterGames => '筛选棋局';

  @override
  String get reset => '重置';

  @override
  String get apply => '应用';

  @override
  String get save => '保存';

  @override
  String get leaderboard => '排行榜';

  @override
  String get leaderboards => '排行榜';

  @override
  String get bestPlayersInVariousCategories => '不同分类中的顶级棋手';

  @override
  String topXPlayersInY(String param1, String param2) {
    return '$param2前$param1强，据评分排序';
  }

  @override
  String get pasteTheKifCsaStringHere => '在此处粘贴KIF或CSA字串';

  @override
  String get orUploadKifCsaFile => 'Or upload a KIF/CSA file';

  @override
  String get fromPosition => '自定义局面';

  @override
  String get continueFromHere => '从此处继续下棋';

  @override
  String get toStudy => '研究';

  @override
  String get importGame => '导入棋局';

  @override
  String get importCategory => 'Import';

  @override
  String get importedGame => '对局已导入。';

  @override
  String importedByX(String param) {
    return 'Imported by $param';
  }

  @override
  String get importGameKifCsaExplanation => '粘贴KIF或者CSA棋谱后可重放棋局、使用电脑分析、使用对局聊天室以及获得通往本局的链接。';

  @override
  String get thisIsAShogiCaptcha => '这是一个将棋验证码。';

  @override
  String get clickOnTheBoardToMakeYourMove => '点击棋盘走棋来证明你是人类。';

  @override
  String get captcha_fail => '请解答将棋验证码。';

  @override
  String get notACheckmate => '沒有将死';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param一步将死';
  }

  @override
  String get retry => '重试';

  @override
  String get reconnecting => '重新连接中';

  @override
  String get noFriendsOnline => '没有好友在线';

  @override
  String get favoriteOpponents => '收藏的对手';

  @override
  String get follow => '关注';

  @override
  String get following => '已关注';

  @override
  String get followingList => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => '取消关注';

  @override
  String get block => '加入黑名单';

  @override
  String get blocked => '已加入黑名单';

  @override
  String get unblock => '移出黑名单';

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
    return '$param1开始关注$param2';
  }

  @override
  String get more => '更多';

  @override
  String get memberSince => '注册日期';

  @override
  String lastSeenActive(String param) {
    return '最近登录$param';
  }

  @override
  String get challengeToPlay => '挑战';

  @override
  String get viewChallenge => 'View challenge';

  @override
  String get noChallenges => 'No challenges';

  @override
  String get player => '棋手';

  @override
  String get list => '列表';

  @override
  String get graph => '图表';

  @override
  String get openTournaments => '公开锦标赛';

  @override
  String get duration => '持续时间';

  @override
  String get winner => '获胜者';

  @override
  String get standing => '名次';

  @override
  String get createANewTournament => '建立新的锦标赛';

  @override
  String get tournamentCalendar => '锦标赛日程表';

  @override
  String get conditionOfEntry => '参赛条件：';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get safeTournamentName => '为锦标赛提出一个无争议的名称。';

  @override
  String get inappropriateNameWarning => '即使只有一点点违规的内容都可能导致您的帐号被封禁。';

  @override
  String get emptyTournamentAnimalName => 'Leave empty to name the tournament after a random animal.';

  @override
  String get makePrivateTournament => '设置比赛私有，并用密码限制访问';

  @override
  String get join => '参与锦标赛';

  @override
  String get askToJoin => 'Ask to join';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get pause => '暂停';

  @override
  String get denied => 'Denied';

  @override
  String get withdraw => '退出锦标赛';

  @override
  String get points => '分数';

  @override
  String get wins => '胜';

  @override
  String get losses => '负';

  @override
  String get tournamentPairingsAreNowClosed => '本锦标赛已不再产生新的对局';

  @override
  String standByX(String param) {
    return '$param请做好准备，您马上就要开始对局了！';
  }

  @override
  String get waitingForPlayersToPair => 'Waiting for more players to start pairing...';

  @override
  String get youArePlaying => '您已加入本锦标赛！';

  @override
  String get winRate => '胜率';

  @override
  String get berserkRate => '快棋率';

  @override
  String get performance => '表现评分';

  @override
  String get tournamentComplete => '锦标赛结束';

  @override
  String get movesPlayed => '步数';

  @override
  String xWins(String param) {
    return '$param胜利';
  }

  @override
  String get draws => '和棋';

  @override
  String get averageOpponent => '对手平均积分';

  @override
  String get boardEditor => '棋盘编辑器';

  @override
  String get editorDescription => '加载棋局，或在棋盘编辑器上自定义棋驹位置';

  @override
  String get handicaps => '让子';

  @override
  String get handicap => '让子';

  @override
  String get startPosition => '起始局面';

  @override
  String get clearBoard => '清空棋盘';

  @override
  String fillXHand(String param) {
    return '$param手诘将棋';
  }

  @override
  String get isPrivate => '私人锦标赛';

  @override
  String reportXToModerators(String param) {
    return '举报$param';
  }

  @override
  String gameCompletionRate(String param) {
    return '棋局完成率：$param';
  }

  @override
  String get profile => '个人资料';

  @override
  String get editProfile => '编辑个人资料';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get biography => '个人简介';

  @override
  String get country => '国家与地区';

  @override
  String get socialMediaLinks => '社交媒体链接';

  @override
  String get watchLishogiTV => '观看 Lishogi 直播';

  @override
  String get watchLishogiTVDescription => '坐好，放松，在 Lishogi TV 上观赏顶级 Lishogi 棋手对弈。';

  @override
  String get previouslyOnLishogiTV => '过去的 Lishogi 直播';

  @override
  String get onlinePlayers => '在线棋手';

  @override
  String get onlineBots => '在线机器人';

  @override
  String get activePlayers => '活跃棋手';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '注意，此棋局是积分赛，但是不计时！';

  @override
  String get goodMove => '好棋';

  @override
  String get brilliantMove => 'Brilliant move';

  @override
  String get bestMove => '最佳着！';

  @override
  String get success => '解题成功';

  @override
  String get thankYou => '谢谢！';

  @override
  String fromGameLink(String param) {
    return '来自对局$param';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => '走棋后自动进入下一盘棋';

  @override
  String get autoSwitch => '自动切换';

  @override
  String get puzzles => '训练题';

  @override
  String get reportPuzzle => 'Report puzzle';

  @override
  String get reportPuzzleReason => 'Why should the puzzle be removed?';

  @override
  String get tournamentWinners => '锦标赛赢家';

  @override
  String get name => '名称';

  @override
  String get description => '描述';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get help => '帮助：';

  @override
  String get createANewTopic => '创建一个新主题';

  @override
  String get yourTeamBoards => '团队讨论版';

  @override
  String get topics => '主题';

  @override
  String get posts => '帖子';

  @override
  String get lastPost => '最后一帖';

  @override
  String get replies => '回复';

  @override
  String get replyToThisTopic => '回复主题';

  @override
  String get reply => '回复';

  @override
  String get message => '信息';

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
  String get createTheTopic => '创建主题';

  @override
  String get reportAUser => '举报用户';

  @override
  String get user => '用户';

  @override
  String get reason => '原因';

  @override
  String get whatIsIheMatter => '举报原因？';

  @override
  String get cheat => '作弊';

  @override
  String get insult => '侮辱';

  @override
  String get troll => '捣乱';

  @override
  String get other => '其他';

  @override
  String get reportDescriptionHelp => '请附上棋局链接解释该用户的行为问题。例如如果您怀疑某用户作弊，请不要只说 “他／她作弊”。请解释为什么您认为他／她作弊。如果您用英语举报一个用户我们将会更快作出答复。';

  @override
  String get error_provideOneCheatedGameLink => '请提供至少一局作弊的棋局的链接。';

  @override
  String by(String param) {
    return '来自$param';
  }

  @override
  String get thisTopicIsNowClosed => '本主题已关闭。';

  @override
  String get notes => '备注';

  @override
  String get typePrivateNotesHere => '输入关于该用户的个人备注';

  @override
  String get writeAPrivateNoteAboutThisUser => '给这位用户悄悄写个备注吧';

  @override
  String get noNoteYet => '还没有备注';

  @override
  String get invalidUsernameOrPassword => '用户名或密码错误';

  @override
  String get incorrectPassword => '密码错误';

  @override
  String get invalidAuthenticationCode => '无效的验证码';

  @override
  String get emailMeALink => '通过电子邮件给我发送链接';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPassword => '新密码';

  @override
  String get newPasswordAgain => '重复新密码';

  @override
  String get clockInitialTime => '起始时限';

  @override
  String get clockIncrement => '加秒';

  @override
  String get clockByoyomi => '棋钟读秒';

  @override
  String get privacy => '隐私';

  @override
  String get letOtherPlayersFollowYou => '允许其他用户关注';

  @override
  String get letOtherPlayersChallengeYou => '允许其他玩家挑战';

  @override
  String get letOtherPlayersInviteYouToStudy => '允许其他用户邀请您参加研讨';

  @override
  String get sound => '声音';

  @override
  String get none => '无';

  @override
  String get fast => '快';

  @override
  String get normal => '普通';

  @override
  String get slow => '慢';

  @override
  String get compact => '精简视图';

  @override
  String get insideTheBoard => '棋盘内';

  @override
  String get outsideTheBoard => '棋盘外';

  @override
  String get edgeOfTheBoard => '棋盘边缘';

  @override
  String get onSlowGames => '在慢棋时';

  @override
  String get always => '总是';

  @override
  String get never => '从不';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1参加$param2';
  }

  @override
  String get victory => '胜';

  @override
  String get youWon => '你赢了';

  @override
  String get defeat => '败';

  @override
  String get youLost => '你输了';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '在 $param3 中战$param1对手 $param2';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '在 $param3 中战$param1对手 $param2';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '在 $param3 中与对手 $param2 $param1';
  }

  @override
  String get timeline => '时间线';

  @override
  String get starting => '开始时间：';

  @override
  String get ending => 'Ending:';

  @override
  String get allInformationIsPublicAndOptional => '所有资料是公开且可选填的。';

  @override
  String get biographyDescription => '说说你自己，你的兴趣，你喜欢的开局，棋局，棋手。。。';

  @override
  String get listBlockedPlayers => '显示黑名单';

  @override
  String get human => '人类';

  @override
  String get bots => '机器人';

  @override
  String get computer => '电脑';

  @override
  String get side => '方';

  @override
  String get clock => '时钟';

  @override
  String get opponent => '对手';

  @override
  String get learnMenu => '学棋';

  @override
  String get studyMenu => '研讨';

  @override
  String get community => '社区';

  @override
  String get tools => '工具';

  @override
  String get increment => '加秒';

  @override
  String get byoyomi => '读秒';

  @override
  String get periods => '读秒次数';

  @override
  String get error_required => '本项必填';

  @override
  String get error_email => '该电子邮件地址无效。';

  @override
  String get error_email_acceptable => '该电子邮件地址不被接受。';

  @override
  String get error_email_unique => '该电子邮件地址已被使用。';

  @override
  String get error_email_different => '这是你当前的电子邮件地址';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return '允许积分范围±$param';
  }

  @override
  String get onlyFriends => '只允许朋友';

  @override
  String get menu => '菜单';

  @override
  String tpTimeSpentPlaying(String param) {
    return '花在下棋上的时间：$param';
  }

  @override
  String get watchGames => '观看对局';

  @override
  String tpTimeSpentOnTV(String param) {
    return '在 Lishogi 直播的时间：$param';
  }

  @override
  String get watch => '观看';

  @override
  String get streamersMenu => '主播';

  @override
  String get webmasters => '网站管理员';

  @override
  String aboutX(String param) {
    return '关于 $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 是一个免费 ($param2)，自由，无广告的开源将棋服务器。';
  }

  @override
  String get really => '不信？';

  @override
  String get contribute => '协助我们';

  @override
  String get termsOfService => '服务条款';

  @override
  String get sourceCode => '源代码';

  @override
  String get simultaneousExhibitions => '车轮战';

  @override
  String xSimul(String param) {
    return '$param simul';
  }

  @override
  String get simulComplete => 'Simul complete';

  @override
  String get backToSimul => 'Back to simul';

  @override
  String get host => '主持';

  @override
  String hostColorX(String param) {
    return '主持颜色：$param';
  }

  @override
  String get createdSimuls => '最近创建的车轮战';

  @override
  String get hostANewSimul => '主持新车轮战';

  @override
  String get yourPendingSimuls => 'Your pending simuls';

  @override
  String get noSimulFound => '找不到车轮战';

  @override
  String get noSimulExplanation => '该车轮战不存在。';

  @override
  String get returnToSimulHomepage => '返回车轮战主页';

  @override
  String get aboutSimul => '车轮战涉及到一个人同时和几位棋手下棋。';

  @override
  String get aboutSimulImage => '菲舍尔同时挑战50个对手，胜47局，和2局，负1局。';

  @override
  String get aboutSimulRealLife => '这个概念来自真实的国际比赛。在现实中，这涉及到车轮战主持在桌与桌之间来回穿梭走棋。';

  @override
  String get aboutSimulRules => '当车轮战开始时， 每个棋手都与主持开始下棋， 而主持用白方。当所有的对局都结束时，车轮战就结束了。';

  @override
  String get aboutSimulSettings => '车轮战总是非排位赛。重赛、悔棋和\"加时\"功能被禁用。';

  @override
  String get whenCreateSimul => '当你创建一个车轮战时，你要一次同时跟几个棋手一起下棋。';

  @override
  String get simulVariantsHint => '如果您选择几种变体，每个棋手都能选择其中之一。';

  @override
  String get simulClockHint => '菲舍尔时钟设置。挑战者越多，您所需时间就可能相应越多。';

  @override
  String get simulAddExtraTime => '您可以为自己附加时间应对车轮战。';

  @override
  String get simulHostExtraTime => '主持的额外时间';

  @override
  String get numberOfByoyomiPeriods => '读秒次数';

  @override
  String get hostColorForEachGame => '主持所执方';

  @override
  String get onlyMembersOfTeam => '仅限团队队员';

  @override
  String get noRestriction => '无限制';

  @override
  String get estimatedStart => '预计开始时间';

  @override
  String get simulDescription => '车轮战描述';

  @override
  String get anythingTellParticipants => '您有什么想告诉参赛者吗?';

  @override
  String get lishogiTournaments => 'Lishogi 锦标赛';

  @override
  String get tournamentShields => '锦标赛盾牌';

  @override
  String get averageCentipawnLoss => '平均厘兵损失';

  @override
  String get keyboardShortcuts => '快捷键';

  @override
  String get keyMoveBackwardOrForward => '后退/前进';

  @override
  String get keyGoToStartOrEnd => '跳到开始/结束';

  @override
  String get keyShowOrHideComments => '显示／隐藏评论';

  @override
  String get keyEnterOrExitVariation => '进入／退出变着';

  @override
  String get newTournament => '新锦标赛';

  @override
  String get tournamentHomeTitle => '设有不同时间限制和变体的将棋锦标赛';

  @override
  String get tournamentHomeDescription => '加入快节奏的将棋比赛！加入定时赛，或开始自己的。子弹棋，闪电棋，经典棋，和更多的选择为无尽的将棋快乐。';

  @override
  String get tournamentNotFound => '找不到该锦标赛';

  @override
  String get tournamentDoesNotExist => '该锦标赛不存在。';

  @override
  String get tournamentMayHaveBeenCanceled => '该锦标赛可能已被取消，假如所有的选手在比赛开始之前退赛。';

  @override
  String get returnToTournamentsHomepage => '返回锦标赛主页';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return 'Monthly $param rating distribution';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return '您的$param1积分是$param2分。';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return '您强于$param1的$param2棋手。';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1比$param2的$param3棋手强';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return '您没有足够准确的$param积分。';
  }

  @override
  String get yourRating => '你的排名';

  @override
  String get cumulative => '累计';

  @override
  String get glicko2Rating => 'Glicko-2 积分';

  @override
  String get checkYourEmail => '请查看您的电子邮件';

  @override
  String get weHaveSentYouAnEmailClickTheLink => '一封电子邮件已发到您的邮箱。请点击邮件中的链接以激活您的帐户。';

  @override
  String get ifYourEmailMatchesWeHaveSentYouALink => 'If your email address matches an eligible account, we\'ve sent you an email with a link.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => '如果您没有收到我们的邮件, 请检查您的其他收件箱, 例如垃圾箱, 广告, 社交等.';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '注册代表您同意我们的 $param 。';
  }

  @override
  String get networkLagBetweenYouAndLishogi => '您和 Lishogi 之间的网络滞后';

  @override
  String get timeToProcessAMoveOnLishogiServer => 'Lishogi 服务器的处理棋步时间';

  @override
  String get downloadImported => '下载导入的棋局';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '您也可以用鼠标滚轮浏览棋局。';

  @override
  String get analysisShapesHowTo => '按shift+左键单击或右键单击在棋盘上绘制圆圈和箭头。';

  @override
  String get letOtherPlayersMessageYou => '允许其他人给您发私信';

  @override
  String get shareYourInsightsData => '分享您的将棋数据';

  @override
  String get kidMode => '儿童模式';

  @override
  String get kidModeExplanation => '安全第一。在儿童模式下，站内信无法使用。为了保护您的孩子和学生免受其他用户伤害，请启用儿童模式。';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return '在儿童模式下，Lishogi 标志前会得到$param图标，保证您孩子的安全。';
  }

  @override
  String get enableKidMode => '打开儿童模式';

  @override
  String get disableKidMode => '关闭儿童模式';

  @override
  String get security => '安全';

  @override
  String alternativelyYouCanX(String param) {
    return '或者你可以 $param。';
  }

  @override
  String get revokeAllSessions => '注销所有会话';

  @override
  String get features => '特性';

  @override
  String get builtForTheLoveOfShogiNotMoney => '凝聚我们的是对将棋的爱，而非金钱。';

  @override
  String get everybodyGetsAllFeaturesForFree => '每个人都可以免费使用所有功能';

  @override
  String get correspondenceShogi => '通信将棋';

  @override
  String get viewTheSolution => '看解答';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 主持 $param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 参加 $param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1点赞$param2';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return '$param1创建研究$param2';
  }

  @override
  String get lobby => '大厅';

  @override
  String get presets => '预设';

  @override
  String get anonymous => '匿名';

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String yourScore(String param) {
    return '你的分数：$param';
  }

  @override
  String get language => '语言';

  @override
  String get background => '背景';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get systemBackground => 'System';

  @override
  String get transparent => '透明';

  @override
  String get customTheme => '自定义主题';

  @override
  String get backgroundImageUrl => '背景图片网址：';

  @override
  String get backgroundColor => '背景色：';

  @override
  String get gridColor => '网格颜色：';

  @override
  String get gridWidth => '网格宽度：';

  @override
  String get board => '棋盘';

  @override
  String get grid => '网格';

  @override
  String get gridSlim => '细';

  @override
  String get gridThick => '粗';

  @override
  String get gridVeryThick => '极粗';

  @override
  String get hands => '手';

  @override
  String get boardTheme => '棋盘主题';

  @override
  String get pieceSet => '棋子设定';

  @override
  String get embedInYourWebsite => '嵌入到您的网站上';

  @override
  String get usernameAlreadyUsed => '该用户名已被使用，请使用另一个。';

  @override
  String get usernamePrefixInvalid => '用户名必须以字母开头。';

  @override
  String get usernameSuffixInvalid => '用户名必须以字母或数字结尾。';

  @override
  String get usernameCharsInvalid => '用户名必须只包含字母、数字、下划线和连字符。';

  @override
  String get usernameUnacceptable => '该用户名不被接受。';

  @override
  String get directlySupportLishogi => '支持 Lishogi';

  @override
  String get shogiBasics => '将棋基础知识';

  @override
  String get coaches => '教练';

  @override
  String get invalidNotation => '无法识别棋谱';

  @override
  String get invalidSfen => '无效的 SFEN';

  @override
  String error_minLength(String param) {
    return '最小长度：$param';
  }

  @override
  String error_maxLength(String param) {
    return '最大长度：$param';
  }

  @override
  String error_min(String param) {
    return '大于或等于$param';
  }

  @override
  String error_max(String param) {
    return '小于或等于$param';
  }

  @override
  String get error_unknown => '错误';

  @override
  String get custom => '自定义';

  @override
  String get notifications => '通知';

  @override
  String get challenges => '挑战';

  @override
  String perfRatingX(String param) {
    return '积分：$param';
  }

  @override
  String get practiceWithComputer => '与电脑练习';

  @override
  String anotherWasX(String param) {
    return '$param也不错';
  }

  @override
  String bestWasX(String param) {
    return '最佳着是$param';
  }

  @override
  String get youBrowsedAway => '你浏览到别处了';

  @override
  String get resumePractice => '继续练习';

  @override
  String get theGameIsADraw => '本局和棋。';

  @override
  String get computerThinking => '电脑正在思考中。。。';

  @override
  String get seeBestMove => '查看最佳着';

  @override
  String get hideBestMove => '隐藏最佳着';

  @override
  String get getAHint => '提示';

  @override
  String get evaluatingYourMove => '评估走法中……';

  @override
  String xWinsGame(String param) {
    return '$param 胜利';
  }

  @override
  String get learnFromYourMistakes => '从您的失误中吸取教训';

  @override
  String get learnFromThisMistake => '从这个失误中吸取教训';

  @override
  String get skipThisMove => '跳过此步';

  @override
  String get next => '继续';

  @override
  String get prev => 'Previous';

  @override
  String xWasPlayed(String param) {
    return '走了$param';
  }

  @override
  String findBetterMoveForX(String param) {
    return '为$param寻找更好的走法';
  }

  @override
  String get resumeLearning => '继续学习';

  @override
  String get youCanDoBetter => '再接再厉';

  @override
  String tryAnotherMoveForX(String param) {
    return '为$param另寻一着';
  }

  @override
  String get solution => '解答';

  @override
  String get waitingForAnalysis => '正在等待分析';

  @override
  String noMistakesFoundForX(String param) {
    return '没有找到$param的失误';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return '$param的失误回顾完毕';
  }

  @override
  String get doItAgain => '再来一次';

  @override
  String reviewXMistakes(String param) {
    return '回顾$param的失误';
  }

  @override
  String get advantage => '优势';

  @override
  String get registerToSendChallenges => '发送挑战前请注册。';

  @override
  String youCannotChallengeX(String param) {
    return '您不能挑战$param。';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param不接受挑战。';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return '您的$param1积分与$param2相差太远。';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return '因为您的$param排名不够稳定，您不能进行挑战。';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param只接受朋友的挑战。';
  }

  @override
  String get conditionalPremoves => '条件预先走棋';

  @override
  String get addCurrentVariation => '添加当前变着';

  @override
  String get playVariationToCreateConditionalPremoves => '进入变着以创建条件预先走棋';

  @override
  String get noConditionalPremoves => '没有条件预先走棋';

  @override
  String playX(String param) {
    return '走$param';
  }

  @override
  String get sorry => '抱歉 :(';

  @override
  String get weHadToTimeYouOutForAWhile => '我们必须将您停止一段时间。';

  @override
  String timeoutExpires(String param) {
    return '剩余时间：$param';
  }

  @override
  String get why => '为什么？';

  @override
  String get pleasantShogiExperience => '我们致力于为所有人提供愉悦的将棋体验。';

  @override
  String get goodPractice => '因此，我们必须确保每个玩家都要遵循规范。';

  @override
  String get potentialProblem => '我们会在检测到潜在问题时显示本信息。';

  @override
  String get howToAvoidThis => '如何避免这种情况？';

  @override
  String get playEveryGame => '认真下完每一盘棋。';

  @override
  String get tryToWin => '竭尽全力去赢得（或至少平局）每一场棋局。';

  @override
  String get resignLostGames => '投降输掉的比赛（不要浪费他人时间 ）。';

  @override
  String get temporaryInconvenience => '对于您临时的不便，我们深表歉意，';

  @override
  String get wishYouGreatGames => '并期待你在 lishogi.org 上展露风采。';

  @override
  String get thankYouForReading => '感谢你的阅读！';

  @override
  String get lifetimeScore => '生涯得分';

  @override
  String get currentMatchScore => '当前比赛分数';

  @override
  String get agreementAssistance => '我同意在对局中不会接受帮助（包括程序、图书、数据库或其他人）';

  @override
  String get agreementNice => '本人将尊重所有棋手。';

  @override
  String get agreementAccount => '本人不会创建多个账户。';

  @override
  String get agreementPolicy => '本人将遵守所有 Lishogi 规范。';

  @override
  String agreeWithX(String param) {
    return '我同意： $param。';
  }

  @override
  String get searchOrStartNewDiscussion => '搜索或开始新对话';

  @override
  String get edit => '编辑';

  @override
  String get veryFastShogi => 'Very fast shogi';

  @override
  String get fastShogi => 'Fast shogi';

  @override
  String get puzzleDesc => '将棋战术练习';

  @override
  String get important => '重要';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return '您的问题可能已经$param1有了答案';
  }

  @override
  String get inTheFAQ => '在问答集中';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '要举报用户作弊或不良行为，$param1';
  }

  @override
  String get useTheReportForm => '请使用举报表单';

  @override
  String toRequestSupport(String param1) {
    return '要请求支持，$param1';
  }

  @override
  String get tryTheContactPage => '请尝试使用联系页面';

  @override
  String get thisTopicIsArchived => '此主题已被存档且不能再回复。';

  @override
  String joinTheTeamXToPost(String param1) {
    return '加入$param1，以在此论坛发表意见';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 团队';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '您还不能在论坛发表意见。再下几局棋吧！';

  @override
  String get subscribe => '订阅';

  @override
  String get unsubscribe => '取消订阅';

  @override
  String get notationSystem => '棋谱记法';

  @override
  String get invadingPieces => '诘方棋子';

  @override
  String get enteringKing => '入玉';

  @override
  String get totalImpasseValue => '总计分';

  @override
  String get postGameStudy => '局后研讨';

  @override
  String get postGameStudies => '局后研讨';

  @override
  String get postGameStudyExplanation => '局后研讨被列在其单独的分类里，可以籍其发起重赛，或者寻找新的对局。';

  @override
  String get postGameStudiesOfGame => '本次对局的局后研讨';

  @override
  String get studyWithOpponent => '在对抗中学习';

  @override
  String get studyOfPlayers => '其他玩家的研讨';

  @override
  String get studyWith => '与其一起研讨：';

  @override
  String get optional => '可选：';

  @override
  String get standardStudy => '标准学习';

  @override
  String welcomeToX(String param) {
    return '欢迎来到$param！';
  }

  @override
  String get hangOn => '稍等！';

  @override
  String gameInProgressWithX(String param) {
    return '你正在与$param进行对局。';
  }

  @override
  String get or => '或';

  @override
  String get gameInProgressDescription => '在本局结束前，你不能开始新的对局。';

  @override
  String get challengeDeclined => '拒绝挑战';

  @override
  String get challengeAccepted => '接受挑战';

  @override
  String get challengeCanceled => '挑战已取消';

  @override
  String get challengeCorrespondenceDescription => 'Correspondence challenges stay active, even when you leave this page.';

  @override
  String get openChallenge => '开放的挑战';

  @override
  String get challengeDescription => '加入挑战或旁观对局';

  @override
  String challengeFromX(String param) {
    return '$param 向你发起挑战';
  }

  @override
  String xChallengesY(String param1, String param2) {
    return '$param1 挑战 $param2';
  }

  @override
  String pressXtoFocus(String param) {
    return '点击 $param 以聚焦';
  }

  @override
  String pressXtoSubmit(String param) {
    return '点击 $param 提交';
  }

  @override
  String get clickGame => '动动鼠标就能回放、分析、讨论对局！';

  @override
  String get analyse => '分析';

  @override
  String get back => '返回';

  @override
  String get preview => '预览';

  @override
  String get variantNotSupported => '不支持此变体';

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
  String get tournamentIsStarting => '锦标赛已开始';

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
  String get topGames => '名局';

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
      other: '你的对手已离开棋局。你将在 $count 秒后胜利。',
    );
    return '$_temp0';
  }

  @override
  String nbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 步',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count将棋棋手',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看所有$count个对局',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '书签里有$count盘棋',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个小时',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每$count分钟更新排名',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '训练题$count题',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '与您下了$count盘棋',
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
      other: '$count排位赛',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count胜',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count负',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count和',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count进行中',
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
      other: '添加对方$count秒',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count锦标赛积分',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count研究',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成至少 $count 盘计分局',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成至少 $count 盘计分 $param2 棋局',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您需要再完成 $count 盘计分 $param2 棋局',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count盘导入的棋局',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有$count个关注者',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '关注$count人',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已被尝试$count次',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count场对局进行中',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多$count个字符',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位黑名单用戶',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '发了$count个论坛帖子',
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
      other: '支持$count种语言！',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩$count秒走第一步',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒',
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
      other: '已保存 $count 条先前的走子',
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
  String get stormMoveToStart => '走一步棋以开始';

  @override
  String get stormPuzzlesSolved => '解题数';

  @override
  String get stormNewDailyHighscore => '新的日度高分！';

  @override
  String get stormNewWeeklyHighscore => '新的周度高分！';

  @override
  String get stormNewMonthlyHighscore => '新月度高分！';

  @override
  String get stormNewAllTimeHighscore => '新的历史最高分！';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return '上次最高得分是 $param';
  }

  @override
  String get stormPlayAgain => '再玩一次';

  @override
  String stormHighscoreX(String param) {
    return '最高分： $param';
  }

  @override
  String get stormScore => '得分';

  @override
  String get stormMoves => '步数';

  @override
  String get stormAccuracy => '正确率';

  @override
  String get stormCombo => '连击';

  @override
  String get stormTime => '时间';

  @override
  String get stormTimePerMove => '平均着法时间';

  @override
  String get stormHighestSolved => '最难解决的谜题';

  @override
  String get stormPuzzlesPlayed => '玩过的谜题';

  @override
  String get stormNewRun => '开始新的一组(快捷键：空格)';

  @override
  String get stormEndRun => '结束本组(快捷键：回车)';

  @override
  String get stormHighscores => '高分榜';

  @override
  String get stormViewBestRuns => '查看最佳战绩';

  @override
  String get stormBestRunOfDay => '今天最佳战绩';

  @override
  String get stormRuns => '组数';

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
      other: '$count组',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '玩了$count组的$param2',
    );
    return '$_temp0';
  }

  @override
  String get streamerLishogiStreamers => 'Lishogi主播';

  @override
  String get studyPrivate => '私人';

  @override
  String get studyMyStudies => '我的研究';

  @override
  String get studyStudiesIContributeTo => '我贡献的研究';

  @override
  String get studyMyPublicStudies => '我的公开研究';

  @override
  String get studyMyPrivateStudies => '我的私有研究';

  @override
  String get studyMyFavoriteStudies => '我收藏的研究';

  @override
  String get studyAllStudies => '所有研究';

  @override
  String studyStudiesCreatedByX(String param) {
    return '由 $param 创建的研究';
  }

  @override
  String studyStudyByX(String param) {
    return '来自$param的将棋研讨';
  }

  @override
  String get studyNoneYet => '暂无。';

  @override
  String get studyHot => '热门';

  @override
  String get studyDateAddedNewest => '添加时间 (最新)';

  @override
  String get studyDateAddedOldest => '添加时间 (最早)';

  @override
  String get studyRecentlyUpdated => '最近更新';

  @override
  String get studyMostPopular => '最受欢迎';

  @override
  String get studyAddNewChapter => '添加一个新章节';

  @override
  String get studyAddMembers => '添加成员';

  @override
  String get studyInviteToTheStudy => '邀请参加研究';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => '请仅邀请您认识并且积极希望参与这个研究的成员';

  @override
  String get studySearchByUsername => '按用户名搜索';

  @override
  String get studySpectator => '旁观者';

  @override
  String get studyContributor => '贡献者';

  @override
  String get studyKick => '踢除';

  @override
  String get studyLeaveTheStudy => '离开研究';

  @override
  String get studyYouAreNowAContributor => '您现在是一位贡献者';

  @override
  String get studyYouAreNowASpectator => '您现在是一位旁观者';

  @override
  String get studyTags => '标签';

  @override
  String get studyLike => '赞';

  @override
  String get studyNewTag => '新建标签';

  @override
  String get studyCommentThisPosition => '评论当前局面';

  @override
  String get studyCommentThisMove => '评论当前走子';

  @override
  String get studyAnnotateWithGlyphs => '用图形标注';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '本章节太短，无法进行分析。';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => '只有研究贡献者可以请求进行计算机分析。';

  @override
  String get studyGetAFullComputerAnalysis => '请求服务器完整地分析主线走法。';

  @override
  String get studyMakeSureTheChapterIsComplete => '请确保章节已完成。您只能请求分析一次。';

  @override
  String get studyAnalysisRequestDeclined => 'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'SYNC 中所有成员处于相同局面';

  @override
  String get studyShareChanges => '与旁观者共享更改并云端保存';

  @override
  String get studyFirst => '首页';

  @override
  String get studyPrevious => '前一页';

  @override
  String get studyNext => '下一页';

  @override
  String get studyLast => '末页';

  @override
  String get studyShareAndExport => '分享并导出';

  @override
  String get studyCloneStudy => '复制棋局';

  @override
  String get studyChapterKif => '章节KIF';

  @override
  String get studyChapterCsa => '章节CSA';

  @override
  String get studyStudyUrl => '研究链接';

  @override
  String get studyCurrentChapterUrl => '当前章节链接';

  @override
  String get studyCurrentGameUrl => '当前棋局链接';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => '您可以将此粘贴到论坛以嵌入章节';

  @override
  String get studyStartAtInitialPosition => '从初始局面开始';

  @override
  String studyStartAtX(String param) {
    return '从 $param 开始';
  }

  @override
  String get studyEmbedInYourWebsite => '嵌入到您的网站上';

  @override
  String get studyReadMoreAboutEmbedding => '阅读更多关于嵌入的信息';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => '只能嵌入隐私设置为公开的研究！';

  @override
  String get studyOpen => '打开';

  @override
  String get studyStudyNotFound => '找不到研究';

  @override
  String get studyEditChapter => '编辑章节';

  @override
  String get studyNewChapter => '新章节';

  @override
  String get studyOrientation => '视角';

  @override
  String get studyAnalysisMode => '分析模式';

  @override
  String get studyPinnedChapterComment => '置顶评论';

  @override
  String get studySaveChapter => '保存章节';

  @override
  String get studyClearAnnotations => '清除注释';

  @override
  String get studyDeleteChapter => '删除章节';

  @override
  String get studyDeleteThisChapter => '删除本章节？本操作无法撤销！';

  @override
  String get studyClearAllCommentsInThisChapter => '清除章节中所有信息？';

  @override
  String get studyRightUnderTheBoard => '正下方';

  @override
  String get studyNoPinnedComment => '不需要';

  @override
  String get studyNormalAnalysis => '普通模式';

  @override
  String get studyHideNextMoves => '隐藏下一步';

  @override
  String get studyInteractiveLesson => '互动课';

  @override
  String studyChapterX(String param) {
    return '章节 $param';
  }

  @override
  String get studyEmpty => '空白';

  @override
  String get studyStartFromInitialPosition => '从初始局面开始';

  @override
  String get studyEditor => '编辑器';

  @override
  String get studyStartFromCustomPosition => '从自定义局面开始';

  @override
  String get studyLoadAGameByUrl => '通过 URL 加载游戏';

  @override
  String get studyLoadAPositionFromSfen => '从 SFEN 加载对局';

  @override
  String get studyAutomatic => '自动';

  @override
  String get studyUrlOfTheGame => '游戏的 URL';

  @override
  String studyLoadAGameFromX(String param1) {
    return '从$param1加载对局';
  }

  @override
  String get studyCreateChapter => '创建章节';

  @override
  String get studyCreateStudy => '创建课程';

  @override
  String get studyEditStudy => '编辑课程';

  @override
  String get studyVisibility => '权限';

  @override
  String get studyPublic => '公开';

  @override
  String get studyUnlisted => '未列出';

  @override
  String get studyInviteOnly => '仅邀请';

  @override
  String get studyAllowCloning => '允许复制';

  @override
  String get studyNobody => '没人';

  @override
  String get studyOnlyMe => '仅自己';

  @override
  String get studyContributors => '贡献者';

  @override
  String get studyMembers => '成员';

  @override
  String get studyEveryone => '所有人';

  @override
  String get studyEnableSync => '允许同步';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => '确认：每个人都处于同样的局面';

  @override
  String get studyNoLetPeopleBrowseFreely => '取消：让玩家自由选择';

  @override
  String get studyStart => '开始';

  @override
  String get studyClearChat => '清空对话';

  @override
  String get studyDeleteTheStudyChatHistory => '删除课程聊天记录？本操作无法撤销！';

  @override
  String get studyDeleteStudy => '删除课程';

  @override
  String get studyDeleteTheEntireStudy => '确认删除课程？本操作无法撤销！';

  @override
  String get studyWhereDoYouWantToStudyThat => '您想从哪里开始此项研究？';

  @override
  String get studyStudyTopics => '研讨主题';

  @override
  String get studyTopicsDescription => '安排研讨的主题和依据';

  @override
  String get studyMyTopics => '我的主题';

  @override
  String get studyPopularTopics => '热门主题';

  @override
  String get studyManageTopics => '管理主题';

  @override
  String get studyStartTag => '开始';

  @override
  String get studyEndTag => '结束';

  @override
  String get studySiteTag => '网站';

  @override
  String get studyEventTag => '事件';

  @override
  String get studyTimeControlTag => '时间管理';

  @override
  String studyXTeamTag(String param) {
    return '$param队';
  }

  @override
  String get studyOpeningTag => '开局';

  @override
  String get studyProblemNameTag => '题目名称';

  @override
  String get studyProblemIdTag => '问题 ID';

  @override
  String get studyDateOfPublicationTag => '发布日期';

  @override
  String get studyComposerTag => '排局家';

  @override
  String get studyPublicationTag => '发行者';

  @override
  String get studyCollectionTag => '收藏';

  @override
  String get studyLengthTag => '长度';

  @override
  String get studyPrizeTag => '奖项';

  @override
  String get studyInitHelp => '用评论帮助玩家找到初手。';

  @override
  String get studyIntroGamebook => '隆重介绍：带评论的互动式游戏书';

  @override
  String get studyPutFirstMove => '将对手的初手放到棋盘上。';

  @override
  String get studyExplainMove => '利用评论，解释对手的走法，并帮助棋手找到下一着的走法。';

  @override
  String get studyReflectOnMove => '利用评论来阐述你从正确走法中吸取的经验；或者留空以直接进到下一步。';

  @override
  String get studyVariationMoves => '添加其他走法，来阐述其他走法不可行的原因。';

  @override
  String get studyExplainWrongMove => '在评论中指出为什么这一步不可行。';

  @override
  String get studyOrPromote => '而如果这一步正确，那就以它为基础继续。';

  @override
  String get studyOtherMove => '如果下了其他坏着：';

  @override
  String get studyExplainAllWrong => '阐述为什么其他走法都不可行';

  @override
  String get studyHintOnDemand => '（可选）供棋手按需使用的提示：';

  @override
  String get studyPlayerTip => '给予提示，让棋手能够找到正确走法';

  @override
  String get studyPlayQuestion => '你在这里会怎么走？';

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
      other: '共 $count 章',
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
      other: '$count位成员',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => '双重认证';

  @override
  String get tfaAuthenticationCode => '授权码';

  @override
  String get tfaOpenAppToViewCode => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw(): super('zh_TW');

  @override
  String get mobileAbout => '關於';

  @override
  String get mobileAccount => '帳號';

  @override
  String get mobileAccountPreferences => '帳號設定';

  @override
  String get mobileAccountPreferencesHelp => '這些設定將應用於您帳號下的所有裝置。';

  @override
  String get mobileAddToStudy => '加入學習';

  @override
  String get mobileAllGames => '所有棋局';

  @override
  String get mobileAllowTakebacksAndHints => '允許悔棋和提示';

  @override
  String get mobileAmoledBlack => '黑色主題';

  @override
  String get mobileAppLogs => '應用程式紀錄';

  @override
  String get mobileAreYouSure => '您確定嗎？';

  @override
  String get mobileBlindfold => '盲棋';

  @override
  String get mobileBoardHighlights => '國王紅色亮光（最後一步與將軍）';

  @override
  String get mobileBoardPositionLandscape => '橫向模式下的棋盤位置';

  @override
  String get mobileBoardReset => '回復預設顏色設定';

  @override
  String get mobileBoardSettings => '棋盤設定';

  @override
  String get mobileCalculatingMoves => '計算著法中...';

  @override
  String get mobileCanBeDisabledDuringGame => '可以在遊戲中用棋盤選單中關閉此功能';

  @override
  String get mobileCancelRematchOffer => '取消重賽請求';

  @override
  String get mobileCancelTakebackOffer => '取消悔棋請求';

  @override
  String get mobileChallengeCreated => '挑戰已建立：對戰開始時您將收到通知。\n您可以在首頁分頁中查看。';

  @override
  String get mobileChallengeDeclineCasual => '請向我發送休閒對弈。';

  @override
  String get mobileChallengeDeclineGeneric => '我目前不接受對弈';

  @override
  String get mobileChallengeDeclineLater => '我現在不接受對弈，請晚點再詢問';

  @override
  String get mobileChallengeDeclineNoBot => '我不接受機器人的對弈。';

  @override
  String get mobileChallengeDeclineOnlyBot => '我目前只接受機器人的對弈。';

  @override
  String get mobileChallengeDeclineRated => '請向我發送積分對弈。';

  @override
  String get mobileChallengeDeclineStandard => '我不接受變體對弈。';

  @override
  String get mobileChallengeDeclineTimeControl => '我不接受這個挑戰的時間控制。';

  @override
  String get mobileChallengeDeclineTooFast => '這個時間控制對我來說太快了，請用慢一點的遊戲再次挑戰。';

  @override
  String get mobileChallengeDeclineTooSlow => '這個時間控制對我來說太慢了，請用快一點的遊戲再次挑戰。';

  @override
  String get mobileChallengeDeclineVariant => '我現在不想玩這個變體。';

  @override
  String mobileChallengeX(String param) {
    return '挑戰 $param';
  }

  @override
  String get mobileChapterName => '章節名稱';

  @override
  String get mobileChooseCustomBackground => '選擇背景';

  @override
  String get mobileClearButton => '清除';

  @override
  String get mobileCloseYourAccount => '關閉您的帳戶';

  @override
  String get mobileCollapseVariations => '隱藏變體';

  @override
  String get mobileComputerAnalysisDisabled => '未啟用電腦分析';

  @override
  String get mobileCoordinatesFindSquare => '尋找格子';

  @override
  String get mobileCoordinatesNameSquare => '說出格子的名字';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => '30秒內配對越多正確的格子越好！';

  @override
  String get mobileCopied => '已複製。';

  @override
  String get mobileCopyToClipboard => '複製到剪貼簿';

  @override
  String get mobileCorrespondenceClearSavedMove => '清除已儲存移動';

  @override
  String get mobileCorrespondenceGameUpdates => '長期對局更新訊息';

  @override
  String get mobileCustomizeButton => '自訂';

  @override
  String get mobileCustomizeHomeTip => '提示：您可以將更多小工具新增至主畫面，或移除不需要的小工具！';

  @override
  String get mobileCustomizeHomeTipDismiss => '關閉';

  @override
  String get mobileDangerZone => '危險區';

  @override
  String get mobileDeleteAccountConfirmText => '我已了解刪除帳戶無法復原';

  @override
  String get mobileDeleteAccountWarning => '您的帳戶將從 Lishogi 中移除，且無法復原。';

  @override
  String get mobileDeleteYourAccount => '刪除您的帳戶';

  @override
  String get mobileDisplayModeCompact => '精簡';

  @override
  String get mobileDisplayModeDetailed => '詳細';

  @override
  String get mobileDownloadAnnotated => '下載含有棋子走動方向的棋局';

  @override
  String get mobileDownloadMyGames => '下載棋局';

  @override
  String get mobileDownloadRaw => '下載純文字';

  @override
  String get mobileDoYouAcceptChallenge => '你要接受挑戰嗎？';

  @override
  String get mobileDrawRate => '和棋率';

  @override
  String get mobileEnable => '啟用';

  @override
  String get mobileEngineSettings => '引擎設定';

  @override
  String get mobileFeedbackButton => '問題反饋';

  @override
  String get mobileFilters => '篩選條件';

  @override
  String get mobileFlipClock => '翻轉計時器';

  @override
  String get mobileGameAsGIF => '保存棋局為 GIF';

  @override
  String mobileGoodDay(String param) {
    return '你好，$param';
  }

  @override
  String get mobileGoodDayWithoutName => '你好';

  @override
  String mobileGoodEvening(String param) {
    return '晚安，$param';
  }

  @override
  String get mobileGoodEveningWithoutName => '晚安';

  @override
  String get mobileGoodMoveButThereIsBetter => '好著，但有更好的選擇';

  @override
  String get mobileHello => '您好';

  @override
  String get mobileHomeTab => '首頁';

  @override
  String get mobileInlineNotation => '棋譜集中顯示';

  @override
  String get mobileKidModeIsEnabled => '已啟用兒童模式';

  @override
  String get mobileLess => '收起';

  @override
  String get mobileLoadPosition => '載入佈局';

  @override
  String get mobileManagedAccountCannotBeClosed => '您的帳號已被管理並且無法關閉。';

  @override
  String get mobileMoveOnRelease => '在手指鬆開時移動該棋子';

  @override
  String get mobileMustBeLoggedIn => '您必須登入才能查看此頁面。';

  @override
  String get mobileNbOfflinePuzzles => '離線謎題';

  @override
  String get mobileNewGame => '開始新局';

  @override
  String get mobileNextChapter => '下一章';

  @override
  String get mobileNextMistake => '下一個錯著';

  @override
  String get mobileNoSearchResults => '沒有任何搜尋結果';

  @override
  String get mobileNotFollowingAnyUser => '您尚未追蹤任何使用者。';

  @override
  String get mobileNothingToSeeHere => '目前這裡沒有什麼好看的。';

  @override
  String get mobileOkButton => '確認';

  @override
  String get mobileOngoing => '進行中';

  @override
  String get mobileOnlyExistingConversations => '僅目前對話';

  @override
  String get mobileOrLetYourOpponentScanQrCode => '或是讓對手掃描這個 QR code';

  @override
  String get mobileOverTheBoard => '實體對弈';

  @override
  String get mobilePasteFromClipboard => '從剪貼簿貼上';

  @override
  String get mobilePerfShortCorrespondence => '通訊棋。';

  @override
  String get mobilePerfShortPuzzle => '謎題';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '名稱包含「$param」的玩家';
  }

  @override
  String get mobilePositionLeft => '靠左';

  @override
  String get mobilePositionRight => '靠右';

  @override
  String get mobilePracticeMode => '練習模式';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大被拖曳的棋子';

  @override
  String get mobilePreviousPage => '上一頁';

  @override
  String get mobilePuzzleDownVote => '投票為壞謎題！';

  @override
  String get mobilePuzzleNoPuzzlesToShow => '沒有什麼可展示的，先去玩一些謎題吧！';

  @override
  String get mobilePuzzlesTab => '謎題';

  @override
  String get mobilePuzzleStormConfirmEndRun => '是否中斷？';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '無內容可顯示，請更改篩選條件';

  @override
  String get mobilePuzzleStormNothingToShow => '無內容可顯示。請遊玩幾場 Tsume Storm 。';

  @override
  String get mobilePuzzleStormSubtitle => '在 3 分鐘內盡可能解開最多的謎題。';

  @override
  String get mobilePuzzleUpVote => '投票為好謎題！';

  @override
  String get mobileQuickPairing => '快速配對';

  @override
  String get mobileRecentGames => '最近的棋局';

  @override
  String get mobileRecentSearches => '搜尋紀錄';

  @override
  String get mobileRemoveBookmark => '移除書籤';

  @override
  String get mobileResignTheGame => '認輸';

  @override
  String get mobileResume => '繼續';

  @override
  String get mobileSearchTime => '搜尋時間';

  @override
  String get mobileSearchTimeDescription => '設定評估新局面的時間';

  @override
  String get mobileSelectAStudy => '選擇研究';

  @override
  String get mobileServerAnalysis => '伺服器分析';

  @override
  String get mobileSettingsClockPosition => '棋鐘位置';

  @override
  String get mobileSettingsCustomBackgroundPresets => '預設集';

  @override
  String get mobileSettingsDraggedPieceTarget => '拖曳目標';

  @override
  String get mobileSettingsDraggedTargetCircle => '圓形';

  @override
  String get mobileSettingsDraggedTargetSquare => '方形';

  @override
  String get mobileSettingsHomeWidgets => '首頁配置';

  @override
  String get mobileSettingsImmersiveMode => '沉浸模式';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '對弈時隱藏系統介面。若您會被螢幕邊緣的系統導覽手勢干擾，請使用此功能。將會應用到遊戲和謎題界面中。';

  @override
  String get mobileSettingsPickAnImage => '選擇圖片';

  @override
  String get mobileSettingsPickAnImageBlur => '模糊圖片';

  @override
  String get mobileSettingsPickAnImageHelp => '自訂背景僅在深色模式下運作，建議使用深色圖片。';

  @override
  String get mobileSettingsPickAnImageHideBoard => '隱藏棋盤';

  @override
  String get mobileSettingsPickAnImageShowBoard => '顯示棋盤';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑動以顯示其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '點擊或拖曳';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '點擊方格';

  @override
  String get mobileSettingsShapeDrawing => '繪製標記';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '用雙指繪製標記：將一指按住空格，再用另一指拖曳繪製。';

  @override
  String get mobileSettingsShowBorder => '顯示邊框';

  @override
  String get mobileSettingsTouchFeedback => '震動回饋';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '啟用後，移動棋子或吃子時裝置會短暫震動。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareGameURL => '分享對局網址';

  @override
  String get mobileSharePuzzle => '分享這個謎題';

  @override
  String get mobileShowComments => '顯示留言';

  @override
  String get mobileShowPassword => '顯示密碼';

  @override
  String get mobileShowResult => '顯示結果';

  @override
  String get mobileShowVariationArrows => '顯示變體箭頭';

  @override
  String get mobileSomethingWentWrong => '發生了一些問題。';

  @override
  String get mobileStartingIn => '開始於';

  @override
  String get mobileStopShowingThreat => '停止顯示威脅';

  @override
  String get mobileStormThisMonth => '本月';

  @override
  String get mobileStormThisWeek => '本星期';

  @override
  String get mobileStudyYouCompletedThisLesson => '恭喜！您完成了這個課程。';

  @override
  String get mobileSystemColors => '系統顏色';

  @override
  String get mobileTakeback => '悔棋';

  @override
  String get mobileTheme => '佈景主題';

  @override
  String get mobileThreads => '執行緒';

  @override
  String get mobileThreadsDescription => '更多執行緒會消耗更多電量，藉此提升分析能力';

  @override
  String get mobileTimeagoRightNow => '正在進行';

  @override
  String get mobileToggleGlyphAnnotations => '顯示圖形標註';

  @override
  String get mobileTournamentCompleted => '已結束';

  @override
  String get mobileTournamentFAQ => '競技場錦標賽常見問題';

  @override
  String get mobileTournamentJumpToMyPage => '跳轉至我的頁面';

  @override
  String mobileUnsupportedVariant(String param) {
    return '此版本不支援變體 $param。';
  }

  @override
  String get mobileViewGame => '查看對局';

  @override
  String get mobileWaitingForOpponentToJoin => '正在等待對手加入...';

  @override
  String get mobileWatchTab => '觀戰';

  @override
  String get mobileWereSorryToSeeYouGo => '看到您要離開，我們十分難過。';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位好友在線',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 已遊玩',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 重玩',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分鐘前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還剩 $count 分鐘',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週前',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => '活動';

  @override
  String get activityHostedALiveStream => '開了一場實況';

  @override
  String get activitySignedUp => '在lishogi.org中註冊';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以$param2的身分支持lishogi.org$count個月',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解決了$count個戰術題目',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了$count場$param2類型的棋局',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$param2發了$count則訊息',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下了$count手',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count場通信棋戰中',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了$count場通信棋戰',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '開始追隨$count個玩家',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '增加了$count個追蹤者',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '主持了$count場車輪戰',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入了$count場車輪戰',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '創造了$count個新的研究項目',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成了$count場錦標賽',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$param4錦標賽中下了$count盤棋，排名第$param1(前$param2%)',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入$count團隊',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaIsItRated => '這一局棋會被計分嗎？';

  @override
  String get arenaIsRated => '這場錦標賽將會計分，並且會影響到您的分數';

  @override
  String get arenaIsNotRated => '這場錦標賽不會計分，並且不會影響到您的分數';

  @override
  String get arenaSomeRated => '一些錦標賽將會計分，並且影響到您的分數';

  @override
  String get arenaHowAreScoresCalculated => '分數是如何計算的?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '贏家將會得到2點積分，平局1點積分，輸家0分。\n如果您連續贏了2場（或以上）棋局，您將會開始您的連勝機制，以火焰符號標示。\n接下來的棋局您將會的到兩倍的積分直到您沒有獲勝，\n也就是:贏家4點積分，平局2點積分，但是輸家依舊沒有積分。\n\n例如:連贏兩場加上一局平局，您將會得到 2 + 2 + ( 2 x 1 ) = 6 積分。';

  @override
  String get arenaBerserk => '狂暴選項';

  @override
  String get arenaBerserkAnswer => '當玩家在棋局開始前點擊了狂暴按鈕，他們的下棋思考時間將會被砍半，但是在獲勝時將會多得到1點積分\n\n在狂暴模式下，時間增加機制將會被取消(1+2是一個例外，它將會改為1+0)\n\n狂暴模式將不會被允許在 0初始時間模式 時開啟(例如:0+1，0+2)\n\n狂暴模式只會在您下了7步棋以上才會得到加成分數';

  @override
  String get arenaHowIsTheWinnerDecided => '贏家是怎麼被決定的?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => '在錦標賽中獲得最多積分的人將獲勝。當兩位（或以上）玩家擁有相同積分時，這場錦標賽將會被視為平手。';

  @override
  String get arenaHowDoesPairingWork => '棋戰配對是如何進行的?';

  @override
  String get arenaHowDoesPairingWorkAnswer => '在錦標賽開始時，系統將會以您在該模式下的分數為基礎，為您分配對手。\n在您完成了第一盤棋局後，系統將會分配與您排名相近的玩家作為對手，這會需要一點時間做分配。\n迅速完成棋局並獲勝就可以得到更多積分。';

  @override
  String get arenaHowDoesItEnd => '錦標賽會怎麼結束?';

  @override
  String get arenaHowDoesItEndAnswer => '每場錦標賽都會有一個倒數計時器，當它歸零時，錦標賽的排名就會固定，排名將會被顯示。如果有比賽在錦標賽結束後還沒完成，您還是得完成它，但是積分將不會被算進錦標賽的積分裡。';

  @override
  String get arenaOtherRules => '其他重要的規則';

  @override
  String get arenaThereIsACountdown => '在您開始您的第一步棋前將會有一個倒數計時器，在倒數結束前如果沒有下出您的第一步，您的對手將會直接獲勝';

  @override
  String get arenaThisIsPrivate => '這是一個非公開的錦標賽';

  @override
  String arenaShareUrl(String param) {
    return '分享這個網址讓其他人加入這場錦標賽:$param';
  }

  @override
  String arenaDrawStreak(String param) {
    return '連續平手機制:當一位玩家連續在錦標賽中平局，則只有第一場平局會獲得積分，或是在平局前下超過$param步時才會獲得積分。\n連續平手機制只會在獲勝或輸的時候被解除。';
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
  String arenaDrawingWithinNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count步內平局的棋局將不會得到積分',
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
  String get contactContact => '聯繫我們';

  @override
  String get contactContactLishogi => '聯絡Lishogi';

  @override
  String get coordinatesCoordinates => '座標';

  @override
  String get coordinatesCoordinateTraining => '座標訓練';

  @override
  String coordinatesAverageScoreAsXY(String param1, String param2) {
    return '$param1方平均分數: $param2';
  }

  @override
  String get coordinatesKnowingTheShogiBoard => '知道棋盤上的座標是一項很重要的技巧。';

  @override
  String get coordinatesMostShogiCourses => '所有將棋課程與練習都仰賴將棋記譜方法。您可以選擇您習慣的記譜方法。';

  @override
  String get coordinatesTalkToYourShogiFriends => '這讓你跟和棋友更容易聊天，因為你們都知道「將棋的語言」。';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '如果能夠快速地辨認座標，可以更有效率的分析一場棋局。';

  @override
  String get coordinatesASquareNameAppears => '座標會出現在棋盤上，你必須點擊相對應的格子。請在30秒內點擊正確的格子，越多越好！';

  @override
  String get coordinatesStartTraining => '開始訓練';

  @override
  String get learnLearnShogi => '學習將棋';

  @override
  String get learnByPlaying => '邊學邊玩！';

  @override
  String learnProgressX(String param) {
    return '進度：$param';
  }

  @override
  String get learnResetMyProgress => '重設我的進度';

  @override
  String get learnYouWillLoseAllYourProgress => '您的進度將會被清空！';

  @override
  String get learnPlay => '來玩吧！';

  @override
  String get learnShogiPieces => '將棋駒';

  @override
  String get learnTheIntroduction => '介紹';

  @override
  String get learnIntroBasics => '讓我們從基礎開始。';

  @override
  String get learnIntroIntro => '您的旅程從這裡開始';

  @override
  String get learnClickHereAfterYouveChosen => 'Click here or make a move after you\'ve chosen the piece design you like.';

  @override
  String get learnChoosePieceDesign => '可以分辨不同的棋子是很重要的，所以請確認您使用適合的「棋子」外觀。如果要調整，請點選您的用戶名稱以及齒輪圖案，然後再點選「棋子」。';

  @override
  String get learnPromotionZone => '當您的某些棋子走到，或離開棋盤前三行的範圍（又稱作敵陣）時，您可以選擇升級它們，使它們變得更強。';

  @override
  String get learnSenteGoesFirst => '一場將棋對局中，先走的一方稱為「先手」，而讓先的一方稱為「後手」。先手有時會以「黑方」表示，而後手以「白方」表示。以「先手」方走棋吧。';

  @override
  String get learnIntroCompleteTwo => 'You now know some basics! Now learn how individual pieces move.';

  @override
  String get learnTheRook => '飛車';

  @override
  String get learnItMovesInStraightLines => '以直線移動';

  @override
  String get learnRookIntro => '飛車是一個強大的棋子，你準備好來指揮它了嗎？';

  @override
  String get learnRookGoal => '把飛車移到星號格吧!';

  @override
  String get learnGrabAllTheStarsRemember => 'Grab all the stars! Remember, look outside of the board.';

  @override
  String get learnRookPromotion => '飛車升變會變成強大的龍王。別忘記您也可以將棋子移出敵陣後同時升變';

  @override
  String get learnRookSummary => '飛車可以前後左右直衝無限格';

  @override
  String get learnDragonSummaryTwo => 'The dragon can move just like the unpromoted rook, but also one square in any diagonal direction, making it much stronger.';

  @override
  String get learnGrabAllTheStars => '吃掉所有的星星！';

  @override
  String get learnTheFewerMoves => '花的手數越少，可以更高分喔！';

  @override
  String get learnRookComplete => '恭喜！你已經懂得如何使用飛車了。';

  @override
  String get learnTheBishop => '角行';

  @override
  String get learnItMovesDiagonally => '它以斜線移動';

  @override
  String get learnBishopIntro => '接下來我們來學如何控制角行的移動。';

  @override
  String get learnEhThereIsNoPiece => 'Eh? There is no piece on the board. But look outside the board, a bishop! This area is where the pieces you captured go. You can place the piece back on the board. As usual, grab all the stars.';

  @override
  String get learnBishopPromotion => '角行升變之後會變得更強，它會變成龍馬';

  @override
  String get learnBishopSummary => '角行可以任何方向斜走無限格';

  @override
  String get learnHorseSummary => '龍馬也可以斜衝，但它也可以前後左右走一格';

  @override
  String get learnBishopComplete => '恭喜！你現在知道如何掌握你的角行了。';

  @override
  String get learnTheKing => '王將';

  @override
  String get learnTheMostImportantPiece => '最重要的棋子';

  @override
  String get learnKingIntro => '你就是國王。如果你輸了這場戰鬥，你就輸了這一局棋賽。';

  @override
  String get learnTheKingIsSlow => '王將走得比較慢';

  @override
  String get learnKingSummary => '王將可以行走任何方向，但只能走一格';

  @override
  String get learnKingComplete => '現在連國王都要聽令於你了！';

  @override
  String get learnTheKnight => '桂馬';

  @override
  String get learnItMovesInAnLShape => '它以L字形行走，但只能前進!';

  @override
  String get learnKnightIntro => '給你一個小挑戰，桂馬是一個…比較特別的棋子。';

  @override
  String get learnKnightsHaveAFancyWay => '桂馬有著特別酷的跳法！';

  @override
  String get learnKnightSummary => '桂馬可以以L字形向前跳躍，但只能向前兩格並左或右一格。桂馬的走法不受其他棋子限制，因為它可以從它們頭上跳過去。';

  @override
  String get learnPknightSummary => '成桂走法跟未升變的桂馬完全不同，但是跟金將完全一模一樣。所以請牢記金將的走法。';

  @override
  String get learnKnightPromotion => '桂馬也可以升變，但它的走法變得完全不同，請特別留意';

  @override
  String get learnKnightComplete => '恭喜！你現在已經精通了桂馬的用法。';

  @override
  String get learnThePawn => '步兵';

  @override
  String get learnItMovesForwardOnly => '向前邁進!';

  @override
  String get learnPawnIntro => '步兵也許弱小，但它們的潛能比你想的還多。';

  @override
  String get learnPawnsMoveOneSquareOnly => '步兵可以向前方走一格，吃子方法也一樣';

  @override
  String get learnPawnPromotion => '步兵也可以升變，而走法也當然，跟金將一模一樣';

  @override
  String get learnPawnComplete => '恭喜！步兵對你來說已經毫無秘密可言了。';

  @override
  String get learnPawnSummary => '步兵走法單純，很好理解';

  @override
  String get learnTokinSummary => '您應該對這走法不陌生了。';

  @override
  String get learnTheLance => '香車';

  @override
  String get learnItMovesStraightForward => '它只能向前衝';

  @override
  String get learnLanceIntro => '請謹慎使用';

  @override
  String get learnLancesAreStraighforward => '它可以向前衝無限格，很簡單對吧?';

  @override
  String get learnLancePromotion => '香車升變之後，走法完全不同。沒錯，走法跟金將一樣';

  @override
  String get learnLanceSummary => '向前衝，有夠簡單的啦';

  @override
  String get learnPlanceSummaryTwo => 'The promoted lance moves the same as the gold general.';

  @override
  String get learnLanceComplete => '太棒了！';

  @override
  String get learnTheGold => '金將';

  @override
  String get learnItMovesInAnyDirectionExceptDiagonallyBack => '金將可以走，除了斜後方以外，任何方向一格';

  @override
  String get learnGoldIntro => '金將的走法第一次並不好記，但您一定可以做到的。';

  @override
  String get learnGoldDoesntPromote => '不能升變的棋子只有兩種: 金將跟王將';

  @override
  String get learnGoldSummary => '試著記住走法吧，很多棋子升變之後走法跟它一樣';

  @override
  String get learnGoldComplete => '恭喜! 成功了';

  @override
  String get learnTheSilver => '銀將';

  @override
  String get learnItMovesEitherForwardOrDiagonallyBack => '銀將可以任何方向斜走，或是向前直走一格。';

  @override
  String get learnSilverIntro => '另一個有著不尋常走法的棋子。但保證這是最後一個了！';

  @override
  String get learnSilverPromotion => '銀將升變之後走法跟金將一樣';

  @override
  String get learnSilverSummary => '透過練習，您一定可以記住走法的。';

  @override
  String get learnPsilverSummary => '走法跟金將一樣。您會看到一樣的很多次';

  @override
  String get learnSilverComplete => '恭喜！您做得很順利。';

  @override
  String get learnFundamentals => '基礎';

  @override
  String get learnCapture => '吃子';

  @override
  String get learnTakeTheEnemyPieces => '吃掉敵方的棋子';

  @override
  String get learnCaptureIntro => '找出對手毫無防禦的棋子，並將它吃掉！';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => 'Take the enemy pieces!\nAnd don\'t lose yours.';

  @override
  String get learnCaptureComplete => '恭喜！你現在懂得使用各種棋子了！';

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
  String get learnProtection => '保護';

  @override
  String get learnKeepYourPiecesSafe => '保護您的棋駒';

  @override
  String get learnProtectionIntro => '找出被對手攻擊的棋子，並保護它們！';

  @override
  String get learnProtectionComplete => '恭喜！沒被吃掉棋子相當於賺了一個棋子！';

  @override
  String get learnEscape => '你受到攻擊了！\n逃離這個威脅！';

  @override
  String get learnNoEscape => '你逃不掉了！\n但你可以防禦！';

  @override
  String get learnMakeSureAllSafe => 'Make sure all your pieces are safe!';

  @override
  String get learnDontForgetYouCanDropToDefend => 'Don’t forget you can drop pieces to defend!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => '別讓對手吃掉\n任何未受保護的棋子！';

  @override
  String get learnCheckInOne => '一步將';

  @override
  String get learnAttackTheOpponentsKing => '攻擊敵王';

  @override
  String get learnCheckInOneIntro => '攻擊對手的王將來將軍對方，對手一定要防守！';

  @override
  String get learnCheckInOneGoal => '只用一步來攻擊對手的王將！';

  @override
  String get learnCheckInOneComplete => '恭喜！你將軍了你的對手，迫使對手應將！';

  @override
  String get learnOutOfCheck => '應將';

  @override
  String get learnDefendYourKing => '保護您的王將';

  @override
  String get learnOutOfCheckIntro => '你被將軍了！你必須逃跑或是防禦。';

  @override
  String get learnIfYourKingIsAttacked => 'If your king is attacked, you must deal with the attack.';

  @override
  String get learnEscapeWithTheKing => '讓你的王將逃跑！';

  @override
  String get learnTheKingCannotEscapeButBlock => '王將逃不掉了，但你可以阻擋攻擊！';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '你可以藉由吃掉攻擊的棋子來應將。';

  @override
  String get learnGetOutOfCheck => 'Get out of check!';

  @override
  String get learnWatchOutForYourOpponentsReply => 'Watch out for your opponent\'s reply!';

  @override
  String get learnOutOfCheckComplete => '恭喜！你的王將永遠不會被吃掉，但請確保你不會被王手！';

  @override
  String get learnMateInOne => '一步將死';

  @override
  String get learnDefeatTheOpponentsKing => '攻擊敵方的王將';

  @override
  String get learnMateInOneIntro => '如果你的對手無法應將，這局勝利將由你拿下。';

  @override
  String get learnToWinInShogi => 'To win in shogi, check your opponent\'s king such that they cannot defend. This is mate, or tsume.';

  @override
  String get learnDropsCommonDeliverMate => 'Drops are a very common way to deliver mate.';

  @override
  String get learnAttackYourOpponentsKing => '用一種對手不能防禦的方式攻擊對手！';

  @override
  String get learnChooseYourPieceCarefully => 'Choose your piece carefully!';

  @override
  String get learnMateWithADroppedPawnIs => 'Mate with a dropped pawn is illegal - in a real game you would be forfeited!';

  @override
  String get learnMateWithAPushedPawnIs => 'Mate with a pushed pawn is fine.';

  @override
  String get learnMateInOneComplete => '恭喜！這就是你贏得棋局的方式！';

  @override
  String get learnIntermediate => '中級';

  @override
  String get learnBoardSetup => '開局擺設';

  @override
  String get learnHowTheGameStarts => '如何準備一場棋局';

  @override
  String get learnBoardSetupIntro => '兩方對峙，準備開戰。';

  @override
  String get learnThisIsTheInitialPosition => '這就是每一盤將棋開局的盤面！\n請走任意一步棋來繼續。';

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
  String get learnBoardSetupComplete => '恭喜！你已經知道該如何準備一場將棋對局了。';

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
  String get learnAdvanced => '高級';

  @override
  String get learnPieceValue => '棋子的價值';

  @override
  String get learnEvaluatePieceStrength => '對棋子的價值進行評估';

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
  String get learnWhatNext => '下一步';

  @override
  String get learnYouKnowHowToPlayShogi => 'You know how to play shogi, congratulations! Do you want to become a stronger player?';

  @override
  String get learnRegister => '註冊';

  @override
  String get learnGetAFreeLishogiAccount => '創建一個免費帳戶';

  @override
  String get learnExerciseYourTacticalSkills => '練習您的戰術';

  @override
  String get learnShogiResources => '將棋資源';

  @override
  String get learnCuratedShogiResources => '看看我們特別列舉的將棋資源吧！';

  @override
  String get learnPlayPeople => '與玩家對弈';

  @override
  String get learnOpponentsFromAroundTheWorld => '世界各地的對手';

  @override
  String get learnPlayMachine => '與電腦下棋';

  @override
  String get learnTestYourSkillsWithTheComputer => '用電腦挑戰你的技術';

  @override
  String get learnLetsGo => '讓我們開始吧!';

  @override
  String learnStageX(String param) {
    return '階段 $param';
  }

  @override
  String get learnAwesome => '真棒！';

  @override
  String get learnExcellent => '棒極了!';

  @override
  String get learnGreatJob => '做得好！';

  @override
  String get learnPerfect => '完美!';

  @override
  String get learnOutstanding => '優秀！';

  @override
  String get learnWayToGo => '還不錯！';

  @override
  String get learnYesYesYes => '對！就是這樣！';

  @override
  String get learnYoureGoodAtThis => '你很有潛力！';

  @override
  String get learnNailedIt => '正確！';

  @override
  String get learnRightOn => '很不錯！';

  @override
  String learnStageXComplete(String param) {
    return '階段 $param 成功';
  }

  @override
  String get learnNext => '下一手…';

  @override
  String get learnBackToMenu => '回到選單';

  @override
  String get learnPuzzleFailed => '解題失敗！';

  @override
  String get learnRetry => '重試';

  @override
  String get patronDonate => '捐款';

  @override
  String get patronLishogiPatron => 'Lishogi Patron';

  @override
  String get patronBecomePatron => 'Become a Lishogi Patron';

  @override
  String perfStatPerfStats(String param) {
    return '$param戰績';
  }

  @override
  String get perfStatViewTheGames => '查看遊戲紀錄';

  @override
  String get perfStatProvisional => '臨時';

  @override
  String get perfStatNotEnoughRatedGames => '積分賽場次太少，無法計算準確積分。';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return '最近$param場棋局之積分變化：';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return '積分誤差: $param';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return '此數目越低，代表積分越不容易變動。若此數目高於$param，此積分即為暫時性積分。';
  }

  @override
  String get perfStatTotalGames => '總計棋局';

  @override
  String get perfStatRatedGames => '積分棋局';

  @override
  String get perfStatTournamentGames => '聯賽棋局';

  @override
  String get perfStatBerserkedGames => '狂暴模式棋局';

  @override
  String get perfStatTimeSpentPlaying => '奕棋時間';

  @override
  String get perfStatAverageOpponent => '對手平均積分';

  @override
  String get perfStatVictories => '勝場';

  @override
  String get perfStatDefeats => '敗場';

  @override
  String get perfStatDisconnections => '斷線場次';

  @override
  String get perfStatNotEnoughGames => '棋局數不夠多';

  @override
  String perfStatHighestRating(String param) {
    return '最高積分：$param';
  }

  @override
  String perfStatLowestRating(String param) {
    return '最低積分：$param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '從$param1到$param2';
  }

  @override
  String get perfStatWinningStreak => '連勝場數';

  @override
  String get perfStatLosingStreak => '連敗場數';

  @override
  String perfStatLongestStreak(String param) {
    return '最高連勝或連敗場數：$param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return '目前連勝或連敗場數：$param';
  }

  @override
  String get perfStatBestRated => '積分賽勝場之最強對手';

  @override
  String get perfStatWorstRated => '積分賽敗場之最弱對手';

  @override
  String get perfStatGamesInARow => '連續奕棋場數';

  @override
  String get perfStatLessThanOneHour => '兩場間距不到一小時';

  @override
  String get perfStatMaxTimePlaying => '最高奕棋時間';

  @override
  String get perfStatNow => '現在';

  @override
  String get piecesPawn => '步兵';

  @override
  String get piecesLance => '香車';

  @override
  String get piecesKnight => '桂馬';

  @override
  String get piecesSilver => '銀將';

  @override
  String get piecesGold => '金將';

  @override
  String get piecesBishop => '角行';

  @override
  String get piecesRook => '飛車';

  @override
  String get piecesKing => '玉將';

  @override
  String get piecesTokin => '成金';

  @override
  String get piecesPromotedlance => '成香';

  @override
  String get piecesPromotedknight => '成桂';

  @override
  String get piecesPromotedsilver => '成銀';

  @override
  String get piecesHorse => '龍馬';

  @override
  String get piecesDragon => '龍王';

  @override
  String get preferencesPreferences => '偏好設置';

  @override
  String get preferencesGameDisplay => '棋局顯示';

  @override
  String get preferencesBoardLayout => '棋盤佈局';

  @override
  String get preferencesClearHands => 'Hide ghosts of pieces in hand';

  @override
  String get preferencesHandsBackground => 'Show background behind pieces in hand';

  @override
  String get preferencesPieceAnimation => '棋子動畫';

  @override
  String get preferencesBoardHighlightsLastDests => 'Board highlights - last move/drop';

  @override
  String get preferencesBoardHighlightsCheck => 'Board highlights - check';

  @override
  String get preferencesPieceDestinations => '棋子目的地（有效着法与预先走棋）';

  @override
  String get preferencesDropDestinations => '棋駒著法提示';

  @override
  String get preferencesBoardCoordinates => '棋盤座標';

  @override
  String get preferencesMoveListWhilePlaying => '遊戲進行時顯示棋譜';

  @override
  String get preferencesColorName => 'Name used for individual players';

  @override
  String get preferencesDisplayTouchSquareOverlay => 'Square highlight overlay on touch devices';

  @override
  String get preferencesZenMode => '禪意模式';

  @override
  String get preferencesDisplayBoardResizeHandle => '顯示大小調整區塊';

  @override
  String get preferencesOnlyOnInitialPosition => '只從起始局面開始';

  @override
  String get preferencesShogiClock => 'Shogi clock';

  @override
  String get preferencesTenthsOfSeconds => '十分之一秒';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '當剩餘時間小於10秒';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '時間不足時聲音提醒';

  @override
  String get preferencesGiveMoreTime => '給對方更多時間';

  @override
  String get preferencesGameBehavior => '對局行為';

  @override
  String get preferencesHowDoYouMovePieces => '要如何移動棋駒呢？';

  @override
  String get preferencesClickTwoSquares => '點擊棋駒及目標位置';

  @override
  String get preferencesDragPiece => '拖曳移動';

  @override
  String get preferencesBothClicksAndDrag => '兩者都行';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => '預先走棋（在對方思考之時下棋）';

  @override
  String get preferencesTakebacksWithOpponentApproval => '悔棋（需經過對手同意）';

  @override
  String get preferencesInCasualGamesOnly => '僅限於非正式棋局';

  @override
  String get preferencesMoveConfirmation => '走棋確認';

  @override
  String get preferencesInCorrespondenceGames => '在通訊棋戰中';

  @override
  String get preferencesCorrespondenceAndUnlimited => '通信和無限';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '確認投降或和局請求';

  @override
  String get preferencesInputMovesWithTheKeyboard => '使用鍵盤輸入棋步';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => 'Scroll on the board to replay moves';

  @override
  String get preferencesWesternNotation => '西洋記法';

  @override
  String get preferencesJapaneseNotation => '日本記法';

  @override
  String get preferencesKitaoKawasakiNotation => '北尾-川崎記法';

  @override
  String get preferencesKifNotation => 'Kif notation';

  @override
  String get preferencesYorozuyaNotation => 'Yorozuya notation';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '已儲存您的設定。';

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
  String get puzzlePuzzleThemes => '訓練主題';

  @override
  String get puzzleRecommended => '推薦';

  @override
  String get puzzlePhases => '序盤・中盤・終盤';

  @override
  String get puzzleMotifs => '王手手法';

  @override
  String get puzzleLengths => '手數';

  @override
  String get puzzleMates => '王手';

  @override
  String get puzzleGoals => '目標';

  @override
  String get puzzleOrigin => '來源';

  @override
  String get puzzleDidYouLikeThisPuzzle => '您喜歡這個題目嗎？';

  @override
  String get puzzleVoteToLoadNextOne => '請投票以跳至下一題！';

  @override
  String puzzleYourPuzzleRatingX(String param) {
    return '您的解題等級：$param';
  }

  @override
  String puzzleFindTheBestMoveForX(String param) {
    return '找出$param的最善手';
  }

  @override
  String get puzzleToGetPersonalizedPuzzles => '得到個人推薦題目：';

  @override
  String puzzlePuzzleId(String param) {
    return '問題編號$param';
  }

  @override
  String get puzzlePuzzleOfTheDay => '每日一題';

  @override
  String get puzzleClickToSolve => '點擊以解題';

  @override
  String get puzzleBestMove => '最善手！';

  @override
  String get puzzleKeepGoing => '繼續...';

  @override
  String get puzzlePuzzleSuccess => '成功！';

  @override
  String get puzzlePuzzleComplete => '解題完成！';

  @override
  String get puzzleNotTheMove => '不是這步！';

  @override
  String get puzzleTrySomethingElse => '試試別步。';

  @override
  String puzzleRatingX(String param) {
    return '等級：$param';
  }

  @override
  String get puzzleHidden => '已被隱藏';

  @override
  String puzzlePuzzleSource(String param) {
    return '來源：$param';
  }

  @override
  String get puzzleContinueTraining => '繼續練習';

  @override
  String get puzzleDifficultyLevel => '難易度';

  @override
  String get puzzleNormal => '普通';

  @override
  String get puzzleEasier => '簡單';

  @override
  String get puzzleEasiest => '最簡單';

  @override
  String get puzzleHarder => '困難';

  @override
  String get puzzleHardest => '最困難';

  @override
  String get puzzleAddAnotherTheme => '新增其他訓練主題';

  @override
  String get puzzleJumpToNextPuzzleImmediately => '立即跳到下一個題目';

  @override
  String get puzzlePuzzleDashboard => '訓練成績紀錄';

  @override
  String get puzzlePuzzleDashboardSubtitle => 'Train, analyse, improve';

  @override
  String get puzzleImprovementAreas => '弱項';

  @override
  String get puzzleImprovementAreasSubtitle => 'Train these to optimize your progress!';

  @override
  String get puzzleStrengths => '強項';

  @override
  String get puzzleStrengthsSubtitle => 'You perform the best in these themes';

  @override
  String get puzzleHistory => '解題紀錄';

  @override
  String get puzzleSolved => '已解決';

  @override
  String get puzzleFailed => '失敗';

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
  String puzzlePlayedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已被嘗試$count次',
    );
    return '$_temp0';
  }

  @override
  String get puzzleThemeAdvantage => '優勢';

  @override
  String get puzzleThemeAdvantageDescription => '把握機會取得優勢！';

  @override
  String get puzzleThemeCrushing => '逆轉';

  @override
  String get puzzleThemeCrushingDescription => '察覺對方的惡手並取得極大優勢。';

  @override
  String get puzzleThemeEquality => '互角';

  @override
  String get puzzleThemeEqualityDescription => '從劣勢局面挽回或保持雙方勢力的均衡。';

  @override
  String get puzzleThemeEndgame => '終盤';

  @override
  String get puzzleThemeEndgameDescription => '棋局最後階段時使用的戰術';

  @override
  String get puzzleThemeFork => '抓雙';

  @override
  String get puzzleThemeForkDescription => 'A move where the moved piece attacks two opponent pieces at once.';

  @override
  String get puzzleThemeLong => '長手數詰';

  @override
  String get puzzleThemeLongDescription => '五步獲勝';

  @override
  String get puzzleThemeMate => '將死';

  @override
  String get puzzleThemeMateDescription => '以個人的力量詰死對方';

  @override
  String get puzzleThemeMateIn1 => '1 手詰';

  @override
  String get puzzleThemeMateIn1Description => '用一手詰死對方的王將';

  @override
  String get puzzleThemeMateIn3 => '3 手詰';

  @override
  String get puzzleThemeMateIn3Description => '用三手詰死對方的王將';

  @override
  String get puzzleThemeMateIn5 => '5 手詰';

  @override
  String get puzzleThemeMateIn5Description => '用五手詰死對方的王將';

  @override
  String get puzzleThemeMateIn7 => '7 手詰';

  @override
  String get puzzleThemeMateIn7Description => '用七手詰死對方的王將';

  @override
  String get puzzleThemeMateIn9 => '9 手以上詰';

  @override
  String get puzzleThemeMateIn9Description => '找出長手數將死手順';

  @override
  String get puzzleThemeMiddlegame => '中局';

  @override
  String get puzzleThemeMiddlegameDescription => '在棋局中段使用的戰術';

  @override
  String get puzzleThemeOneMove => '一步題';

  @override
  String get puzzleThemeOneMoveDescription => '只有一步的題目';

  @override
  String get puzzleThemeOpening => '序盤';

  @override
  String get puzzleThemeOpeningDescription => '在棋局開始使用的戰術';

  @override
  String get puzzleThemePin => '牽制';

  @override
  String get puzzleThemePinDescription => 'A tactic involving pins, where a piece is unable to move without revealing an attack on a higher value piece.';

  @override
  String get puzzleThemeSacrifice => '棄子';

  @override
  String get puzzleThemeSacrificeDescription => '需要犧牲棋駒而在幾手後取得優勢的戰術';

  @override
  String get puzzleThemeShort => '短手數詰';

  @override
  String get puzzleThemeShortDescription => '三步取勝';

  @override
  String get puzzleThemeHealthyMix => '混合式出題';

  @override
  String get puzzleThemeHealthyMixDescription => '這裡面甚麼類型的題目都有，而且你無法預知。準備好，如同一般對局一樣解題！';

  @override
  String get puzzleThemeTsume => '詰將棋';

  @override
  String get puzzleThemeTsumeDescription => '你的目標是將死你的對手。每一手都必須為王手。';

  @override
  String get puzzleThemeStrikingPawn => '叩擊歩';

  @override
  String get puzzleThemeStrikingPawnDescription => '在對方步兵以外的棋駒前打入步兵以進行施壓的手筋';

  @override
  String get puzzleThemeJoiningPawn => '繼步';

  @override
  String get puzzleThemeJoiningPawnDescription => '在對方的步兵前方打入步兵犧牲，再打入一枚步兵的進攻手筋。';

  @override
  String get puzzleThemeEdgeAttack => '端攻';

  @override
  String get puzzleThemeEdgeAttackDescription => '攻擊一筋或九筋的戰術';

  @override
  String get puzzleThemeVeryLong => '長問題';

  @override
  String get puzzleThemeVeryLongDescription => '七步或以上獲勝';

  @override
  String get puzzleThemeLishogiGames => '來自Lishogi對局';

  @override
  String get puzzleThemeLishogiGamesDescription => '從Lishogi對局出的謎題';

  @override
  String get puzzleThemeOtherSources => '來自其他資源';

  @override
  String get puzzleThemeOtherSourcesDescription => 'Many thanks to everyone who submitted or allowed Lishogi to use these puzzles!';

  @override
  String get searchSearch => '搜尋';

  @override
  String get settingsSettings => '設定';

  @override
  String get settingsCloseAccount => '關閉帳號';

  @override
  String get settingsClosingIsDefinitive => '您確定要刪除帳號嗎?這是不能挽回的';

  @override
  String get settingsCantOpenSimilarAccount => '即使名稱大小寫不同，您也不能使用相同的名稱開設新帳戶';

  @override
  String get settingsChangedMindDoNotCloseAccount => '我改變主意了，不要關閉我的帳號';

  @override
  String get settingsCloseAccountExplanation => '您真的確定要刪除帳戶嗎？ 關閉帳戶是永久性的決定， 您將「永遠無法」再次登錄。';

  @override
  String get settingsThisAccountIsClosed => '此帳號已被關閉。';

  @override
  String get shogi => '將棋';

  @override
  String get playWithAFriend => '和好友下棋';

  @override
  String get playWithTheMachine => '和電腦下棋';

  @override
  String get playOtherPlayers => 'Play other players';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '請分享這個網址以邀人下棋';

  @override
  String get gameOver => '遊戲結束';

  @override
  String get waitingForOpponent => '等待對手';

  @override
  String get waiting => '請稍等';

  @override
  String get yourTurn => '輪到您了';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return 'Defeated $param1 level $param2';
  }

  @override
  String get level => '難度';

  @override
  String levelX(String param) {
    return 'Level $param';
  }

  @override
  String get toggleTheChat => '聊天開關';

  @override
  String get chat => '聊天室';

  @override
  String get page => '頁';

  @override
  String get resign => '投了';

  @override
  String get checkmate => '詰死';

  @override
  String get stalemate => '逼和';

  @override
  String get resignation => 'Resignation';

  @override
  String get check => '王手';

  @override
  String get impasse => '僵局';

  @override
  String get repetition => '連續王手';

  @override
  String get perpetualCheck => '將死';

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
  String get gote => '後手';

  @override
  String get white => '白方';

  @override
  String get sente => '先手';

  @override
  String get black => '黑方';

  @override
  String get shitate => '下手';

  @override
  String get uwate => '上手';

  @override
  String get randomColor => '隨機選色';

  @override
  String get createAGame => '開始對局';

  @override
  String xIsVictorious(String param) {
    return '$param勝利';
  }

  @override
  String youPlayAsX(String param) {
    return 'You play as $param';
  }

  @override
  String get itsYourTurn => '您的回合!';

  @override
  String get cheatDetected => '偵測到作弊行為';

  @override
  String get newOpponent => '換個對手';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '您的對手想和你複賽';

  @override
  String get joinTheGame => '加入這盤棋';

  @override
  String get registeredJoinTheGame => 'Only registered users can join games from other registered users';

  @override
  String get outsideYourRating => 'Your rating is outside the allowed range for this game';

  @override
  String get gamesOutsideYourRatingRange => 'Show games outside your rating range';

  @override
  String xPlays(String param) {
    return '$param to play';
  }

  @override
  String get opponentLeftChoices => '對方可能已經離開遊戲。您可以選擇：取勝、和棋或等待對方走棋。';

  @override
  String get forceResignation => '取勝';

  @override
  String get forceDraw => '和棋';

  @override
  String get talkInChat => '請在聊天室裡文明一點';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => '第一個訪問該網址的人將與您下棋。';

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
  String get requestAComputerAnalysis => '請求電腦分析';

  @override
  String get computerAnalysis => '電腦分析';

  @override
  String get computerAnalysisAvailable => '電腦分析可用';

  @override
  String get analysis => '分析棋局';

  @override
  String get analysisDescription => 'Analyse shogi positions and variations on an interactive shogi board';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get serverAnalysis => 'Server analysis';

  @override
  String get usingServerAnalysis => '使用伺服器分析';

  @override
  String get loadingEngine => '正在載入引擎 ...';

  @override
  String get cloudAnalysis => '雲端分析';

  @override
  String get localAnalysis => 'Local analysis';

  @override
  String get goDeeper => '深入分析';

  @override
  String get showThreat => '顯示敵方威脅';

  @override
  String get inLocalBrowser => '在本地瀏覽器';

  @override
  String get toggleLocalEvaluation => '使用您當地的伺服器分析';

  @override
  String get promoteVariation => '增加變化';

  @override
  String get makeMainLine => '將這步棋導入主要流程中';

  @override
  String get deleteFromHere => '從這處開始刪除';

  @override
  String get forceVariation => '移除變化';

  @override
  String get move => '走棋';

  @override
  String get capture => '吃子';

  @override
  String get close => '關閉';

  @override
  String get unknown => '未知';

  @override
  String averageRatingX(String param) {
    return '平均評分: $param';
  }

  @override
  String get noGameFound => '未找到遊戲';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get returnToHomepage => 'Return to homepage';

  @override
  String get kif => 'KIF';

  @override
  String get csa => 'CSA';

  @override
  String get importKif => '匯入 .KIF檔案';

  @override
  String get importCsa => 'Import CSA';

  @override
  String get delete => '刪除';

  @override
  String get deleteThisImportedGame => '刪除這局匯入的棋局?';

  @override
  String get replayMode => '重播模式';

  @override
  String get realtimeReplay => '根據真實時間重播';

  @override
  String get byCPL => '以CPL重播';

  @override
  String get bestMoveArrow => '最佳移動的箭頭';

  @override
  String get evaluationGauge => '棋力估計表';

  @override
  String get multipleLines => '路線分析線';

  @override
  String get cpus => 'CPU數';

  @override
  String get memory => '記憶體';

  @override
  String get infiniteAnalysis => '無限分析';

  @override
  String get removesTheDepthLimit => '取消深度限制，使您的電腦發熱。';

  @override
  String get blunder => '惡手';

  @override
  String get blunders => '惡手';

  @override
  String get mistake => '錯誤';

  @override
  String get mistakes => '錯誤';

  @override
  String get inaccuracy => '輕微失誤';

  @override
  String get inaccuracies => '輕微失誤';

  @override
  String get moveTimes => '走棋時間';

  @override
  String get flipBoard => '翻轉棋盤';

  @override
  String get offerDraw => '提出和棋';

  @override
  String get offerAdjournment => 'Offer adjournment';

  @override
  String get offerResumption => 'Offer resumption';

  @override
  String get acceptResumption => 'Accept resumption';

  @override
  String get draw => '和棋';

  @override
  String get gameAdjourned => 'Game was adjourned';

  @override
  String get gameResumed => 'Game was resumed';

  @override
  String get currentGames => '現在對局';

  @override
  String get viewInFullSize => '在整個網頁裡觀看棋局';

  @override
  String get logOut => '登出';

  @override
  String get signIn => '登入';

  @override
  String get youNeedAnAccountToDoThat => '請註冊以完成該操作';

  @override
  String get signUp => '註冊';

  @override
  String get computersAreNotAllowedToPlay => '電腦與電腦輔助棋手不允許參加對弈。對弈時，請勿從國際象棋引擎、資料庫以及其他棋手那裡獲取幫助。另外，強烈建議不要創建多個帳號；過分地使用多個帳號將導致封號。';

  @override
  String get games => '棋局';

  @override
  String get forum => '論壇';

  @override
  String get forumDescription => 'Shogi discussions and feedback about Lishogi development';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1發帖：$param2';
  }

  @override
  String get latestForumPosts => '最新論壇貼文';

  @override
  String get players => '棋手';

  @override
  String get friends => '朋友';

  @override
  String get discussions => '對話';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get minutesPerSide => '每方分鐘數';

  @override
  String get variant => '變體';

  @override
  String get variants => '變體';

  @override
  String get timeControl => '時間限制';

  @override
  String get realTime => '實時棋局';

  @override
  String get correspondence => '通信棋局';

  @override
  String get daysPerTurn => '每步允許天數';

  @override
  String get oneDay => '一天';

  @override
  String get time => '時間';

  @override
  String get rating => '評級';

  @override
  String get ratingStats => '評分數據';

  @override
  String get username => '用戶名';

  @override
  String get usernameOrEmail => '用戶名或電郵地址';

  @override
  String get changeUsername => '更改用戶名';

  @override
  String get changeUsernameNotSame => '只能更改字母大小字。例如，將「johndoe」變成「JohnDoe」。';

  @override
  String get changeUsernameDescription => '更改用戶名。您最多可以更改一次字母大小寫。';

  @override
  String get password => '密碼';

  @override
  String get changePassword => '更改密碼';

  @override
  String get changeEmail => '更改電郵地址';

  @override
  String get email => '電郵地址';

  @override
  String get passwordReset => '重置密碼';

  @override
  String get loginByEmail => 'Log in by email';

  @override
  String get rank => '排名';

  @override
  String rankX(String param) {
    return '排名：$param';
  }

  @override
  String get gamesPlayed => '盤棋已結束';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => '取消';

  @override
  String get start => 'Start';

  @override
  String get timeOut => '時間到';

  @override
  String get drawOfferSent => '和棋請求已發送';

  @override
  String get drawOfferAccepted => '同意和棋';

  @override
  String get drawOfferCanceled => '和棋取消';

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
  String get yourOpponentOffersADraw => '您的對手提出和棋';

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
  String get makeASealedMove => 'Make a move, that will be played after the game is resumed';

  @override
  String get waitingForASealedMove => 'Waiting for the opponent to make a sealed move';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒絕';

  @override
  String get playingRightNow => '正在對局';

  @override
  String get eventInProgress => '正在進行';

  @override
  String get finished => '已結束';

  @override
  String finishesX(String param) {
    return '$param 後結束';
  }

  @override
  String get abortGame => '中止本局';

  @override
  String get gameAborted => '棋局已中止';

  @override
  String get rules => 'Rules';

  @override
  String get standard => '標準';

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
  String get unlimited => '無限';

  @override
  String get mode => '模式';

  @override
  String get casual => '非定級';

  @override
  String get rated => '積分';

  @override
  String get casualTournament => '非定级';

  @override
  String get ratedTournament => '積分';

  @override
  String get rematch => '重賽';

  @override
  String get rematchOfferSent => '重賽請求已發送';

  @override
  String get rematchOfferAccepted => '重賽請求被接受';

  @override
  String get rematchOfferCanceled => '重賽請求被取消';

  @override
  String get rematchOfferDeclined => '重賽請求被拒絕';

  @override
  String get viewRematch => '觀看重賽';

  @override
  String get confirmMove => '確認移動';

  @override
  String get play => '下棋';

  @override
  String get inbox => '收件箱';

  @override
  String get streamerManager => 'Streamer manager';

  @override
  String get coachManager => '教練管理';

  @override
  String get chatRoom => '聊天室';

  @override
  String get loginToChat => '登入以聊天';

  @override
  String get youHaveBeenTimedOut => '由於時間原因您不能發言';

  @override
  String get composeMessage => '寫信息';

  @override
  String get subject => '主題';

  @override
  String get send => '發送';

  @override
  String get incrementInSeconds => '增加秒數';

  @override
  String get byoyomiInSeconds => '秒讀';

  @override
  String get numberOfPeriods => '考慮時間';

  @override
  String get freeOnlineShogi => '免費線上將棋';

  @override
  String get exportGames => '導出棋局';

  @override
  String get export => '會出';

  @override
  String get ratingRange => '對方級別範圍';

  @override
  String get thisAccountViolatedTos => '此帳號違反了Lishogi的使用規定';

  @override
  String get proposeATakeback => '請求悔棋';

  @override
  String get takebackPropositionSent => '悔棋請求已發送';

  @override
  String get takebackPropositionDeclined => '悔棋請求被拒絕';

  @override
  String get takebackPropositionAccepted => '同意悔棋';

  @override
  String get takebackPropositionCanceled => '悔棋請求已取消';

  @override
  String get yourOpponentProposesATakeback => '對手請求悔棋';

  @override
  String get bookmarkThisGame => '收藏該棋局';

  @override
  String get tournament => '錦標賽';

  @override
  String get tournamentLeaderboard => '錦標賽排行榜';

  @override
  String get tournaments => '錦標賽';

  @override
  String get myTournaments => 'My tournaments';

  @override
  String get tournamentPoints => '錦標賽得分';

  @override
  String get viewTournament => '觀看錦標賽';

  @override
  String get backToTournament => '返回錦標賽主頁';

  @override
  String get thematic => '特殊開局';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return '您目前的評分$param為臨時評分';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '您的 $param1 積分 ($param2) 過高';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '您本週最高 $param1 積分 ($param2) 過高';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '您的 $param1 積分 ($param2) 過低';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '在$param2模式下的評分大於$param1';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '在$param2模式下的評分小於$param1';
  }

  @override
  String mustBeInTeam(String param) {
    return '需要在$param團隊內';
  }

  @override
  String youAreNotInTeam(String param) {
    return '您不在$param團隊中';
  }

  @override
  String get backToGame => '返回棋局';

  @override
  String get siteDescription => '免費的線上將棋平台。用簡單的界面開始對局。毋須註冊，沒有廣告，也不需要任何插件。和電腦、朋友或是隨機對手來上一局！';

  @override
  String get shogiDescription => '將棋，是一種兩人戰略棋盤遊戲，在日本已有數百年曆史。由於它與西方國際象棋遊戲相似，它通常被稱為“日本像棋”，但其獨特的規則使其本身成為一種獨特的遊戲。';

  @override
  String learnShogiHereX(String param) {
    return '如果您不熟悉將棋規則，請查看 - $param。';
  }

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1加入$param2隊';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1組建$param2隊';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param開始直播';
  }

  @override
  String get averageElo => '平均級別';

  @override
  String get location => '所在地';

  @override
  String get filterGames => '篩選棋局';

  @override
  String get reset => '重置';

  @override
  String get apply => '套用';

  @override
  String get save => '儲存';

  @override
  String get leaderboard => '排行榜';

  @override
  String get leaderboards => 'Leaderboards';

  @override
  String get bestPlayersInVariousCategories => '各類別的最佳棋手';

  @override
  String topXPlayersInY(String param1, String param2) {
    return '首 $param1 $param2最佳棋手，按評分排序';
  }

  @override
  String get pasteTheKifCsaStringHere => '將 KIF 或是 CSA 棋譜在這裡貼上';

  @override
  String get fromPosition => '自定義局面';

  @override
  String get continueFromHere => '從此處繼續';

  @override
  String get toStudy => '研究';

  @override
  String get importGame => '導入棋局';

  @override
  String get importCategory => 'Import';

  @override
  String get importedGame => '已會入遊戲。';

  @override
  String importedByX(String param) {
    return 'Imported by $param';
  }

  @override
  String get importGameKifCsaExplanation => '貼上對局的 KIF 或是 CSA 棋譜可以進行棋局瀏覽、電腦分析、棋局聊天室與分享的連結。';

  @override
  String get thisIsAShogiCaptcha => 'This is a shogi CAPTCHA.';

  @override
  String get clickOnTheBoardToMakeYourMove => '點擊棋盤走棋以證明您是人類。';

  @override
  String get captcha_fail => '請完成驗證。';

  @override
  String get notACheckmate => '沒有詰';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param to checkmate in one move';
  }

  @override
  String get retry => '重試';

  @override
  String get reconnecting => '重新連接中';

  @override
  String get noFriendsOnline => '沒有好友在線';

  @override
  String get favoriteOpponents => '最喜歡的對手';

  @override
  String get follow => '關注';

  @override
  String get following => '已關注';

  @override
  String get followers => 'Followers';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => '取消關注';

  @override
  String get block => '加入黑名單';

  @override
  String get blocked => '已加入黑名單';

  @override
  String get unblock => '移除出黑名單';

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
    return '$param1開始關注$param2';
  }

  @override
  String get more => '更多';

  @override
  String get memberSince => '註冊日期';

  @override
  String lastSeenActive(String param) {
    return '最近登入 $param';
  }

  @override
  String get challengeToPlay => '挑戰';

  @override
  String get viewChallenge => 'View challenge';

  @override
  String get noChallenges => 'No challenges';

  @override
  String get player => '棋手';

  @override
  String get list => '列表';

  @override
  String get graph => '圖表';

  @override
  String get openTournaments => '公開錦標賽';

  @override
  String get duration => '持續時間';

  @override
  String get winner => '勝利者';

  @override
  String get standing => '名次';

  @override
  String get createANewTournament => '建立新的錦標賽';

  @override
  String get tournamentCalendar => '錦標賽日程';

  @override
  String get conditionOfEntry => '加入限制:';

  @override
  String get advancedSettings => '高級設定';

  @override
  String get safeTournamentName => '幫錦標賽挑選一個適合的名字';

  @override
  String get inappropriateNameWarning => '即便只是一點點的違規都有可能導致您的帳號被封鎖。';

  @override
  String get emptyTournamentAnimalName => 'Leave empty to name the tournament after a random animal.';

  @override
  String get makePrivateTournament => '把錦標賽設定為私人，並設定密碼來限制進入。';

  @override
  String get join => '加入';

  @override
  String get askToJoin => 'Ask to join';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get pause => 'Pause';

  @override
  String get denied => 'Denied';

  @override
  String get withdraw => '離開';

  @override
  String get points => '分數';

  @override
  String get wins => '勝';

  @override
  String get losses => '負';

  @override
  String get tournamentPairingsAreNowClosed => '此錦標賽的對手配對已結束。';

  @override
  String standByX(String param) {
    return '$param準備好，你馬上要開始對棋了！';
  }

  @override
  String get waitingForPlayersToPair => 'Waiting for more players to start pairing...';

  @override
  String get youArePlaying => '等待對手中';

  @override
  String get winRate => '勝率';

  @override
  String get berserkRate => '快棋率';

  @override
  String get performance => '表現';

  @override
  String get tournamentComplete => '錦標賽結束';

  @override
  String get movesPlayed => '步數';

  @override
  String xWins(String param) {
    return '$param wins';
  }

  @override
  String get draws => '和棋';

  @override
  String get averageOpponent => '平均對手評分';

  @override
  String get boardEditor => '棋盤編輯器';

  @override
  String get editorDescription => 'Load shogi positions or create your own shogi position on a shogi board editor';

  @override
  String get handicaps => '讓子：';

  @override
  String get handicap => '讓子';

  @override
  String get startPosition => '初始佈局';

  @override
  String get clearBoard => '清空棋盤';

  @override
  String fillXHand(String param) {
    return 'Fill hand of $param';
  }

  @override
  String get isPrivate => '私人';

  @override
  String reportXToModerators(String param) {
    return '將$param報告給管理人員';
  }

  @override
  String gameCompletionRate(String param) {
    return '棋局完成率：$param';
  }

  @override
  String get profile => '資料';

  @override
  String get editProfile => '編輯資料';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get biography => '個人簡介';

  @override
  String get country => '國家';

  @override
  String get socialMediaLinks => '官方社群連結';

  @override
  String get watchLishogiTV => '觀看Lishogi TV';

  @override
  String get watchLishogiTVDescription => 'Sit back, relax, and watch the best Lishogi players compete on Lishogi TV';

  @override
  String get previouslyOnLishogiTV => '過去的Lishogi TV對局';

  @override
  String get onlinePlayers => '在線棋手';

  @override
  String get onlineBots => 'Online bots';

  @override
  String get activePlayers => '活躍棋手';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '注意，這盤棋是計分的，但是沒有計時！';

  @override
  String get goodMove => '好棋';

  @override
  String get brilliantMove => 'Brilliant move';

  @override
  String get bestMove => '最佳着法！';

  @override
  String get success => '大功告成！';

  @override
  String get thankYou => '謝謝！';

  @override
  String fromGameLink(String param) {
    return '來自對局 $param';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => '移动棋子后自动进入下一盘棋';

  @override
  String get autoSwitch => '自动更换';

  @override
  String get puzzles => '題目';

  @override
  String get reportPuzzle => 'Report puzzle';

  @override
  String get reportPuzzleReason => 'Why should the puzzle be removed?';

  @override
  String get tournamentWinners => '比赛赢家';

  @override
  String get name => '名';

  @override
  String get description => '描述';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get help => '幫助：';

  @override
  String get createANewTopic => '新话题';

  @override
  String get yourTeamBoards => 'Your team boards';

  @override
  String get topics => '话题';

  @override
  String get posts => '貼文';

  @override
  String get lastPost => '最近貼文';

  @override
  String get replies => '回复';

  @override
  String get replyToThisTopic => '回复此话题';

  @override
  String get reply => '回复';

  @override
  String get message => '信息';

  @override
  String xIsTyping(String param) {
    return '$param is typing...';
  }

  @override
  String get createTheTopic => '创建话题';

  @override
  String get reportAUser => '举报用户';

  @override
  String get user => '用户';

  @override
  String get reason => '原因';

  @override
  String get whatIsIheMatter => '举报原因？';

  @override
  String get cheat => '作弊';

  @override
  String get insult => '侮辱';

  @override
  String get troll => '钓鱼';

  @override
  String get other => '其他';

  @override
  String get reportDescriptionHelp => '附上游戏的网址解释该用户的行为问题';

  @override
  String get error_provideOneCheatedGameLink => '請提供至少一局作弊棋局的連結。';

  @override
  String by(String param) {
    return '$param作';
  }

  @override
  String get thisTopicIsNowClosed => '本话题已关闭。';

  @override
  String get notes => '筆記';

  @override
  String get typePrivateNotesHere => '在此輸入私人筆記';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Write a private note about this user';

  @override
  String get noNoteYet => 'No note yet';

  @override
  String get invalidUsernameOrPassword => '用户名或密碼錯誤';

  @override
  String get incorrectPassword => '舊密碼錯誤';

  @override
  String get invalidAuthenticationCode => '驗證碼無效';

  @override
  String get emailMeALink => '通過電郵發送連結給我';

  @override
  String get currentPassword => '目前密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get newPasswordAgain => '重複新密碼';

  @override
  String get clockInitialTime => '棋鐘起始時間';

  @override
  String get clockIncrement => '加秒';

  @override
  String get clockByoyomi => '秒讀';

  @override
  String get privacy => '隱私';

  @override
  String get letOtherPlayersFollowYou => '允许其他玩家关注';

  @override
  String get letOtherPlayersChallengeYou => '允许其他玩家挑战';

  @override
  String get letOtherPlayersInviteYouToStudy => '允許其他棋手邀請你參加研討';

  @override
  String get sound => '聲音';

  @override
  String get none => '無';

  @override
  String get fast => '快';

  @override
  String get normal => '普通';

  @override
  String get slow => '慢';

  @override
  String get compact => 'Compact';

  @override
  String get insideTheBoard => '棋盤內';

  @override
  String get outsideTheBoard => '棋盤外';

  @override
  String get edgeOfTheBoard => '盤面邊緣';

  @override
  String get onSlowGames => '慢棋時';

  @override
  String get always => '總是';

  @override
  String get never => '永不';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1参加$param2';
  }

  @override
  String get victory => '成功！';

  @override
  String get youWon => 'You won';

  @override
  String get defeat => '戰敗';

  @override
  String get youLost => 'You lost';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下贏了$param2';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下輸給了$param2';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1在$param3模式下和$param2平手';
  }

  @override
  String get timeline => '时间线';

  @override
  String get starting => '开始时间：';

  @override
  String get ending => 'Ending:';

  @override
  String get allInformationIsPublicAndOptional => '所有資料是公開的，同時是可選的。';

  @override
  String get biographyDescription => 'Talk about yourself, your interests, what you like in shogi, your favourite openings, players, ...';

  @override
  String get listBlockedPlayers => '显示黑名单用户列表';

  @override
  String get human => '人类';

  @override
  String get bots => 'Bots';

  @override
  String get computer => '电脑';

  @override
  String get side => '方';

  @override
  String get clock => '鐘';

  @override
  String get opponent => '对手';

  @override
  String get learnMenu => '學棋';

  @override
  String get studyMenu => '研究';

  @override
  String get community => '社區';

  @override
  String get tools => '工具';

  @override
  String get increment => '加秒';

  @override
  String get byoyomi => '秒讀';

  @override
  String get periods => '考慮時間';

  @override
  String get error_required => '本项必填';

  @override
  String get error_email => '电邮地址无效';

  @override
  String get error_email_acceptable => '不接受此电邮地址';

  @override
  String get error_email_unique => '电邮地址已被使用';

  @override
  String get error_email_different => '這已經是您的電郵地址';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return '允许评级范围±$param';
  }

  @override
  String get onlyFriends => '只允許好友';

  @override
  String get menu => '菜单';

  @override
  String tpTimeSpentPlaying(String param) {
    return '花在下棋上的时间：$param';
  }

  @override
  String get watchGames => '觀看對局直播';

  @override
  String tpTimeSpentOnTV(String param) {
    return '花在Lishogi TV觀看直播的時間：$param';
  }

  @override
  String get watch => '觀看';

  @override
  String get streamersMenu => '實況主';

  @override
  String get webmasters => '網站管理員';

  @override
  String aboutX(String param) {
    return '關於 $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 is a free ($param2), libre, no-ads, open source shogi server.';
  }

  @override
  String get really => '真的';

  @override
  String get contribute => '協助';

  @override
  String get termsOfService => '服務條款';

  @override
  String get sourceCode => '原始碼';

  @override
  String get simultaneousExhibitions => '車輪戰';

  @override
  String xSimul(String param) {
    return '$param simul';
  }

  @override
  String get simulComplete => 'Simul complete';

  @override
  String get backToSimul => 'Back to simul';

  @override
  String get host => '主持';

  @override
  String hostColorX(String param) {
    return '主持者使用旗子顏色:$param';
  }

  @override
  String get createdSimuls => '最近开始的同步赛';

  @override
  String get hostANewSimul => '主持新同步赛';

  @override
  String get yourPendingSimuls => 'Your pending simuls';

  @override
  String get noSimulFound => '找不到该同步赛';

  @override
  String get noSimulExplanation => '此車輪戰不存在。';

  @override
  String get returnToSimulHomepage => '返回表演赛主页';

  @override
  String get aboutSimul => '車輪戰涉及到一個人同時和幾位棋手下棋。';

  @override
  String get aboutSimulImage => '在50个对手中，菲舍尔赢了47局，和了2局，输了1局。';

  @override
  String get aboutSimulRealLife => '这个概念来自真实的国际赛事。 在现实中，这涉及到主持在桌与桌之间来回穿梭走棋。';

  @override
  String get aboutSimulRules => '当表演赛开始的时候， 每个玩家都与主持开始对弈， 而主持用白方。 当所有的对局都结束时，表演赛就结束了。';

  @override
  String get aboutSimulSettings => '表演赛总是不定级的。 复赛、悔棋和\"加时\"功能将被禁用。';

  @override
  String get whenCreateSimul => '當您創建車輪戰時，您要同時跟幾個棋手一起下棋。';

  @override
  String get simulVariantsHint => '如果您选择几个变体，每个玩家都要选择下哪一种。';

  @override
  String get simulClockHint => '菲舍爾時鐘設定。棋手越多，您需要的時間可能就越多。';

  @override
  String get simulAddExtraTime => '您可以給您的時鍾多加點時間以幫助您應對車輪戰。';

  @override
  String get simulHostExtraTime => '主持人的额外时间';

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
  String get simulDescription => '同步描述';

  @override
  String get anythingTellParticipants => '有什麼想對參與者說的話嗎？';

  @override
  String get lishogiTournaments => 'Lishogi 錦標賽';

  @override
  String get tournamentShields => '錦標賽徽章';

  @override
  String get averageCentipawnLoss => '平均厘兵损失';

  @override
  String get keyboardShortcuts => '快捷键';

  @override
  String get keyMoveBackwardOrForward => '后退/前进';

  @override
  String get keyGoToStartOrEnd => '跳到开始/结束';

  @override
  String get keyShowOrHideComments => '显示/隐藏评论';

  @override
  String get keyEnterOrExitVariation => '进入/退出变体';

  @override
  String get newTournament => '新比赛';

  @override
  String get tournamentHomeTitle => '將棋錦標賽設有各種時間控制和變體';

  @override
  String get tournamentHomeDescription => 'Play fast-paced shogi tournaments! Join an official scheduled tournament, or create your own. Bullet, Blitz, Classical and more options available for endless shogi fun.';

  @override
  String get tournamentNotFound => '找不到该比赛';

  @override
  String get tournamentDoesNotExist => '沒有這個比賽。';

  @override
  String get tournamentMayHaveBeenCanceled => '它可能已被取消，假如所有的对手在比赛开始之前离开。';

  @override
  String get returnToTournamentsHomepage => '返回比赛主页';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return 'Monthly $param rating distribution';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return '您的$param1分数是$param2分。';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return '您比$param1的$param2棋手更强。';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1比$param3之中的$param2棋手強。';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return '您没有准确的$param评级。';
  }

  @override
  String get yourRating => '您的評分';

  @override
  String get cumulative => '平均累積';

  @override
  String get glicko2Rating => 'Glicko-2 積分';

  @override
  String get checkYourEmail => '請檢查您的電子郵件';

  @override
  String get weHaveSentYouAnEmailClickTheLink => '一封电子邮件已发到您的邮箱. 点击邮件中的链接以激活您的账号.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => '若您沒收到郵件，請檢查您的其他收件箱，例如垃圾箱、促銷、社交等。';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '您一登记，我们就假设您同意尊重我们的使用规则（$param）。';
  }

  @override
  String get networkLagBetweenYouAndLishogi => '您與 Lishogi 之間的網路延遲';

  @override
  String get timeToProcessAMoveOnLishogiServer => '在ishogi伺服器處理每步的時間';

  @override
  String get downloadImported => '下载已导入棋局';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '您也可以用滚动键在棋盘游戏中移动。';

  @override
  String get analysisShapesHowTo => '使用 Shift+左鍵 或是 右鍵 以在棋盤上畫圓圈及箭頭。';

  @override
  String get letOtherPlayersMessageYou => '允許其他人發送私訊給您';

  @override
  String get shareYourInsightsData => 'Share your shogi insights data';

  @override
  String get kidMode => '兒童模式';

  @override
  String get kidModeExplanation => '考量安全，在兒童模式中，網站上全部的文字交流將會被關閉。開啟此模式來保護你的孩子及學生不被網路上的人傷害。';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return 'In kid mode, the Lishogi logo gets a $param icon, so you know your kids are safe.';
  }

  @override
  String get enableKidMode => '啟用兒童模式';

  @override
  String get disableKidMode => '停用兒童模式';

  @override
  String get security => '資訊安全相關設定';

  @override
  String alternativelyYouCanX(String param) {
    return '或者，您可以$param';
  }

  @override
  String get revokeAllSessions => '登出所有裝置';

  @override
  String get features => '特點';

  @override
  String get builtForTheLoveOfShogiNotMoney => '為熱愛將棋而建，而非金錢';

  @override
  String get everybodyGetsAllFeaturesForFree => '每個人都能免費使用所有功能';

  @override
  String get correspondenceShogi => 'Correspondence shogi';

  @override
  String get viewTheSolution => '看解答';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1主持$param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1加入$param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1對$param2按讚';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return '$param1建立了一個研究:$param2';
  }

  @override
  String get lobby => '大廳';

  @override
  String get presets => 'Presets';

  @override
  String get anonymous => '匿名用户';

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String yourScore(String param) {
    return '您的分數:$param';
  }

  @override
  String get language => '語言';

  @override
  String get background => '背景';

  @override
  String get light => '亮';

  @override
  String get dark => '暗';

  @override
  String get systemBackground => 'System';

  @override
  String get transparent => '透明度';

  @override
  String get customTheme => '自訂主題';

  @override
  String get backgroundImageUrl => '背景圖片網址:';

  @override
  String get backgroundColor => '背景色：';

  @override
  String get gridColor => '格顏色：';

  @override
  String get gridWidth => '格寬度：';

  @override
  String get board => '棋盤';

  @override
  String get grid => '格';

  @override
  String get gridSlim => '幼';

  @override
  String get gridThick => '粗';

  @override
  String get gridVeryThick => '特粗';

  @override
  String get hands => '手';

  @override
  String get boardTheme => '棋盤主題';

  @override
  String get pieceSet => '棋子外觀設定';

  @override
  String get embedInYourWebsite => '嵌入您的網站';

  @override
  String get usernameAlreadyUsed => '此用戶名已經有人在使用，請嘗試使用別的';

  @override
  String get usernamePrefixInvalid => '使用者名稱必須以字母開頭';

  @override
  String get usernameSuffixInvalid => '使用者名稱的結尾必須為字母或數字';

  @override
  String get usernameCharsInvalid => '使用者名稱只能包含字母、 數字、 底線和短劃線。';

  @override
  String get usernameUnacceptable => '此使用者名稱不可用';

  @override
  String get directlySupportLishogi => '直接支援 Lishogi';

  @override
  String get shogiBasics => '將棋基礎';

  @override
  String get coaches => '教練';

  @override
  String get invalidNotation => '錯誤標示';

  @override
  String get invalidSfen => '錯誤SFEN';

  @override
  String error_minLength(String param) {
    return '$param 字以上';
  }

  @override
  String error_maxLength(String param) {
    return '不超過 $param 字';
  }

  @override
  String error_min(String param) {
    return '必須起碼 $param 字或以上';
  }

  @override
  String error_max(String param) {
    return '必須 $param 字或以下';
  }

  @override
  String get error_unknown => '錯誤';

  @override
  String get custom => '自訂設定';

  @override
  String get notifications => '通知';

  @override
  String get challenges => '挑戰';

  @override
  String perfRatingX(String param) {
    return '評分:$param';
  }

  @override
  String get practiceWithComputer => '和電腦練習';

  @override
  String anotherWasX(String param) {
    return '另一個是$param';
  }

  @override
  String bestWasX(String param) {
    return '最好的一步是$param';
  }

  @override
  String get youBrowsedAway => '您暫停了剛剛的進度';

  @override
  String get resumePractice => '繼續練習';

  @override
  String get theGameIsADraw => '這是一場平局';

  @override
  String get computerThinking => '電腦運算中...';

  @override
  String get seeBestMove => '觀看最佳移動';

  @override
  String get hideBestMove => '隱藏最佳移動';

  @override
  String get getAHint => '得到提示';

  @override
  String get evaluatingYourMove => '分析您的移動';

  @override
  String xWinsGame(String param) {
    return '$param 勝';
  }

  @override
  String get learnFromYourMistakes => '從您的失誤中學習';

  @override
  String get learnFromThisMistake => '從您的失誤中學習';

  @override
  String get skipThisMove => '跳過這一步';

  @override
  String get next => '下一個';

  @override
  String get prev => 'Previous';

  @override
  String xWasPlayed(String param) {
    return '走了$param';
  }

  @override
  String findBetterMoveForX(String param) {
    return '為 $param 尋找更好的移動';
  }

  @override
  String get resumeLearning => '回復學習';

  @override
  String get youCanDoBetter => '您還可以做得更好';

  @override
  String tryAnotherMoveForX(String param) {
    return '為 $param 嘗試另一個移動';
  }

  @override
  String get solution => '解決方案';

  @override
  String get waitingForAnalysis => '等待分析';

  @override
  String noMistakesFoundForX(String param) {
    return '沒有發現 $param 錯誤';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return '完成 $param 錯誤檢查';
  }

  @override
  String get doItAgain => '重作一次';

  @override
  String reviewXMistakes(String param) {
    return '檢查 $param 錯誤';
  }

  @override
  String get advantage => '優勢';

  @override
  String get registerToSendChallenges => '請登入以挑戰您的朋友';

  @override
  String youCannotChallengeX(String param) {
    return '您不能挑戰$param';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param不接受挑戰';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return '您的$param1評分與$param2相差太遠';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return '由於您的$param積分不夠穩定，無法進行挑戰。';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param只接受好友的挑戰';
  }

  @override
  String get conditionalPremoves => '預設棋譜';

  @override
  String get addCurrentVariation => '加入現有變化';

  @override
  String get playVariationToCreateConditionalPremoves => '著一步不同的位置以創建預估走位';

  @override
  String get noConditionalPremoves => '無預設棋譜';

  @override
  String playX(String param) {
    return '移動至$param';
  }

  @override
  String get sorry => '抱歉:(';

  @override
  String get weHadToTimeYouOutForAWhile => '您被封鎖了，在一陣子的時間內將不能下棋';

  @override
  String timeoutExpires(String param) {
    return '封鎖結束至$param';
  }

  @override
  String get why => '為什麼？';

  @override
  String get pleasantShogiExperience => '我們的目標是為每個人提供愉快的將棋體驗。';

  @override
  String get goodPractice => '為此，我們必須確保所有參與者都遵循良好做法';

  @override
  String get potentialProblem => '當檢測到不良行為時，我們將顯示此消息';

  @override
  String get howToAvoidThis => '如何避免這件事發生?';

  @override
  String get playEveryGame => '下好每一盤您加入的棋';

  @override
  String get tryToWin => '試著在每個棋局裡獲勝(或至少平手)';

  @override
  String get resignLostGames => '棄權(不要讓時間耗盡)';

  @override
  String get temporaryInconvenience => '對於給您帶來的不便，我們深表歉意';

  @override
  String get wishYouGreatGames => '並祝您在lishogi.org上玩得開心。';

  @override
  String get thankYouForReading => '感謝您的閱讀!';

  @override
  String get lifetimeScore => '帳戶總分';

  @override
  String get currentMatchScore => '最近的對局分數';

  @override
  String get agreementAssistance => '我同意我不會在比賽期間使用支援(從書籍、電腦運算、資料庫等等)';

  @override
  String get agreementNice => '我會一直尊重其他的玩家';

  @override
  String get agreementAccount => '我同意我不會創造許多副帳';

  @override
  String get agreementPolicy => '我同意我將會遵守Lishogi的規則';

  @override
  String agreeWithX(String param) {
    return '我同意：$param';
  }

  @override
  String get searchOrStartNewDiscussion => '尋找或開始聊天';

  @override
  String get edit => '編輯';

  @override
  String get veryFastShogi => 'Very fast shogi';

  @override
  String get fastShogi => 'Fast shogi';

  @override
  String get puzzleDesc => '練習問題';

  @override
  String get important => '重要';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return '您的問題可能已經有答案了$param1';
  }

  @override
  String get inTheFAQ => '在F.A.Q裡';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '舉報一位作弊或者是不良行為的玩家，$param1';
  }

  @override
  String get useTheReportForm => '請造訪回報頁面';

  @override
  String toRequestSupport(String param1) {
    return '需要請求協助，$param1';
  }

  @override
  String get tryTheContactPage => '請到協助頁面';

  @override
  String get thisTopicIsArchived => '該討論已封存，不能再留言';

  @override
  String joinTheTeamXToPost(String param1) {
    return '請先加入$param1團隊，才能在這則討論裡發表留言';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1團隊';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '您目前不能發表文章在論壇裡，先下幾盤棋吧!';

  @override
  String get subscribe => '訂閱';

  @override
  String get unsubscribe => '取消訂閱';

  @override
  String get notationSystem => '記譜方法';

  @override
  String get invadingPieces => 'Invading pieces';

  @override
  String get enteringKing => '入玉';

  @override
  String get totalImpasseValue => 'Total value';

  @override
  String get postGameStudy => '賽後研究';

  @override
  String get postGameStudies => '賽後研究';

  @override
  String get postGameStudyExplanation => '在賽後研究列類別中，允許直接提供重賽或尋求新遊戲。';

  @override
  String get postGameStudiesOfGame => '本局的賽後研究';

  @override
  String get studyWithOpponent => '與對手一起學習';

  @override
  String get studyOfPlayers => '棋手研究';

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
  String get tournamentIsStarting => '錦標賽即將開始';

  @override
  String get topGames => '評分最高的棋局';

  @override
  String opponentLeftCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你的對手已經離開了遊戲。你將在 $count 秒內獲勝。',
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
      other: '$count名將棋棋手',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看所有$count盤棋',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個收藏',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '評分每 $count 分鐘更新一次',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個題目',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '與您下過$count盤棋',
    );
    return '$_temp0';
  }

  @override
  String nbRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 評分',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局勝',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局負',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count局和',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count下棋中',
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
      other: '給對方加$count秒',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count錦標賽得分',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個研究',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count 個已評分的棋局',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count $param2 積分賽',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你需要再下$count局$param2模式的積分棋局',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已導入$count盤棋局',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個關注者',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '關注$count人',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已被嘗試$count次',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count場對局正在進行中',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多$count个字符',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位黑名单用户',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個論壇貼文',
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
      other: '支援$count種語言！',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count秒前須下出第一步',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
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
      other: '以儲存$count列預走的棋步',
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
  String get stormMoveToStart => '移動以開始';

  @override
  String get stormPuzzlesSolved => '解決過的問題';

  @override
  String get stormNewDailyHighscore => '新的每日紀錄！';

  @override
  String get stormNewWeeklyHighscore => '新的每周紀錄！';

  @override
  String get stormNewMonthlyHighscore => '新的每月紀錄！';

  @override
  String get stormNewAllTimeHighscore => '新歷史紀錄！';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return '之前的紀錄：$param';
  }

  @override
  String get stormPlayAgain => '再試一次';

  @override
  String stormHighscoreX(String param) {
    return 'Highscore: $param';
  }

  @override
  String get stormScore => '分數';

  @override
  String get stormMoves => '走棋';

  @override
  String get stormAccuracy => '精準度';

  @override
  String get stormCombo => 'Combo';

  @override
  String get stormTime => '時間';

  @override
  String get stormTimePerMove => '平均走棋時間';

  @override
  String get stormHighestSolved => 'Highest solved';

  @override
  String get stormPuzzlesPlayed => '解決過的題目';

  @override
  String get stormNewRun => '新的一輪 (快捷鍵:空白鍵)';

  @override
  String get stormEndRun => '結束此輪 (快捷鍵:Enter鍵)';

  @override
  String get stormHighscores => '最高分：';

  @override
  String get stormViewBestRuns => 'View best runs';

  @override
  String get stormBestRunOfDay => '今日最佳的一輪';

  @override
  String get stormRuns => 'Runs';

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
  String get streamerLishogiStreamers => 'Lishogi實況主';

  @override
  String get studyPrivate => '私人的';

  @override
  String get studyMyStudies => '我的研究';

  @override
  String get studyStudiesIContributeTo => '有我的貢獻的研究';

  @override
  String get studyMyPublicStudies => '我的公開研究';

  @override
  String get studyMyPrivateStudies => '我的私人研究';

  @override
  String get studyMyFavoriteStudies => '我最愛的研究';

  @override
  String get studyAllStudies => '所有研究';

  @override
  String studyStudiesCreatedByX(String param) {
    return '由$param創建的研究';
  }

  @override
  String studyStudyByX(String param) {
    return 'A shogi study by $param';
  }

  @override
  String get studyNoneYet => '目前還沒有。';

  @override
  String get studyHot => '熱門的';

  @override
  String get studyDateAddedNewest => '新增日期(由新到舊)';

  @override
  String get studyDateAddedOldest => '新增日期(由舊到新)';

  @override
  String get studyRecentlyUpdated => '最近更新';

  @override
  String get studyMostPopular => '最受歡迎';

  @override
  String get studyAddNewChapter => '新增章節';

  @override
  String get studyAddMembers => '新增成員';

  @override
  String get studyInviteToTheStudy => '邀請加入研究';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => '只邀請你所認識的人，以及願意積極投入的人來共同研究';

  @override
  String get studySearchByUsername => '透過帳號名稱搜尋';

  @override
  String get studySpectator => '觀眾';

  @override
  String get studyContributor => '共同研究者';

  @override
  String get studyKick => '踢出';

  @override
  String get studyLeaveTheStudy => '退出研究';

  @override
  String get studyYouAreNowAContributor => '你現在是一位研究者了';

  @override
  String get studyYouAreNowASpectator => '你現在是旁觀者了';

  @override
  String get studyTags => '標籤';

  @override
  String get studyLike => '喜歡';

  @override
  String get studyNewTag => '新標籤';

  @override
  String get studyCommentThisPosition => '對於目前局面的評論';

  @override
  String get studyCommentThisMove => '對於此棋步的評論';

  @override
  String get studyAnnotateWithGlyphs => '以圖形標註';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '此章節過短而無法被分析';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => '只有研究專案編輯者才能要求電腦分析';

  @override
  String get studyGetAFullComputerAnalysis => '請求伺服器完整的分析主要走法';

  @override
  String get studyMakeSureTheChapterIsComplete => '確認此章節已完成。您只能要求分析一次。';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => '所有的SYNC成員都在相同局面';

  @override
  String get studyShareChanges => '向旁觀者分享這些變動並將其保留在伺服器中';

  @override
  String get studyFirst => '第一個';

  @override
  String get studyPrevious => '上一個';

  @override
  String get studyNext => '下一個';

  @override
  String get studyLast => '最後一個';

  @override
  String get studyShareAndExport => '分享 & 並匯出';

  @override
  String get studyCloneStudy => '複製';

  @override
  String get studyChapterKif => '章節KIF';

  @override
  String get studyChapterCsa => 'Chapter CSA';

  @override
  String get studyStudyUrl => '研究連結';

  @override
  String get studyCurrentChapterUrl => '目前章節連結';

  @override
  String get studyCurrentGameUrl => '目前棋局連結';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => '您可以將此複製到論壇以嵌入';

  @override
  String get studyStartAtInitialPosition => '從起始局面開始';

  @override
  String studyStartAtX(String param) {
    return '從$param開始';
  }

  @override
  String get studyEmbedInYourWebsite => '嵌入到您的網站或部落格';

  @override
  String get studyReadMoreAboutEmbedding => '閱讀更多與嵌入有關的內容';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => '只有公開的研究可以嵌入!';

  @override
  String get studyOpen => '開啟';

  @override
  String get studyStudyNotFound => '沒有找到任何研究';

  @override
  String get studyEditChapter => '編輯章節';

  @override
  String get studyNewChapter => '新章節';

  @override
  String get studyOrientation => '視角';

  @override
  String get studyAnalysisMode => '分析模式';

  @override
  String get studyPinnedChapterComment => '置頂評論(章節)';

  @override
  String get studySaveChapter => '儲存章節';

  @override
  String get studyClearAnnotations => '清除註記';

  @override
  String get studyDeleteChapter => '刪除章節';

  @override
  String get studyDeleteThisChapter => '確定要刪除這個章節嗎？這個動作是無法復原的喔！';

  @override
  String get studyClearAllCommentsInThisChapter => '清除此章節中的所有註記和圖形嗎？';

  @override
  String get studyRightUnderTheBoard => '棋盤之下';

  @override
  String get studyNoPinnedComment => '空';

  @override
  String get studyNormalAnalysis => '一般解析';

  @override
  String get studyHideNextMoves => '隱藏下一步';

  @override
  String get studyInteractiveLesson => '互動式課程';

  @override
  String studyChapterX(String param) {
    return '第 $param 章';
  }

  @override
  String get studyEmpty => '空的';

  @override
  String get studyStartFromInitialPosition => '從起始局面開始';

  @override
  String get studyEditor => '編輯器';

  @override
  String get studyStartFromCustomPosition => '從指定的局面開始';

  @override
  String get studyLoadAGameByUrl => '透過連結讀取棋譜';

  @override
  String get studyLoadAPositionFromSfen => '透過 SFEN 讀取盤面';

  @override
  String get studyAutomatic => '自動';

  @override
  String get studyUrlOfTheGame => '棋局連結（一行一個）';

  @override
  String studyLoadAGameFromX(String param1) {
    return 'Load games from $param1';
  }

  @override
  String get studyCreateChapter => '建立章節';

  @override
  String get studyCreateStudy => '建立研究';

  @override
  String get studyEditStudy => '編輯此研究';

  @override
  String get studyVisibility => '公開範圍';

  @override
  String get studyPublic => '公開的';

  @override
  String get studyUnlisted => '不公開';

  @override
  String get studyInviteOnly => '僅限邀請';

  @override
  String get studyAllowCloning => '可以複製';

  @override
  String get studyNobody => '沒有人';

  @override
  String get studyOnlyMe => '僅自己';

  @override
  String get studyContributors => '共同研究者';

  @override
  String get studyMembers => '成員';

  @override
  String get studyEveryone => '所有人';

  @override
  String get studyEnableSync => '啟用同步';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => '同步：讓所有人停留在同一個局面';

  @override
  String get studyNoLetPeopleBrowseFreely => '不同步：允許所有人自由進行瀏覽';

  @override
  String get studyStart => '開始';

  @override
  String get studyClearChat => '清除聊天紀錄';

  @override
  String get studyDeleteTheStudyChatHistory => '確定要刪除聊天紀錄嗎？這個動作是無法復原的喔！';

  @override
  String get studyDeleteStudy => '刪除此研究';

  @override
  String get studyDeleteTheEntireStudy => '確定要刪除整個研究嗎？這個動作是無法復原的喔！';

  @override
  String get studyWhereDoYouWantToStudyThat => '要從哪裡開始研究呢？';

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
  String studyNbChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第$count章',
    );
    return '$_temp0';
  }

  @override
  String teamNbMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count位成員',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => '兩步驟驗證';

  @override
  String get tfaAuthenticationCode => '驗證碼';
}
