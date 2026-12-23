// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get mobileAbortTraining => 'Abort training';

  @override
  String get mobileAbout => 'เกี่ยวกับ';

  @override
  String get mobileAcceptRematch => 'Accept rematch';

  @override
  String get mobileAccount => 'บัญชี';

  @override
  String get mobileAccountPreferences => 'การตั้งค่าบัญชี';

  @override
  String get mobileAccountPreferencesHelp => 'การตั้งค่าเหล่านี้จะถูกใช้กับบัญชี Lishogi ของคุณและจะนำไปใช้กับอุปกรณ์ทุกเครื่อง';

  @override
  String get mobileAddAccount => 'Add account';

  @override
  String get mobileAddToStudy => 'เพิ่มลงในการศึกษา';

  @override
  String get mobileAllGames => 'เกมทั้งหมด';

  @override
  String get mobileAllowTakebacksAndHints => 'ให้เดินใหม่และบอกคำใบ้ได้';

  @override
  String get mobileAmoledBlack => 'สีดำสนิท';

  @override
  String get mobileAnalyseImport => 'Open on the analysis board';

  @override
  String get mobileAppLogs => 'บันทึกการใช้แอป';

  @override
  String get mobileAreYouSure => 'คุณแน่ใจไหม?';

  @override
  String get mobileBackgroundImage => 'ภาพพื้นหลัง';

  @override
  String get mobileBlindfold => 'หมากล่องหล';

  @override
  String get mobileBoardHighlights => 'สีเน้นบนกระดาน (ตาเดินล่าสุด และการรุก)';

  @override
  String get mobileBoardPositionLandscape => 'ตำแหน่งกระดานในแนวนอน';

  @override
  String get mobileBoardReset => 'เปลี่ยนสีเป็นค่าตั้งต้น';

  @override
  String get mobileBoardSettings => 'ตั้งค่ากระดาน';

  @override
  String get mobileBotCannotChat => 'Bot accounts cannot send nor receive messages.';

  @override
  String get mobileCalculatingMoves => 'กำลังคำนวณตาเดิน';

  @override
  String get mobileCanBeDisabledDuringGame => 'สามารถปิดการใช้งานระหว่างเกมได้ด้วยเมนูกระดาน';

  @override
  String get mobileCancelRematchOffer => 'ยกเลิกการขอท้าดวล';

  @override
  String get mobileCancelTakebackOffer => 'ยกเลิกการขอเดินอีกครั้ง';

  @override
  String get mobileCannotFilterByUnstableRating => 'ไม่สามารถกรองข้อมูลตามระดับคะแนนได้ เนื่องจากระดับคะแนนของคุณยังไม่มีความเสถียร\nการเล่นเกมที่มีการคิดคะแนนจะช่วยเพิ่มความเสถียรของระดับคะแนนได้';

  @override
  String get mobileChallengeCreated => 'สร้างการท้าดวลแล้ว: คุณจะได้รับการแจ้งเตือนเมื่อเกมเริ่ม \nคุณสามารถเข้าถึงได้จากแท็บหน้าแรก';

  @override
  String get mobileChallengeDeclineCasual => 'โปรดส่งการท้าประลองแบบไม่คิดคะแนนมาแทน';

  @override
  String get mobileChallengeDeclineGeneric => 'ฉันไม่รับคำท้าประลองในช่วงนี้';

  @override
  String get mobileChallengeDeclineLater => 'นี่ยังไม่ใช่เวลาที่ฉันจะตอบรับได้ โปรดถามอีกครั้งภายหลัง';

  @override
  String get mobileChallengeDeclineNoBot => 'ฉันไม่รับคำท้าประลองจากหุ่นยนต์';

  @override
  String get mobileChallengeDeclineOnlyBot => 'ฉันรับคำท้าประลองจากหุ่นยนต์เท่านั้น';

  @override
  String get mobileChallengeDeclineRated => 'โปรดส่งการท้าประลองแบบคิดคะแนนมาแทน';

  @override
  String get mobileChallengeDeclineStandard => 'ฉันไม่ยอมรับคำท้าที่มีตัวแปรกติกาในขณะนี้';

  @override
  String get mobileChallengeDeclineTimeControl => 'ฉันไม่รับคำท้าประลองสำหรับตัวควบคุมเวลานี้';

  @override
  String get mobileChallengeDeclineTooFast => 'ตัวควบคุมเวลานี้เร็วไปสำหรับฉัน โปรดท้าอีกครั้งด้วยเกมที่ช้าลง';

  @override
  String get mobileChallengeDeclineTooSlow => 'ตัวควบคุมเวลานี้ช้าไปสำหรับฉัน โปรดท้าอีกครั้งด้วยเกมที่เร็วขึ้น';

  @override
  String get mobileChallengeDeclineVariant => 'ฉันไม่ยินดีที่จะเล่นโดยใช้ตัวแปรกติกานี้ในตอนนี้';

  @override
  String get mobileChallengeFromPosition => 'เริ่มแข่งจากตำแหน่งใดๆ';

  @override
  String mobileChallengeX(String param) {
    return 'ท้าดวล $param';
  }

  @override
  String get mobileChapterMoves => 'Chapter moves (USI)';

  @override
  String get mobileChapterName => 'ชื่อบท';

  @override
  String get mobileChooseCustomBackground => 'เลือกภาพพื้นหลังด้วยตัวเอง';

  @override
  String get mobileClearButton => 'ล้าง';

  @override
  String get mobileClearMoves => 'Clear moves';

  @override
  String get mobileCloseAccountForeverLabel => 'ปิดบัญชีไปตลอดกาล: ทำให้ไม่สามารถเปิดได้อีก';

  @override
  String get mobileCloseAccountForeverWarning => 'เพื่อป้องกันไม่ให้มีการเปิดบัญชีใหม่ในภายหลัง ให้คุณทำเครื่องหมายในช่องนี้ แม้แต่ผู้ดูแลระบบก็จะไม่สามารถเปิดบัญชีของคุณให้ใหม่ได้ตามคำขอของคุณ';

  @override
  String get mobileCloseYourAccount => 'ปิดของคุณ';

  @override
  String get mobileCollapseVariations => 'ซ่อนตาเดินอื่นๆ';

  @override
  String get mobileColorBlue => 'Blue';

  @override
  String get mobileColorGreen => 'Green';

  @override
  String get mobileColorRed => 'Red';

  @override
  String get mobileColorYellow => 'Yellow';

  @override
  String get mobileComputerAnalysisDisabled => 'การวิเคราะห์ด้วยคอมพิวเตอร์ ไม่ถูกใช้งาน';

  @override
  String get mobileConversationBlocked => 'This conversation is blocked.';

  @override
  String get mobileCoordinatesFindSquare => 'หาช่อง';

  @override
  String get mobileCoordinatesNameSquare => 'ชื่อของช่อง';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => 'คุณมีเวลา 30 วินาที ในการกดช่องบนกระดานให้ได้มากที่สุด';

  @override
  String get mobileCopied => 'คัดลอกแล้ว';

  @override
  String get mobileCopyMainLine => 'Copy main line (USI)';

  @override
  String get mobileCopyToClipboard => 'คัดลอกไปยังคลิปบอร์ด';

  @override
  String get mobileCopyVariation => 'Copy variation (USI)';

  @override
  String get mobileCorrespondenceClearSavedMove => 'ลบการเดินที่บันทึกไว้';

  @override
  String get mobileCorrespondenceGameUpdates => 'อัพเดตใหม่ๆของเกมยาวนาน';

  @override
  String get mobileCustomizeButton => 'ปรับแต่ง';

  @override
  String get mobileCustomizeHomeTip => 'คำแนะนำ: คุณสามารถเพิ่มวิดเจ็ตเพิ่มเติมลงในหน้าจอหลัก หรือลบวิดเจ็ตที่ไม่ต้องการออกได้';

  @override
  String get mobileCustomizeHomeTipDismiss => 'ปฏิเสธ';

  @override
  String get mobileDangerZone => 'หมวดล้างข้อมูล';

  @override
  String get mobileDeclineRematch => 'Decline rematch';

  @override
  String get mobileDeleteAccountConfirmText => 'ฉันเข้าใจว่าถ้าปิดบัญชีแล้วจะไม่สามารถกู้คืนได้';

  @override
  String get mobileDeleteAccountWarning => 'เมื่อคุณลบบัญชีของคุณ บัญชีนั้นจะถูกลบออกจาก Lishogi และผู้ดูแลระบบของเราจะไม่สามารถกู้คืนบัญชีดังกล่าวกลับมาให้คุณได้';

  @override
  String get mobileDeleteAllLogsConfirmation => 'ต้องการลบบันทึกการใช้แอปทั้งหมดหรือไม่';

  @override
  String get mobileDeleteConversation => 'Delete conversation';

  @override
  String get mobileDeleteConversationConfirm => 'Are you sure you want to delete this conversation?';

  @override
  String get mobileDeleteYourAccount => 'ลบบัญชีของคุณ';

  @override
  String get mobileDimBoard => 'Dim board in dark mode';

  @override
  String mobileDimBoardHint(String param) {
    return 'Not available while “$param” is on';
  }

  @override
  String get mobileDisplayModeCompact => 'กะทัดรัด';

  @override
  String get mobileDisplayModeDetailed => 'ละเอียด';

  @override
  String get mobileDownloadAnnotated => 'ดาวน์โหลดพร้อมตัวอธิบาย';

  @override
  String get mobileDownloadMyGames => 'ดาวน์โหลดเกมของฉัน';

  @override
  String get mobileDownloadRaw => 'ดาวน์โหลดข้อมูลดิบ';

  @override
  String get mobileDoYouAcceptChallenge => 'คุณจะวยอมรับการท่าหรือไม่';

  @override
  String get mobileDrawRate => 'อัตราเสมอ';

  @override
  String get mobileEnable => 'เปิดใช้งาน';

  @override
  String get mobileEngineDescription => 'Free and open source engine for shogi and many other board games.';

  @override
  String get mobileEngineSettings => 'การตั้งค่าเอ็นจิน';

  @override
  String get mobileEvenGame => 'Even game';

  @override
  String get mobileFeedbackButton => 'ข้อเสนอแนะ';

  @override
  String get mobileFetchPuzzles => 'Tap to fetch new puzzles.';

  @override
  String get mobileFilters => 'ฟิลเตอร์';

  @override
  String get mobileFlipClock => 'กลับด้านนาฬิกา';

  @override
  String get mobileFlipPiecesAfterMove => 'กลับด้านข้อมูลของคู่แข่งและตาเดินหลังจากคุณเดิน';

  @override
  String get mobileFollowUs => 'To get updates, follow us on social media.';

  @override
  String get mobileGameAsGIF => 'เกมเป็น GIF';

  @override
  String get mobileGameInformation => 'Game information';

  @override
  String get mobileGetFeedbackOnMoves => 'ขอคำแนะนำสำหรับตาเดินของคุณ';

  @override
  String mobileGoodDay(String param) {
    return 'สบายดีไหม $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'สวัสดี';

  @override
  String mobileGoodEvening(String param) {
    return 'สวัสดีตอนเย็น $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'สวัสดีตอนเย็น';

  @override
  String get mobileGoodMoveButThereIsBetter => 'เดินได้ดีอยู่ แต่มีตาเดินที่ดีกว่านั้น';

  @override
  String get mobileGoOnlineForPuzzles => 'No more puzzles. Go online to get more.';

  @override
  String get mobileHello => 'สวัสดี';

  @override
  String get mobileHideEvaluation => 'Hide evaluation';

  @override
  String get mobileHomeTab => 'หน้าหลัก';

  @override
  String get mobileHttpLogs => 'บันทึกการใช้งานเครือข่าย';

  @override
  String get mobileInlineNotation => 'สัญกรณ์ในบรรทัด';

  @override
  String get mobileInvalidGame => 'This is not a valid position or game.';

  @override
  String get mobileKidModeIsEnabled => 'โหมดเด็กถูกเปิดใช้งาน';

  @override
  String get mobileLess => 'ย่อลง';

  @override
  String get mobileLoadPosition => 'โหลดตำแหน่ง';

  @override
  String get mobileLocalDatabaseSize => 'ขนาดฐานข้อมูลในเครื่อง';

  @override
  String get mobileManagedAccountCannotBeClosed => 'บัญชีของคุณถูกควบคุมและไม่สามารถปิดได้';

  @override
  String get mobileMoveOnRelease => 'ใช้นิ้วลากหมาก';

  @override
  String get mobileMoveOnReleaseSubtitle => 'เมื่อย้ายตัวหมากด้วยการแตะ การเดินหมากจะเกิดขึ้นเมื่อคุณยกนิ้วขึ้น ซึ่งช่วยให้คุณสามารถเลื่อนนิ้วเพื่อเปลี่ยนช่องปลายทางได้';

  @override
  String get mobileMovesCopied => 'Moves copied.';

  @override
  String get mobileMustBeLoggedIn => 'คุณต้องเข้าสู่ระบบเพื่อเข้าถึงหน้านี้';

  @override
  String get mobileNbOfflinePuzzles => 'Offline puzzles';

  @override
  String get mobileNewDirectMessage => 'ข้อความโดยตรงใหม่';

  @override
  String get mobileNewGame => 'เกมใหม่';

  @override
  String get mobileNextChapter => 'บทต่อไป';

  @override
  String get mobileNextGame => 'Go to the next game';

  @override
  String get mobileNextMistake => 'ตาเดินที่พลาดต่อไป';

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
  String get mobileNoSearchResults => 'ไม่มีผลการค้นหา';

  @override
  String get mobileNotFollowingAnyUser => 'คุณยังไม่ได้ติดตามใคร';

  @override
  String get mobileNothingToSeeHere => 'ไม่มีอะไรให้ดูในขณะนี้';

  @override
  String get mobileOkButton => 'OK';

  @override
  String get mobileOngoing => 'ดำเนินอยู่';

  @override
  String get mobileOnlyExistingConversations => 'การสนทนาที่มีอยู่เท่านั้น';

  @override
  String get mobileOrLetYourOpponentScanQrCode => 'หรือให้คู่แข่งคุณสแกน QR code นี้';

  @override
  String get mobileOverTheBoard => 'เล่นกระดานเดียวกัน';

  @override
  String get mobilePasteFromClipboard => 'วางจากคลิปบอร์ด';

  @override
  String get mobilePasteGameHere => 'Paste a position (SFEN) or moves (USI), for example:';

  @override
  String get mobilePasteSfenHere => 'Paste the SFEN text here';

  @override
  String get mobilePerfShortCorrespondence => 'เกมยาวนาน';

  @override
  String get mobilePerfShortPuzzle => 'ปริศนา';

  @override
  String get mobilePlayerJoined => 'Joined the game';

  @override
  String get mobilePlayerLeft => 'Left the game';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return 'ผู้เล่นที่มี \"$param\"';
  }

  @override
  String get mobilePositionLeft => 'ซ้าย';

  @override
  String get mobilePositionRight => 'ขวา';

  @override
  String get mobilePracticeMode => 'โหมดฝึกฝน';

  @override
  String get mobilePracticeSettings => 'Practice settings';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'ขยายตัวหมากที่ลาก';

  @override
  String get mobilePreviousPage => 'ก่อนหน้านี้';

  @override
  String get mobilePuzzleDownVote => 'ดาวน์โหวตปริศนา';

  @override
  String get mobilePuzzleHistoryDescription => 'ทบทวนความพยายามในการแก้ปริศนาที่ผ่านมาของคุณ';

  @override
  String get mobilePuzzleNoPuzzlesToShow => 'ไม่มีอะไรให้แสดง เล่นปริศนาสักหน่อยสิ!';

  @override
  String get mobilePuzzlesTab => 'ปริศนา';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'คุณต้องการจบรอนนี้ไหม?';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'ไม่มีอะไรให้เห็น, โปรดเปลี่ยนฟิลเตอร์ด้วย';

  @override
  String get mobilePuzzleStormNothingToShow => 'ไม่มีอะไรให้เห็น. เล่น Tsume Storm สักรอบก่อน';

  @override
  String get mobilePuzzleStormSubtitle => 'Solve as many puzzles as possible in 3 minutes.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Choose the theme of your puzzles.';

  @override
  String get mobilePuzzleUpVote => 'อัพโหวตปริศนา';

  @override
  String get mobileQuickPairing => 'จับคู่ด่วน';

  @override
  String get mobileRecentGames => 'เกมเมื่อเร็ว ๆ นี้';

  @override
  String get mobileRecentSearches => 'การค้นหาล่าสุด';

  @override
  String get mobileRemoveBookmark => 'ลบบุ๊กมาร์ก';

  @override
  String get mobileReport => 'Report';

  @override
  String mobileResignAsX(String param) {
    return 'Are you sure you want to resign as $param?';
  }

  @override
  String get mobileResignTheGame => 'ยอมแพ้เกม';

  @override
  String get mobileResult => 'Result';

  @override
  String get mobileResume => 'เล่นต่อ';

  @override
  String get mobileSearchTime => 'เวลาในการค้นหา';

  @override
  String get mobileSearchTimeDescription => 'กำหนดเวลาเพื่อประเมินตำแหน่งใหม่';

  @override
  String get mobileSelectAStudy => 'เลือกการศึกษา';

  @override
  String get mobileServerAnalysis => 'เซอร์เวอร์ตัววิเคราะห์';

  @override
  String get mobileServerDown => 'Lishogi is down. We expect to be back very soon. Thanks for your patience.';

  @override
  String get mobileServerMaintenance => 'Lishogi is undergoing scheduled maintenance. We expect to be back very soon.';

  @override
  String get mobileSessionExpired => 'Your session has expired, please sign in again.';

  @override
  String get mobileSettingsClockPosition => 'ตำแหน่งนาฬิกา';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'ที่ตั้งไว้ล่วงหน้า';

  @override
  String get mobileSettingsDraggedPieceTarget => 'รูปลักษณ์แสดงจุดเดินหมาก';

  @override
  String get mobileSettingsDraggedTargetCircle => 'วงกลม';

  @override
  String get mobileSettingsDraggedTargetSquare => 'สี่เหลี่ยม';

  @override
  String get mobileSettingsDrawnShapeColor => 'สีของรูปทรงที่วาด';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'สีนี้ใช้สำหรับรูปทรงที่วาดด้วยมือโดยใช้นิ้วสองนิ้ว';

  @override
  String get mobileSettingsHomeWidgets => 'วิดเจ็ตหน้าแรก';

  @override
  String get mobileSettingsImmersiveMode => 'โหมดดื่มด่ำ';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'Hide system UI while playing. Use this if you are bothered by the system\'s navigation gestures at the edges of the screen. Applies to game and puzzle screens.';

  @override
  String get mobileSettingsPickAnImage => 'เลือกรูปภาพ';

  @override
  String get mobileSettingsPickAnImageBlur => 'เบลอภาพ';

  @override
  String get mobileSettingsPickAnImageHelp => 'พื้นหลังแบบกำหนดเองใช้งานได้เฉพาะในโหมดมืดเท่านั้น แนะนำให้ใช้ภาพสีเข้ม';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'ซ่อนกระดาน';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'แสดงกระดาน';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'เลื่อนเพื่อแสดงพื้นหลังอื่นๆ';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'ไม่กดก็ลากหมาก';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'คลิกช่องสองช่อง';

  @override
  String get mobileSettingsPreferencesSaved => 'การตั้งค่าของคุณได้รับการบันทึกไว้ในบัญชี Lishogi แล้ว และจะถูกซิงค์ไปยังอุปกรณ์ทุกเครื่องของคุณ';

  @override
  String get mobileSettingsShapeDrawing => 'วาดรูปร่าง';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'วาดรูปทรงโดยใช้สองนิ้ว โดยวางนิ้วหนึ่งไว้บนช่องว่างและลากอีกนิ้วหนึ่งเพื่อวาดรูปทรง';

  @override
  String get mobileSettingsShowBorder => 'แสดงเส้นขอบ';

  @override
  String get mobileSettingsTouchFeedback => 'ข้อเสนอแนะการแตะ';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'เมื่อเปิดใช้งาน อุปกรณ์จะสั่นชั่วครู่เมื่อคุณเดินหรือกินตัวหมาก';

  @override
  String get mobileShare => 'แชร์';

  @override
  String get mobileShareChallengeUrl => 'เปลี่ยน URL การท้าทาย';

  @override
  String get mobileShareGameURL => 'แชร์ URL เกม';

  @override
  String get mobileShareMoves => 'Share moves (USI)';

  @override
  String get mobileSharePositionAsSfen => 'Share position as SFEN';

  @override
  String get mobileSharePuzzle => 'แชร์ปริศนานี้';

  @override
  String get mobileShogiEngine => 'Shogi engine';

  @override
  String get mobileShowComments => 'โชว์ความคิดเห็น';

  @override
  String get mobileShowEngineLines => 'แสดงชุดลำดับตาเดิน';

  @override
  String get mobileShowEvaluationGauge => 'แสดงแท่งความเป็นต่อ';

  @override
  String get mobileShowPassword => 'แสดงรหัสผ่าน';

  @override
  String get mobileShowPieces => 'Show pieces';

  @override
  String get mobileShowResult => 'แสดงผลลัพธ์';

  @override
  String get mobileShowVariationArrows => 'แสดงศรการเดินอื่นๆ';

  @override
  String get mobileSmallBoard => 'กระดานขนาดเล็ก';

  @override
  String get mobileSomethingWentWrong => 'บางอย่างผิดพลาด';

  @override
  String get mobileSortFriends => 'จัดเรียงรายชื่อเพื่อน';

  @override
  String mobileSpectatorsX(String param) {
    return 'Spectators ($param)';
  }

  @override
  String get mobileStartingIn => 'จะเริ่มใน';

  @override
  String get mobileStopShowingThreat => 'หยุดแสดงความเสี่ยงของหมาก';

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
  String get mobileStormThisMonth => 'เดือนนี้';

  @override
  String get mobileStormThisWeek => 'สัปดาห์นี้';

  @override
  String get mobileStormWrongMove => 'When you play a wrong move, the combo bar is depleted, and you lose 10 seconds.';

  @override
  String get mobileStudiesOffline => 'Studies are not available offline.';

  @override
  String get mobileStudyYouCompletedThisLesson => 'ยินดีด้วย! คุณจบบทเรียนนี้แล้ว';

  @override
  String get mobileSwitchAccount => 'Switch account';

  @override
  String get mobileSystemColors => 'สีของระบบ';

  @override
  String get mobileTakeback => 'เดินใหม่';

  @override
  String get mobileTeamStandings => 'Team standings';

  @override
  String get mobileTheme => 'ธีม';

  @override
  String get mobileThreads => 'ความเสี่ยง';

  @override
  String get mobileThreadsDescription => 'จำนวนตาเสี่ยงที่มากขึ้นจะใช้แบตเตอรี่มากขึ้นเพื่อการวิเคราะห์ที่ดีขึ้น';

  @override
  String get mobileTimeagoRightNow => 'ตอนนี้';

  @override
  String get mobileToggleGlyphAnnotations => 'สลับคำอธิบายประกอบสัญลักษณ์';

  @override
  String get mobileTooManyLoginAttempts => 'มีการพยายามทำรายการมากเกินไป โปรดลองใหม่อีกครั้งในภายหลัง';

  @override
  String get mobileTournamentCompleted => 'เสร็จสมบูรณ์';

  @override
  String get mobileTournamentFAQ => 'ถามตอบสนามทัวร์นาเมนต์';

  @override
  String get mobileTournamentJumpToMyPage => 'ข้ามไปที่หน้าของฉัน';

  @override
  String get mobileUnlike => 'Stop liking';

  @override
  String get mobileUnsavedChanges => 'Your changes will be lost.';

  @override
  String mobileUnsupportedVariant(String param) {
    return 'ตัวแปรกติกา $param ไม่รองรับในเวอร์ชั่นนี้';
  }

  @override
  String get mobileVariantNotSupported => 'This variant is not supported yet.';

  @override
  String get mobileViewGame => 'ดูเกม';

  @override
  String get mobileViewLicenses => 'ดูใบอนุญาต';

  @override
  String get mobileWaitingForOpponentToJoin => 'กำลังรอผู้เล่นให้เข้าร่วม...';

  @override
  String get mobileWatchTab => 'ดู';

  @override
  String get mobileWereSorryToSeeYouGo => 'เราเสียใจที่เห็นคุณจากไป';

  @override
  String mobileWouldYouLikeToXInstead(String param) {
    return 'คุณอยากจะ $param แทนไหม?';
  }

  @override
  String get mobileYouCannotChallengeYourself => 'คุณไม่สามารถเล่นกับตัวเองได้';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพื่อนออนไลน์ $count คน',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ถูกเล่น',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เล่นซ้ำได้',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count วัน',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count ชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count นาที',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count เดือน',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count วินาที',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count สัปดาห์',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมงที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือ $count นาที',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เดือนที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count สัปดาห์ที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => 'กิจกรรม';

  @override
  String get activityHostedALiveStream => 'ได้เป็นเจ้าภาพสตรีมสด';

  @override
  String get activitySignedUp => 'ได้เข้าสู่ระบบ lishogi.org แล้ว';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'สนับสนุน lishogi.org เป็นเวลา $count เดือน โดยเป็น $param2',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'แก้ไขปริศนากลยุทธ์ไปแล้ว $count',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เล่นไปแล้ว $count $param2 เกม',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้โพสต์ $count ข้อความใน $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เล่นไปแล้ว $count ตาเดิน',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้เล่นเกมแบบรอโต้ตอบไปแล้ว $count เกม',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้เล่นเกมแบบรอโต้ตอบไปแล้ว $count เกม',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เริ่มต้นติดตาม $count',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีผู้ติดตามเพิ่ม $count ราย',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้จัดกิจกรรมไซมัลเทเนียสไปแล้ว $count',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้มีส่วนร่วมใน $count มหกรรมไซมัลเทเนียส',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ได้สร้าง $count การศึกษาใหม่',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'แข่งขันในทัวร์นาเม้นต์ไปแล้ว $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อันดับ #$param1 (ท็อป $param2%) กับ $count เกมใน $param4',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เข้าร่วมการถ่ายทอดสดไปแล้ว $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaIsItRated => 'มันถูกคิดคะแนนหรือไม่?';

  @override
  String get arenaIsRated => 'ทัวร์นาเมนต์นี้ถูกคิดคะแนน และจะมีผลต่อระดับคะแนนของคุณ';

  @override
  String get arenaIsNotRated => 'ทัวร์นาเมนต์นี้ *ไม่* ถูกคิดคะแนน และจะ *ไม่* มีผลต่อระดับคะแนนของคุณ';

  @override
  String get arenaSomeRated => 'บางทัวร์นาเมนต์จะถูกคิดคะแนน และจะมีผลต่อระดับคะแนนของคุณ';

  @override
  String get arenaHowAreScoresCalculated => 'แต้มถูกคำนวณอย่างไร?';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'ชนะได้ 2 แต้ม เสมอได้ 1 แต้ม ส่วนแพ้จะไม่ได้แต้ม ถ้าคุณชนะสองเกมติดต่อกัน คุณจะเริ่มได้แต้มสองเท่าต่อเนื่องซึ่งแสดงโดยไอคอนเปลวไฟ เกมต่อๆไปจะยังมีมูลค่าสองเท่าจนกว่าคุณจะไม่ชนะเกม นั่นคือ ชนะได้ 4 แต้ม เสมอได้ 2 แต้ม ส่วนแพ้จะยังคงไม่ได้แต้ม ตัวอย่างเช่น ชนะ 2 เกมตามด้วยเสมอ จะได้ 6 แต้ม: 2 + 2 + (2 x 1)';

  @override
  String get arenaBerserk => 'สังเวียนเบอร์เซิร์ก';

  @override
  String get arenaBerserkAnswer => 'เมื่อผู้เล่นคลิกปุ่มเบอร์เซิร์กเมื่อเริ่มต้นเกม พวกเขาจะเสียเวลาในนาฬิกาไปครึ่งหนึ่ง แต่หากชนะเกมก็จะได้แต้มพิเศษทัวร์นาเมนต์อีก 1 แต้ม \n\nการใช้เบอร์เซิร์กในเกมที่ควบคุมเวลาโดยมีการเพิ่มเวลา การเพิ่มเวลาจะถูกยกเลิกไป (1+2 ถูกยกเว้น มันให้ 1+0)\n\nไม่มีเบอร์เซิร์กสำหรับเกมที่เวลาเริ่มต้นเป็นศูนย์ (0+1, 0+2)\n\nเบอร์เซิร์กมอบแต้มพิเศษเฉพาะถ้าคุณเล่นอย่างน้อย 7 รอบเดินในเกม';

  @override
  String get arenaHowIsTheWinnerDecided => 'ตัดสินผู้ชนะอย่างไร?';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'ผู้เล่นที่มีแต้มมากที่สุดเมื่อสรุปตามเวลาที่จำกัดไว้ของทัวร์นาเมนต์จะถูกประกาศให้เป็นผู้ชนะ';

  @override
  String get arenaHowDoesPairingWork => 'จับคู่แข่งกันอย่างไร?';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'เมื่อเริ่มต้นทัวร์นาเมนต์ ผู้เล่นจะถูกจับคู่โดยอิงตามระดับคะแนนของพวกเขา ทันทีที่คุณจบเกมและกลับไปที่ล็อบบี้ทัวร์นาเมนต์: คุณจะถูกจับคู่กับผู้เล่นในระดับที่ใกล้เคียงกับคุณ วิธีนี้เชื่อมั่นว่าใช้เวลารอน้อย อย่างไรก็ตามคุณอาจไม่ได้แข่งกับผู้เล่นอื่นๆ ในทัวร์นาเมนต์ครบทุกราย จงเล่นให้เร็ว แล้วกลับไปล็อบบี้เพื่อเล่นเกมเพิ่มเติมและชนะเพื่อแต้มที่มากขึ้น';

  @override
  String get arenaHowDoesItEnd => 'มันจบลงอย่างไร?';

  @override
  String get arenaHowDoesItEndAnswer => 'ทัวร์นาเมนต์มีนาฬิกานับถอยหลัง เมื่อเวลาถึงศูนย์ การจัดอันดับของทัวร์นาเมนต์จะหยุดนิ่งและจะประกาศผู้ชนะ ส่วนเกมที่กำลังแข่งอยู่จะต้องแข่งให้เสร็จสิ้น เพียงแต่จะไม่ถูกนับรวมในทัวร์นาเมนต์';

  @override
  String get arenaOtherRules => 'กติกาสำคัญอื่นๆ';

  @override
  String get arenaThereIsACountdown => 'มีการนับถอยหลังสำหรับการเดินครั้งแรกของคุณ หากไม่เดินภายในเวลาที่กำหนด คุณจะถูกปรับแพ้ให้กับคู่แข่งของคุณ';

  @override
  String get arenaThisIsPrivate => 'นี่คือทัวร์นาเมนต์ส่วนตัว';

  @override
  String arenaShareUrl(String param) {
    return 'แชร์ URL นี้เพื่อให้คนอื่นๆได้เข้าร่วม: $param';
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
      other: 'การเสมอกันภายในการเดิน $count ครั้งแรก จะไม่ได้รับแต้มทั้งคู่',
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
  String get contactContact => 'ติดต่อเรา';

  @override
  String get contactContactLishogi => 'ติดต่อ Lishogi';

  @override
  String get coordinatesCoordinates => 'พิกัด';

  @override
  String get coordinatesCoordinateTraining => 'การฝึกฝนพิกัด';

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
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'คุณสามารถวิเคราะห์เกมเพิ่มเติมได้อย่างมีประสิทธิภาพถ้าคุณไม่ต้องค้นหาชื่อช่องตาราง';

  @override
  String get coordinatesASquareNameAppears => 'A coordinate appears on the board and you must click on the corresponding square. You have 30 seconds to correctly map as many squares as possible!';

  @override
  String get coordinatesStartTraining => 'เริ่มฝึกฝน';

  @override
  String get learnLearnShogi => 'Learn shogi';

  @override
  String get learnByPlaying => 'ด้วยการเล่น!';

  @override
  String learnProgressX(String param) {
    return 'คืบหน้า: $param';
  }

  @override
  String get learnResetMyProgress => 'คืนค่าความคืบหน้าของฉัน';

  @override
  String get learnYouWillLoseAllYourProgress => 'คุณจะสูญเสียความคืบหน้าของคุณทั้งหมด!';

  @override
  String get learnPlay => 'เล่น!';

  @override
  String get learnShogiPieces => 'Shogi pieces';

  @override
  String get learnTheIntroduction => 'Introduction';

  @override
  String get learnIntroBasics => 'Let\'s learn some basics.';

  @override
  String get learnIntroIntro => 'Your journey begins here.';

  @override
  String get learnClickHereAfterYouveChosen => 'Click here or make a move after you\'ve chosen the piece design you like.';

  @override
  String get learnChoosePieceDesign => 'It\'s important that you can tell your pieces apart, so make sure you choose the right piece set.\nTo do that click on the cog wheel or your username (top right corner) and then click on \'piece set\'.';

  @override
  String get learnPromotionZone => 'When some of your pieces reach or leave the first three ranks in your opponent\'s territory you can choose to promote your piece and make it stronger.';

  @override
  String get learnSenteGoesFirst => 'In shogi the player who goes first is called sente and the player who goes second is called gote. Sente is sometimes represented by black color and gote by white. Make any move as sente to continue.';

  @override
  String get learnIntroCompleteTwo => 'You now know some basics! Now learn how individual pieces move.';

  @override
  String get learnTheRook => 'เรือ';

  @override
  String get learnItMovesInStraightLines => 'มันเดินตามแนวตรง';

  @override
  String get learnRookIntro => 'เรือเป็นหมากที่มีประสิทธิภาพสูง คุณพร้อมจะบัญชาการมันรึยัง?';

  @override
  String get learnRookGoal => 'คลิกที่เรือ\nเพื่อนำมันไปสู่ดาว!';

  @override
  String get learnGrabAllTheStarsRemember => 'Grab all the stars! Remember, look outside of the board.';

  @override
  String get learnRookPromotion => 'The rook promotes to the powerful dragon. Don\'t forget that you can also promote your piece when you leave the promotion zone.';

  @override
  String get learnRookSummary => 'The rook can go up, down, left or right as much as it wants.';

  @override
  String get learnDragonSummaryTwo => 'The dragon can move just like the unpromoted rook, but also one square in any diagonal direction, making it much stronger.';

  @override
  String get learnGrabAllTheStars => 'คว้าดาวทั้งหมด!';

  @override
  String get learnTheFewerMoves => 'ยิ่งคุณใช้การเดินน้อย\nคุณยิ่งได้คะแนนเพิ่ม!';

  @override
  String get learnRookComplete => 'ยินดีด้วย! คุณเข้าใจเกี่ยวกับเรือสำเร็จแล้ว';

  @override
  String get learnTheBishop => 'บิชอป';

  @override
  String get learnItMovesDiagonally => 'มันเดินตามแนวทแยง';

  @override
  String get learnBishopIntro => 'ต่อไปเราจะเรียนรู้วิธีซ้อมรบบิชอป!';

  @override
  String get learnEhThereIsNoPiece => 'Eh? There is no piece on the board. But look outside the board, a bishop! This area is where the pieces you captured go. You can place the piece back on the board. As usual, grab all the stars.';

  @override
  String get learnBishopPromotion => 'Promoting your bishop will make it stronger, it will turn into a piece called \"the horse\".';

  @override
  String get learnBishopSummary => 'The bishop moves in any diagonal direction.';

  @override
  String get learnHorseSummary => 'The promoted bishop moves also diagonally, but it can also go one square up, down, left or right as well.';

  @override
  String get learnBishopComplete => 'ยินดีด้วย! คุณสามารถบัญชาการบิชอปได้';

  @override
  String get learnTheKing => 'คิง';

  @override
  String get learnTheMostImportantPiece => 'หมากที่สำคัญที่สุด';

  @override
  String get learnKingIntro => 'คุณคือกษัตริย์ ถ้าคุณล้มในการสู้รบ เกมจะพ่ายแพ้';

  @override
  String get learnTheKingIsSlow => 'คิงนั้นเชื่องช้า';

  @override
  String get learnKingSummary => 'King can move in any direction, but only by one sqaure.';

  @override
  String get learnKingComplete => 'ตอนนี้คุณสามารถสั่งผู้บัญชาการได้แล้ว!';

  @override
  String get learnTheKnight => 'อัศวิน';

  @override
  String get learnItMovesInAnLShape => 'มันจะเดินแนวรูปตัว L';

  @override
  String get learnKnightIntro => 'นี่คือความท้าทายสำหรับคุณ อัศวินคือ... ชิ้นส่วนเล่ห์เหลี่ยม';

  @override
  String get learnKnightsHaveAFancyWay => 'อัศวินมีวิธีการกระโดดไปรอบๆอย่างแพรวพราว!';

  @override
  String get learnKnightSummary => 'The knight can jump in an L shape forward, but only by two squares forward and one square sideways. Its movement also isn\'t restricted by other pieces - it will just jump over them.';

  @override
  String get learnPknightSummary => 'Promoted knight moves are completely different from the unpromoted knight, but you can notice it moves the same as the gold general, so make sure to study that one thoroughly.';

  @override
  String get learnKnightPromotion => 'The knight can also be promoted. His movements change a lot after that, so pay attention.';

  @override
  String get learnKnightComplete => 'ยินดีด้วย! คุณได้เรียนรู้อัศวินแล้ว';

  @override
  String get learnThePawn => 'เบี้ย';

  @override
  String get learnItMovesForwardOnly => 'มันเดินไปข้างหน้าเท่านั้น';

  @override
  String get learnPawnIntro => 'เบี้ยอ่อนแอ แต่พวกมันบรรจุศักยภาพไว้มาก';

  @override
  String get learnPawnsMoveOneSquareOnly => 'เบี้ยเดินหนึ่งช่องเท่านั้น\nแต่เมื่อพวกมันเดินไปถึงอีกด้านของกระดาน พวกมันจะกลายเป็นชิ้นที่แข็งแกร่งขึ้น!';

  @override
  String get learnPawnPromotion => 'การเลื่อนขั้นเบี้ย';

  @override
  String get learnPawnComplete => 'ยินดีด้วย! เบี้ยไม่มีความลับใดต่อคุณแล้ว';

  @override
  String get learnPawnSummary => 'The pawn is a rather straightforward piece to understand.';

  @override
  String get learnTokinSummary => 'You should already be familiar with this pattern by now.';

  @override
  String get learnTheLance => 'The lance';

  @override
  String get learnItMovesStraightForward => 'It can go only forward.';

  @override
  String get learnLanceIntro => 'Use it wisely.';

  @override
  String get learnLancesAreStraighforward => 'Just move forward as much as you can, this should be easy for you.';

  @override
  String get learnLancePromotion => 'After the lance is promoted, it moves differently, but you\'ve already seen this somewhere - same as the gold general.';

  @override
  String get learnLanceSummary => 'Moves forward, this is really easy.';

  @override
  String get learnPlanceSummaryTwo => 'The promoted lance moves the same as the gold general.';

  @override
  String get learnLanceComplete => 'Great job!';

  @override
  String get learnTheGold => 'The gold general';

  @override
  String get learnItMovesInAnyDirectionExceptDiagonallyBack => 'The gold general moves in any direction EXCEPT diagonally back.';

  @override
  String get learnGoldIntro => 'The gold general movements might be a bit harder to remember at first, but you can surely do it.';

  @override
  String get learnGoldDoesntPromote => 'The gold general together with the king is the only piece you CAN\'T promote.';

  @override
  String get learnGoldSummary => 'Try to remember these moves, many pieces move the same after they are promoted.';

  @override
  String get learnGoldComplete => 'Congratulations! You got this.';

  @override
  String get learnTheSilver => 'The silver general';

  @override
  String get learnItMovesEitherForwardOrDiagonallyBack => 'The silver general moves either forward or diagonally back.';

  @override
  String get learnSilverIntro => 'Another piece with unusual movements, but this is the last one. Promise!';

  @override
  String get learnSilverPromotion => 'When you promote the silver general his movements are the same as the gold general.';

  @override
  String get learnSilverSummary => 'You will surely remember these moves with some practice.';

  @override
  String get learnPsilverSummary => 'Same as the gold general, you will see this a lot.';

  @override
  String get learnSilverComplete => 'Congratulations! You are on a roll.';

  @override
  String get learnFundamentals => 'ความรู้พื้นฐาน';

  @override
  String get learnCapture => 'การจับกิน';

  @override
  String get learnTakeTheEnemyPieces => 'ยึดหมากของศัตรู';

  @override
  String get learnCaptureIntro => 'ระบุหมากที่คู่แข่งไม่ได้ปกป้องไว้ แล้วจับกินหมากนั้น!';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => 'Take the enemy pieces!\nAnd don\'t lose yours.';

  @override
  String get learnCaptureComplete => 'ยินดีด้วย! คุณรู้วิธีสู้ด้วยตัวหมากรุกแล้ว!';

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
  String get learnProtection => 'การปกป้อง';

  @override
  String get learnKeepYourPiecesSafe => 'รักษาหมากของคุณให้ปลอดภัย';

  @override
  String get learnProtectionIntro => 'ระบุหมากที่ถูกคู่แข่งของคุณโจมตี แล้วปกป้องพวกมัน!';

  @override
  String get learnProtectionComplete => 'ยินดีด้วย! หมากที่คุณไม่เสียคือหมากที่คุณชนะ!';

  @override
  String get learnEscape => 'คุณกำลังถูกโจมตี!\nจงหลีกหนีจากภัยคุกคาม!';

  @override
  String get learnNoEscape => 'ไม่มีทางหลีกหนี\nแต่คุณสามารถปกป้องได้!';

  @override
  String get learnMakeSureAllSafe => 'Make sure all your pieces are safe!';

  @override
  String get learnDontForgetYouCanDropToDefend => 'Don’t forget you can drop pieces to defend!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'อย่าให้พวกเขา\nยึดหมากที่ไม่ได้ปกป้องไป!';

  @override
  String get learnCheckInOne => 'รุกในหนึ่งครั้ง';

  @override
  String get learnAttackTheOpponentsKing => 'โจมตีคิงของคู่แข่ง';

  @override
  String get learnCheckInOneIntro => 'เพื่อรุกคู่แข่งของคุณ ให้โจมตีคิงของพวกเขา พวกเขาจะต้องปกป้องมัน!';

  @override
  String get learnCheckInOneGoal => 'พุ่งเป้าไปที่คิงของคู่แข่ง\nโดยเดินครั้งเดียว!';

  @override
  String get learnCheckInOneComplete => 'ยินดีด้วย! คุณได้รุกคู่แข่งของคุณ บังคับให้พวกเขาต้องปกป้องคิง!';

  @override
  String get learnOutOfCheck => 'พ้นการถูกรุก';

  @override
  String get learnDefendYourKing => 'ปกป้องคิงของคุณ';

  @override
  String get learnOutOfCheckIntro => 'คุณกำลังถูกรุก! คุณต้องหลีกหนี หรือกีดกันการโจมตี';

  @override
  String get learnIfYourKingIsAttacked => 'If your king is attacked, you must deal with the attack.';

  @override
  String get learnEscapeWithTheKing => 'หลีกหนีด้วยคิง!';

  @override
  String get learnTheKingCannotEscapeButBlock => 'คิงไม่สามารถหลีกหนีได้\nแต่คุณสามารถกีดกันการโจมตี!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'คุณสามารถพ้นจากการถูกรุก\nโดยการยึดหมากที่กำลังโจมตี';

  @override
  String get learnGetOutOfCheck => 'Get out of check!';

  @override
  String get learnWatchOutForYourOpponentsReply => 'Watch out for your opponent\'s reply!';

  @override
  String get learnOutOfCheckComplete => 'ยินดีด้วย! คิงของคุณไม่ถูกยึด มั่นใจว่าคุณสามารถป้องกันการรุกได้!';

  @override
  String get learnMateInOne => 'จนในหนึ่งครั้ง';

  @override
  String get learnDefeatTheOpponentsKing => 'ปราบคิงของคู่แข่ง';

  @override
  String get learnMateInOneIntro => 'คุณจะชนะเมื่อคู่แข่งไม่สามารถปกป้องการรุกได้';

  @override
  String get learnToWinInShogi => 'To win in shogi, check your opponent\'s king such that they cannot defend. This is mate, or tsume.';

  @override
  String get learnDropsCommonDeliverMate => 'Drops are a very common way to deliver mate.';

  @override
  String get learnAttackYourOpponentsKing => 'โจมตีคิงของคู่แข่ง\nโดยที่เขาไม่สามารถจะปกป้องได้!';

  @override
  String get learnChooseYourPieceCarefully => 'Choose your piece carefully!';

  @override
  String get learnMateWithADroppedPawnIs => 'Mate with a dropped pawn is illegal - in a real game you would be forfeited!';

  @override
  String get learnMateWithAPushedPawnIs => 'Mate with a pushed pawn is fine.';

  @override
  String get learnMateInOneComplete => 'ยินดีด้วย! นั่นคือวิธีที่คุณจะชนะเกมหมากรุก!';

  @override
  String get learnIntermediate => 'ระดับปานกลาง';

  @override
  String get learnBoardSetup => 'การจัดกระดาน';

  @override
  String get learnHowTheGameStarts => 'วิธีเริ่มต้นเกม';

  @override
  String get learnBoardSetupIntro => 'สองกองทัพเผชิญหน้ากัน พร้อมที่จะต่อสู้';

  @override
  String get learnThisIsTheInitialPosition => 'นี่คือตำแหน่งตั้งต้น\nของทุกๆเกมหมากรุก!\nจงทำการเดิน เพื่อดำเนินการต่อ';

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
  String get learnBoardSetupComplete => 'ยินดีด้วย! คุณรู้วิธีจัดกระดานหมากรุกแล้ว';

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
  String get learnAdvanced => 'ขั้นสูง';

  @override
  String get learnPieceValue => 'ค่าของตัวหมาก';

  @override
  String get learnEvaluatePieceStrength => 'ประเมินความแกร่งของหมาก';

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
  String get learnWhatNext => 'มีอะไรต่อ?';

  @override
  String get learnYouKnowHowToPlayShogi => 'You know how to play shogi, congratulations! Do you want to become a stronger player?';

  @override
  String get learnRegister => 'ลงทะเบียน';

  @override
  String get learnGetAFreeLishogiAccount => 'รับบัญชี Lishogi ฟรี';

  @override
  String get learnExerciseYourTacticalSkills => 'ฝึกทักษะกลยุทธ์ของคุณ';

  @override
  String get learnShogiResources => 'Shogi resources';

  @override
  String get learnCuratedShogiResources => 'See our curated list of shogi resources';

  @override
  String get learnPlayPeople => 'เล่นกับผู้คน';

  @override
  String get learnOpponentsFromAroundTheWorld => 'คู่แข่งจากทั่วโลก';

  @override
  String get learnPlayMachine => 'เล่นกับจักรกล';

  @override
  String get learnTestYourSkillsWithTheComputer => 'ทดสอบทักษะของคุณกับคอมพิวเตอร์';

  @override
  String get learnLetsGo => 'ไปกันเลย!';

  @override
  String learnStageX(String param) {
    return 'ขั้นที่ $param';
  }

  @override
  String get learnAwesome => 'ดีเลิศ!';

  @override
  String get learnExcellent => 'ยอดเยี่ยม!';

  @override
  String get learnGreatJob => 'ดีมาก!';

  @override
  String get learnPerfect => 'สมบูรณ์แบบ!';

  @override
  String get learnOutstanding => 'สุดยอด!';

  @override
  String get learnWayToGo => 'ลุยต่อ!';

  @override
  String get learnYesYesYes => 'ใช่เลย!';

  @override
  String get learnYoureGoodAtThis => 'คุณเก่งเรื่องนี้นะ!';

  @override
  String get learnNailedIt => 'เป๊ะเลย';

  @override
  String get learnRightOn => 'ถูกต้องเลย!';

  @override
  String learnStageXComplete(String param) {
    return 'ขั้นที่ $param สมบูรณ์';
  }

  @override
  String get learnNext => 'ถัดไป';

  @override
  String get learnBackToMenu => 'กลับสู่เมนู';

  @override
  String get learnPuzzleFailed => 'แก้ปริศนาล้มเหลว!';

  @override
  String get learnRetry => 'ลองใหม่';

  @override
  String get learnFailedToSaveScore => 'Failed to save your score';

  @override
  String get learnFailedToResetProgress => 'Failed to reset your progress';

  @override
  String get patronDonate => 'บริจาค';

  @override
  String get patronLishogiPatron => 'Lishogi Patron';

  @override
  String get patronBecomePatron => 'Become a Lishogi Patron';

  @override
  String perfStatPerfStats(String param) {
    return 'สถิติ $param';
  }

  @override
  String get perfStatViewTheGames => 'ดูเกม';

  @override
  String get perfStatProvisional => 'แบบชั่วคราว';

  @override
  String get perfStatNotEnoughRatedGames => 'จำนวนเกมที่ได้เล่นแบบคิดคะแนน ไม่เพียงพอในการสร้างระดับคะแนนที่เชื่อถือได้';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'ความคืบหน้าใน $param เกมล่าสุด:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'ค่าเบี่ยงเบนระดับคะแนน: $param';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return 'Lower value means the rating is more stable. Above $param, the rating is considered provisional.';
  }

  @override
  String get perfStatTotalGames => 'เกมทั้งหมด';

  @override
  String get perfStatRatedGames => 'เกมที่คิดคะแนน';

  @override
  String get perfStatTournamentGames => 'เกมทัวร์นาเมนต์';

  @override
  String get perfStatBerserkedGames => 'เกมเบอร์เซิร์ก';

  @override
  String get perfStatTimeSpentPlaying => 'เวลาที่ใช้เล่น';

  @override
  String get perfStatAverageOpponent => 'คู่แข่งโดยเฉลี่ย';

  @override
  String get perfStatVictories => 'ชัยชนะ';

  @override
  String get perfStatDefeats => 'ปราชัย:';

  @override
  String get perfStatDisconnections => 'การขาดการเชื่อมต่อ';

  @override
  String get perfStatNotEnoughGames => 'เกมที่เล่นไม่เพียงพอ';

  @override
  String perfStatHighestRating(String param) {
    return 'ระดับคะแนนสูงสุด: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'ระดับคะแนนต่ำสุด: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return 'จาก $param1 ถึง $param2';
  }

  @override
  String get perfStatWinningStreak => 'การชนะต่อเนื่อง';

  @override
  String get perfStatLosingStreak => 'การแพ้ต่อเนื่อง';

  @override
  String perfStatLongestStreak(String param) {
    return 'ค่าต่อเนื่องสูงสุด: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'ค่าต่อเนื่องปัจจุบัน: $param';
  }

  @override
  String get perfStatBestRated => 'ชนะระดับคะแนนที่ดีที่สุด';

  @override
  String get perfStatWorstRated => 'แพ้ระดับคะแนนที่แย่ที่สุด';

  @override
  String get perfStatGamesInARow => 'เกมที่เล่นติดต่อกัน';

  @override
  String get perfStatLessThanOneHour => 'น้อยกว่าหนึ่งชั่วโมงระหว่างเกม';

  @override
  String get perfStatMaxTimePlaying => 'เวลาที่ใช้เล่นสูงสุด';

  @override
  String get perfStatNow => 'ขณะนี้';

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
  String get preferencesPreferences => 'การตั้งค่า';

  @override
  String get preferencesGameDisplay => 'Game display';

  @override
  String get preferencesBoardLayout => 'Game board layout';

  @override
  String get preferencesDefaultBoardLayout => 'Default';

  @override
  String get preferencesClearHands => 'Hide ghosts of pieces in hand';

  @override
  String get preferencesHandsBackground => 'Show background behind pieces in hand';

  @override
  String get preferencesPieceAnimation => 'ความเร็วตัวหมาก';

  @override
  String get preferencesBoardHighlightsLastDests => 'Board highlights - last move/drop';

  @override
  String get preferencesBoardHighlightsCheck => 'Board highlights - check';

  @override
  String get preferencesPieceDestinations => 'เส้นทางของหมาก (ช่องที่เดินได้ และการเดินล่วงหน้า)';

  @override
  String get preferencesDropDestinations => 'Drop destinations (valid drops and predrops)';

  @override
  String get preferencesBoardCoordinates => 'พิกัดกระดาน';

  @override
  String get preferencesMoveListWhilePlaying => 'แสดงรายชื่อตาที่เดินในขณะที่เล่น';

  @override
  String get preferencesColorName => 'Name used for individual players';

  @override
  String get preferencesDisplayTouchSquareOverlay => 'Square highlight overlay on touch devices';

  @override
  String get preferencesZenMode => 'โหมดซ่อนเร้น';

  @override
  String get preferencesDisplayBoardResizeHandle => 'แสดงตัวปรับขนาดกระดาน';

  @override
  String get preferencesOnlyOnInitialPosition => 'เฉพาะก่อนเริ่มเดินหมาก';

  @override
  String get preferencesShogiClock => 'Shogi clock';

  @override
  String get preferencesTenthsOfSeconds => 'ทศนิยมของวินาที';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'เมื่อเหลือเวลา < 10 วินาที';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'เสียงเมื่อเวลาถึงจุดวิกฤต';

  @override
  String get preferencesGiveMoreTime => 'ให้เวลาเพิ่ม';

  @override
  String get preferencesGameBehavior => 'พฤติกรรมของเกม';

  @override
  String get preferencesHowDoYouMovePieces => 'คุณเดินหมากอย่างไร?';

  @override
  String get preferencesClickTwoSquares => 'คลิกช่องสองช่อง';

  @override
  String get preferencesDragPiece => 'ลากหมาก';

  @override
  String get preferencesBothClicksAndDrag => 'ทั้งคู่';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'การเดินล่วงหน้า (การเล่นในขณะที่เป็นตาเดินของคู่แข่ง)';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'การเดินใหม่ (เมื่อคู่แข่งยินยอม)';

  @override
  String get preferencesInCasualGamesOnly => 'เฉพาะเกมธรรมดา';

  @override
  String get preferencesMoveConfirmation => 'ยืนยันการเดิน';

  @override
  String get preferencesInCorrespondenceGames => 'เกมแบบยาวนาน';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'แบบยาวนานและแบบไม่จำกัดเวลา';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'ยืนยันการยอมแพ้และข้อเสนอการเสมอ';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'ทำการเดินด้วยแป้นพิมพ์';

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
  String get preferencesYourPreferencesHaveBeenSaved => 'การตั้งค่าของคุณถูกบันทึกแล้ว';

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
  String get puzzlePuzzleThemes => 'รูปแบบปริศนา';

  @override
  String get puzzleRecommended => 'แนะนำ';

  @override
  String get puzzlePhases => 'ช่วงของเกม';

  @override
  String get puzzleMotifs => 'เป้าหมาย';

  @override
  String get puzzleLengths => 'จำนวนตาเดิน';

  @override
  String get puzzleMates => 'การรุกจน';

  @override
  String get puzzleGoals => 'เป้าหมาย';

  @override
  String get puzzleOrigin => 'ต้นกำเนิดเกม';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'คุณชอบปริศนานี้ไหม?';

  @override
  String get puzzleVoteToLoadNextOne => 'ให้คะแนนเพี่อโหลดปริศนาต่อไป!';

  @override
  String puzzleYourPuzzleRatingX(String param) {
    return 'Your puzzle rating: $param';
  }

  @override
  String puzzleFindTheBestMoveForX(String param) {
    return 'Find the best move for $param.';
  }

  @override
  String get puzzleToGetPersonalizedPuzzles => 'ถ้าต้องการปริศนาที่เหมาะสมกับคุณ:';

  @override
  String puzzlePuzzleId(String param) {
    return 'ปริศนา $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => 'ปริศนาประจำวัน';

  @override
  String get puzzleClickToSolve => 'คลิกเพื่อแก้ปริศนา';

  @override
  String get puzzleBestMove => 'เดินได้ดีที่สุด!';

  @override
  String get puzzleKeepGoing => 'เดินต่อไป...';

  @override
  String get puzzlePuzzleSuccess => 'แก้ไขปริศนาสำเร็จ!';

  @override
  String get puzzlePuzzleComplete => 'แก้ไขปริศนาสำเร็จ!';

  @override
  String get puzzleNotTheMove => 'ไม่ใช่การเดินที่ถูกต้อง!';

  @override
  String get puzzleTrySomethingElse => 'ลองเดินอย่างอื่น';

  @override
  String puzzleRatingX(String param) {
    return 'ระดับคะแนน: $param';
  }

  @override
  String get puzzleHidden => 'ถูกซ่อน';

  @override
  String puzzlePuzzleSource(String param) {
    return 'Source: $param';
  }

  @override
  String get puzzleContinueTraining => 'ฝึกต่อ';

  @override
  String get puzzleDifficultyLevel => 'ระดับความยาก';

  @override
  String get puzzleNormal => 'ปานกลาง';

  @override
  String get puzzleEasier => 'ง่าย';

  @override
  String get puzzleEasiest => 'ง่ายที่สุด';

  @override
  String get puzzleHarder => 'ยาก';

  @override
  String get puzzleHardest => 'ยากที่สุด';

  @override
  String get puzzleAddAnotherTheme => 'เพิ่มธีมใหม่';

  @override
  String get puzzleJumpToNextPuzzleImmediately => 'ข้ามสู่ปริศนาต่อไปทันทีเมื่อแก้ปริศนาปัจจุบันสำเร็จ';

  @override
  String get puzzlePuzzleDashboard => 'ภาพรวมการแก้ปริศนา';

  @override
  String get puzzlePuzzleDashboardSubtitle => 'Train, analyse, improve';

  @override
  String get puzzleImprovementAreas => 'จุดอ่อน';

  @override
  String get puzzleImprovementAreasSubtitle => 'Train these to optimize your progress!';

  @override
  String get puzzleStrengths => 'จุดแข็ง';

  @override
  String get puzzleStrengthsSubtitle => 'You perform the best in these themes';

  @override
  String get puzzleHistory => 'ประวัติการแก้ปริศนา';

  @override
  String get puzzleSolved => 'แก้แล้ว';

  @override
  String get puzzleFailed => 'ล้มเหลว';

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
      other: 'ถูกเล่น $count ครั้ง',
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
  String get puzzleThemeAdvantage => 'ความได้เปรียบ';

  @override
  String get puzzleThemeAdvantageDescription => 'ชิงโอกาสได้เปรียบมาให้ได้ (200cp ≤ eval ≤ 600cp)';

  @override
  String get puzzleThemeCrushing => 'Crushing';

  @override
  String get puzzleThemeCrushingDescription => 'Spot the opponent blunder to obtain a crushing advantage.';

  @override
  String get puzzleThemeEquality => 'Equality';

  @override
  String get puzzleThemeEqualityDescription => 'Come back from a losing position, and secure a draw or a balanced position.';

  @override
  String get puzzleThemeEndgame => 'ท้ายเกม';

  @override
  String get puzzleThemeEndgameDescription => 'A tactic during the last phase of the game.';

  @override
  String get puzzleThemeFork => 'การโจมตีสองทาง';

  @override
  String get puzzleThemeForkDescription => 'A move where the moved piece attacks two opponent pieces at once.';

  @override
  String get puzzleThemeLong => 'สามตาเดิน';

  @override
  String get puzzleThemeLongDescription => 'ปริศนาที่มี 3 ตาเดิน';

  @override
  String get puzzleThemeMate => 'รุกจน';

  @override
  String get puzzleThemeMateDescription => 'ชนะเกมอย่างมีสไตล์!';

  @override
  String get puzzleThemeMateIn1 => 'รุกจนใน 1 ตา';

  @override
  String get puzzleThemeMateIn1Description => 'รุกจนให้ได้โดยการเดินครั้งเดียว';

  @override
  String get puzzleThemeMateIn3 => 'รุกจนใน 3 ตา';

  @override
  String get puzzleThemeMateIn3Description => 'รุกจนให้ได้โดยการเดินสามครั้ง';

  @override
  String get puzzleThemeMateIn5 => 'รุกจนใน 5 ตาหรือมากกว่านั้น';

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
  String get puzzleThemeMiddlegame => 'กลางเกม';

  @override
  String get puzzleThemeMiddlegameDescription => 'A tactic during the second phase of the game.';

  @override
  String get puzzleThemeOneMove => '1 ตาเดิน';

  @override
  String get puzzleThemeOneMoveDescription => 'ปริศนาที่มีแค่ 1 ตาเดิน';

  @override
  String get puzzleThemeOpening => 'การเปิดเกม';

  @override
  String get puzzleThemeOpeningDescription => 'A tactic during the first phase of the game.';

  @override
  String get puzzleThemePin => 'การกด';

  @override
  String get puzzleThemePinDescription => 'A tactic involving pins, where a piece is unable to move without revealing an attack on a higher value piece.';

  @override
  String get puzzleThemeSacrifice => 'การเสียเพื่อแลก';

  @override
  String get puzzleThemeSacrificeDescription => 'A tactic involving giving up material in the short-term, to gain an advantage again after a forced sequence of moves.';

  @override
  String get puzzleThemeShort => 'สองตาเดิน';

  @override
  String get puzzleThemeShortDescription => 'ปริศนาที่มี 2 ตาเดิน';

  @override
  String get puzzleThemeHealthyMix => 'Healthy mix';

  @override
  String get puzzleThemeHealthyMixDescription => 'มีทุกอย่างอยู่ในนี้ คุณไม่รู้ว่าจะเจออะไรบ้าง ดังนั้นคุณจะต้องเตรียมตัวให้ดี';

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
  String get puzzleThemeVeryLong => '4 ตาเดินหรือมากกว่านั้น';

  @override
  String get puzzleThemeVeryLongDescription => 'ปริศนาที่มี 4 ตาเดินขึ้นไป';

  @override
  String get puzzleThemeLishogiGames => 'From Lishogi games';

  @override
  String get puzzleThemeLishogiGamesDescription => 'Puzzles generated from games played on Lishogi.';

  @override
  String get puzzleThemeOtherSources => 'From other sources';

  @override
  String get puzzleThemeOtherSourcesDescription => 'Many thanks to everyone who submitted or allowed Lishogi to use these puzzles!';

  @override
  String get searchSearch => 'ค้นหา';

  @override
  String get settingsSettings => 'การตั้งค่า';

  @override
  String get settingsCloseAccount => 'ปิดบัญชี';

  @override
  String get settingsClosingIsDefinitive => 'การปิดจะย้อนกลับมาไม่ได้ คุณแน่ใจหรือไม่?';

  @override
  String get settingsCantOpenSimilarAccount => 'คุณไม่ได้รับอนุญาตให้เปิดบัญชีใหม่ด้วยที่ชื่อเหมือนกัน แม้อักษรจะต่างขนาดตัวพิมพ์';

  @override
  String get settingsChangedMindDoNotCloseAccount => 'ฉันเปลี่ยนใจแล้ว, อย่าปิดบัญชีของฉัน';

  @override
  String get settingsCloseAccountExplanation => 'คุณแน่ใจว่าต้องการปิดบัญชีของคุณ? การปิดบัญชีเป็นการตัดสินใจที่ถาวร คุณจะไม่สามารถเข้าสู่ระบบได้อีก';

  @override
  String get settingsThisAccountIsClosed => 'บัญชีนี้ถูกปิดแล้ว';

  @override
  String get shogi => 'Shogi';

  @override
  String get playWithAFriend => 'เล่นกับเพื่อน';

  @override
  String get playWithTheMachine => 'เล่นกับคอมพิวเตอร์';

  @override
  String get playOtherPlayers => 'Play other players';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'ให้ URL นี้เพื่อเชิญคนมาเล่น';

  @override
  String get gameOver => 'จบเกม';

  @override
  String get waitingForOpponent => 'กำลังรอคู่แข่ง';

  @override
  String get waiting => 'กำลังรอ';

  @override
  String get yourTurn => 'ตาคุณ';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return 'Defeated $param1 level $param2';
  }

  @override
  String get level => 'ระดับ';

  @override
  String levelX(String param) {
    return 'Level $param';
  }

  @override
  String get toggleTheChat => 'เปิด/ปิดการสนทนา';

  @override
  String get chat => 'สนทนา';

  @override
  String get page => 'Page';

  @override
  String get resign => 'ยอมแพ้';

  @override
  String get checkmate => 'รุกจน';

  @override
  String get stalemate => 'อับ';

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
  String get white => 'ขาว';

  @override
  String get sente => 'Sente';

  @override
  String get black => 'ดำ';

  @override
  String get shitate => 'Shitate';

  @override
  String get uwate => 'Uwate';

  @override
  String get randomColor => 'สุ่มฝั่ง';

  @override
  String get createAGame => 'สร้างเกม';

  @override
  String xIsVictorious(String param) {
    return '$param is victorious';
  }

  @override
  String youPlayAsX(String param) {
    return 'You play as $param';
  }

  @override
  String get itsYourTurn => 'ตาคุณ!';

  @override
  String get cheatDetected => 'ตรวจพบการโกง';

  @override
  String get newOpponent => 'คู่แข่งใหม่';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'คู่แข่งต้องการเล่นเกมใหม่กับคุณ';

  @override
  String get joinTheGame => 'เข้าร่วมเกม';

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
  String get opponentLeftChoices => 'คู่แข่งอาจทิ้งเกมไปแล้ว คุณสามารถถือสิทธิ์ให้ตัวเองชนะ ถือสิทธิ์ให้เกมเสมอ หรือรอคู่แข่ง';

  @override
  String get forceResignation => 'ถือสิทธิ์ชนะ';

  @override
  String get forceDraw => 'ถือสิทธิ์เสมอ';

  @override
  String get talkInChat => 'กรุณาสนทนาอย่างสุภาพ';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get noTeamAdsInChat => 'Please don\'t advertise teams in the chat.';

  @override
  String get voiceChat => 'Voice chat';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'คนแรกที่เข้ามาใน URL นี้ จะได้เล่นกับคุณ';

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
  String get requestAComputerAnalysis => 'ขอการวิเคราะห์ด้วยคอมพิวเตอร์';

  @override
  String get computerAnalysis => 'การวิเคราะห์ด้วยคอมพิวเตอร์';

  @override
  String get computerAnalysisAvailable => 'สามารถวิเคราะห์ด้วยคอมพิวเตอร์';

  @override
  String get analysis => 'กระดานวิเคราะห์';

  @override
  String get analysisDescription => 'Analyse shogi positions and variations on an interactive shogi board';

  @override
  String depthX(String param) {
    return 'ความลึก $param ตา';
  }

  @override
  String get serverAnalysis => 'Server analysis';

  @override
  String get usingServerAnalysis => 'เซิร์ฟเวอร์กำลังวิเคราะห์';

  @override
  String get loadingEngine => 'กำลังโหลด...';

  @override
  String get engineFailedToLoad => 'Engine failed to load';

  @override
  String get cloudAnalysis => 'กำลังวิเคราะห์ด้วยระบบคลาวด์';

  @override
  String get localAnalysis => 'Local analysis';

  @override
  String get goDeeper => 'ลึกอีก';

  @override
  String get showThreat => 'แสดงตาเดินของคู่ต่อสู้ที่อันตราย';

  @override
  String get inLocalBrowser => 'ในเบราว์เซอร์ท้องถิ่น';

  @override
  String get toggleLocalEvaluation => 'เปิด/ปิดการประเมินท้องถิ่น';

  @override
  String get promoteVariation => 'เลื่อนขั้นตัวแปร';

  @override
  String get makeMainLine => 'สร้างเส้นทางหลัก';

  @override
  String get deleteFromHere => 'ลบจากที่นี่';

  @override
  String get forceVariation => 'ทำให้เป็นการผันแปร';

  @override
  String get move => 'ตาเดิน';

  @override
  String get capture => 'การจับกิน';

  @override
  String get close => 'ปิด';

  @override
  String get unknown => 'ไม่แน่ชัด';

  @override
  String averageRatingX(String param) {
    return 'แต้มเฉลี่ยอยู่ที่ $param แต้ม';
  }

  @override
  String get noGameFound => 'ไม่พบเกม';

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
  String get delete => 'ลบ';

  @override
  String get deleteThisImportedGame => 'ลบเกมที่ป้อนไว้?';

  @override
  String get replayMode => 'เล่นซ้ำ';

  @override
  String get realtimeReplay => 'ตามที่เล่นจริง';

  @override
  String get byCPL => 'ตามแต้มเสีย';

  @override
  String get bestMoveArrow => 'ศรตาเดินที่ดีที่สุด';

  @override
  String get evaluationGauge => 'แถบประเมิน';

  @override
  String get multipleLines => 'จำนวนเส้นทางการเดิน';

  @override
  String get cpus => 'จำนวนซีพียูที่ใช้';

  @override
  String get memory => 'หน่วยความจำที่ใช้';

  @override
  String get infiniteAnalysis => 'การวิเคราะห์อนันต์';

  @override
  String get removesTheDepthLimit => 'ไม่จำกัดความลึก อาจทำให้เครื่องร้อน';

  @override
  String get blunder => 'พลาดมหันต์';

  @override
  String get blunders => 'Blunders';

  @override
  String get mistake => 'พลาด';

  @override
  String get mistakes => 'Mistakes';

  @override
  String get inaccuracy => 'ไม่แม่นยำ';

  @override
  String get inaccuracies => 'Inaccuracies';

  @override
  String get moveTimes => 'เวลาที่ใช้ในการเดิน';

  @override
  String get flipBoard => 'หมุนกระดาน';

  @override
  String get offerDraw => 'เสนอว่าเสมอ';

  @override
  String get offerAdjournment => 'Offer adjournment';

  @override
  String get offerResumption => 'Offer resumption';

  @override
  String get acceptResumption => 'Accept resumption';

  @override
  String get draw => 'เสมอ';

  @override
  String get gameAdjourned => 'Game was adjourned';

  @override
  String get gameResumed => 'Game was resumed';

  @override
  String get currentGames => 'เกมในขณะนี้';

  @override
  String get viewInFullSize => 'ดูแบบเต็มขนาด';

  @override
  String get logOut => 'ลงชื่อออก';

  @override
  String get signIn => 'ลงชื่อเข้าใช้';

  @override
  String get youNeedAnAccountToDoThat => 'คุณต้องมีบัญชีผู้ใช้เพื่อทำสิ่งนั้น';

  @override
  String get signUp => 'ลงทะเบียน';

  @override
  String get computersAreNotAllowedToPlay => 'ผู้เล่นที่เป็นคอมพิวเตอร์หรือใช้คอมพิวเตอร์ช่วย จะไม่ได้รับอนุญาตให้เล่น  โปรดอย่าใช้การช่วยเหลือจากตัวช่วยเล่นหมากรุก, ฐานข้อมูล หรือบุคคลอื่น ในขณะเล่น';

  @override
  String get games => 'เกม';

  @override
  String get forum => 'ห้องอภิปราย';

  @override
  String get forumDescription => 'Shogi discussions and feedback about Lishogi development';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 ได้โพสต์ในหัวข้อ  $param2';
  }

  @override
  String get latestForumPosts => 'โพสต์อภิปรายล่าสุด';

  @override
  String get players => 'ผู้เล่น';

  @override
  String get friends => 'เพื่อน';

  @override
  String get discussions => 'การสนทนา';

  @override
  String get today => 'วันนี้';

  @override
  String get yesterday => 'เมื่อวาน';

  @override
  String get minutesPerSide => 'นาทีต่อฝ่าย';

  @override
  String get variant => 'ตัวแปรกติกา';

  @override
  String get variants => 'ตัวแปรกติกา';

  @override
  String get timeControl => 'กำหนดเวลา';

  @override
  String get realTime => 'เวลาตามจริง';

  @override
  String get correspondence => 'ยาวนาน';

  @override
  String get daysPerTurn => 'วันต่อตาเดิน';

  @override
  String get oneDay => 'หนึ่งวัน';

  @override
  String get time => 'เวลา';

  @override
  String get rating => 'ระดับคะแนน';

  @override
  String get ratingStats => 'สถิติระดับคะแนน';

  @override
  String get username => 'ชื่อผู้ใช้';

  @override
  String get usernameOrEmail => 'ชื่อผู้ใช้ หรืออีเมล';

  @override
  String get changeUsername => 'เปลี่ยนชื่อผู้ใช้';

  @override
  String get changeUsernameNotSame => 'เฉพาะตัวอักษรพิมพ์ใหญ่พิมพ์เล็กที่เปลี่ยนได้ เช่น \"johndoe\" เป็น \"JohnDoe\"';

  @override
  String get changeUsernameDescription => 'เปลี่ยนชื่อผู้ใช้ของคุณ สามารถทำได้เพียงครั้งเดียวเท่านั้น และอนุญาตให้เปลี่ยนได้เฉพาะตัวอักษรพิมพ์ใหญ่พิมพ์เล็ก';

  @override
  String get password => 'รหัสผ่าน';

  @override
  String get changePassword => 'เปลี่ยนรหัสผ่าน';

  @override
  String get changeEmail => 'เปลี่ยนอีเมล';

  @override
  String get email => 'อีเมล';

  @override
  String get passwordReset => 'ตั้งรหัสผ่านใหม่';

  @override
  String get loginByEmail => 'Log in by email';

  @override
  String get rank => 'อันดับ';

  @override
  String get rankGrade => 'Rank';

  @override
  String rankX(String param) {
    return 'อันดับ: $param';
  }

  @override
  String get gamesPlayed => 'เกมที่ได้เล่น';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get start => 'Start';

  @override
  String get timeOut => 'Time out';

  @override
  String get drawOfferSent => 'ส่งการขอเสมอแล้ว';

  @override
  String get drawOfferAccepted => 'ยอมรับการขอเสมอแล้ว';

  @override
  String get drawOfferCanceled => 'การขอเสมอถูกยกเลิก';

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
  String get yourOpponentOffersADraw => 'คู่แข่งขอเสมอ';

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
  String get accept => 'ยอมรับ';

  @override
  String get decline => 'ปฏิเสธ';

  @override
  String get playingRightNow => 'กำลังเล่น';

  @override
  String get eventInProgress => 'กำลังแข่ง';

  @override
  String get finished => 'จบแล้ว';

  @override
  String finishesX(String param) {
    return 'เสร็จสิ้น$param';
  }

  @override
  String get abortGame => 'ยกเลิกเกม';

  @override
  String get gameAborted => 'เกมถูกยกเลิก';

  @override
  String get rules => 'Rules';

  @override
  String get standard => 'มาตรฐาน';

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
  String get unlimited => 'ไม่จำกัด';

  @override
  String get mode => 'รูปแบบการเล่น';

  @override
  String get casual => 'เกมสบาย ๆ';

  @override
  String get rated => 'เกมคิดแต้ม';

  @override
  String get casualTournament => 'เกมสบาย ๆ';

  @override
  String get ratedTournament => 'เกมคิดแต้ม';

  @override
  String get rematch => 'ท้าดวลอีกครั้ง';

  @override
  String get rematchOfferSent => 'ส่งการขอท้าดวลแล้ว';

  @override
  String get rematchOfferAccepted => 'ยอมรับการท้าดวลแล้ว';

  @override
  String get rematchOfferCanceled => 'การท้าดวลถูกยกเลิก';

  @override
  String get rematchOfferDeclined => 'การท้าดวลถูกปฏิเสธ';

  @override
  String get viewRematch => 'ชมการขอท้าดวลซ้ำ';

  @override
  String get confirmMove => 'ยืนยันการเดิน';

  @override
  String get play => 'เล่น';

  @override
  String get inbox => 'กล่องเข้า';

  @override
  String get streamerManager => 'ตัวจัดการผู้สตรีม';

  @override
  String get coachManager => 'Coach manager';

  @override
  String get chatRoom => 'กรอบแชท';

  @override
  String get loginToChat => 'ลงชื่อเข้าเพื่อแชท';

  @override
  String get youHaveBeenTimedOut => 'คุณถูกระงับเวลาแชทช่วงหนึ่ง';

  @override
  String get composeMessage => 'เขียนข้อความ';

  @override
  String get subject => 'หัวข้อ';

  @override
  String get send => 'ส่ง';

  @override
  String get incrementInSeconds => 'วินาทีที่บวกเพิ่ม';

  @override
  String get byoyomiInSeconds => 'Byoyomi in seconds';

  @override
  String get numberOfPeriods => 'Number of periods';

  @override
  String get freeOnlineShogi => 'Free Online Shogi';

  @override
  String get exportGames => 'ส่งออกเกม';

  @override
  String get export => 'Export';

  @override
  String get ratingRange => 'ช่วงระดับคะแนน';

  @override
  String get thisAccountViolatedTos => 'This account violated the Lishogi Terms of Service';

  @override
  String get proposeATakeback => 'ขอเดินใหม่';

  @override
  String get takebackPropositionSent => 'การขอเดินใหม่ ถูกส่ง';

  @override
  String get takebackPropositionDeclined => 'การขอเดินใหม่ ถูกปฏิเสธ';

  @override
  String get takebackPropositionAccepted => 'การขอเดินใหม่ ถูกยอมรับ';

  @override
  String get takebackPropositionCanceled => 'การขอเดินใหม่ ถูกยกเลิก';

  @override
  String get yourOpponentProposesATakeback => 'คู่แข่งของคุณขอเดินใหม่';

  @override
  String get bookmarkThisGame => 'หมายเกมนี้ไว้';

  @override
  String get tournament => 'ทัวร์นาเมนต์';

  @override
  String get tournamentLeaderboard => 'Tournament leaderboard';

  @override
  String get tournaments => 'ทัวร์นาเมนต์';

  @override
  String get myTournaments => 'My tournaments';

  @override
  String get tournamentPoints => 'แต้มทัวร์นาเมนต์';

  @override
  String get viewTournament => 'ดูทัวร์นาเมนต์';

  @override
  String get backToTournament => 'กลับสู่ทัวร์นาเมนต์';

  @override
  String get thematic => 'ธีมาติก';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'ระดับคะแนน $param ของคุณเป็นแบบชั่วคราว';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'ระดับคะแนน $param1 ของคุณ ($param2) สูงเกินไป';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'ระดับคะแนน $param1 รายสัปดาห์ของคุณ ($param2) สูงเกินไป';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'ระดับคะแนน $param1 ของคุณ ($param2) ต่ำเกินไป';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return 'ระดับคะแนน ≥ $param1 สำหรับ $param2';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return 'ระดับคะแนน ≤ $param1 สำหรับ $param2';
  }

  @override
  String mustBeInTeam(String param) {
    return 'ต้องอยู่ในทีม $param';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'คุณไม่ได้อยู่ในทีม $param';
  }

  @override
  String get backToGame => 'กลับสู่เกม';

  @override
  String get siteDescription => 'เกมหมากรุกสากลออนไลน์ฟรี เล่นได้ทันทีในรูปลักษณ์ที่สะอาดตา โดยไม่จำเป็นต้องลงทะเบียน, ไม่มีโฆษณา, ไม่ต้องการปลั๊กอิน, เล่นหมากรุกกับคอมพิวเตอร์หรือเพื่อน หรือสุ่มคู่แข่งก็ได้';

  @override
  String get shogiDescription => 'Shogi, also known as \"将棋\" in Japanese, is a two-player strategy board game that has been played in Japan for centuries. It is often referred to as \"Japanese chess\" due to its similarities to the Western game of chess, but has unique features that make it a distinct game in its own right.';

  @override
  String learnShogiHereX(String param) {
    return 'If you are not familiar with the rules of shogi, check out - $param.';
  }

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 ได้เข้าร่วมทีม $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 ได้สร้างทีม $param2';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param ได้เริ่มการสตรีม';
  }

  @override
  String get averageElo => 'ระดับคะแนนเฉลี่ย';

  @override
  String get location => 'ที่ตั้ง';

  @override
  String get filterGames => 'กรองเกม';

  @override
  String get reset => 'คืนค่าเดิม';

  @override
  String get apply => 'ใช้งาน';

  @override
  String get save => 'Save';

  @override
  String get leaderboard => 'กระดานผู้นำ';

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
  String get fromPosition => 'จากตำแหน่ง';

  @override
  String get continueFromHere => 'เล่นต่อจากที่นี่';

  @override
  String get toStudy => 'ทำเป็นกรณีศึกษา';

  @override
  String get importGame => 'นำเข้าเกม';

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
  String get clickOnTheBoardToMakeYourMove => 'คลิกบนกระดานเพื่อเดินหมากของคุณ และพิสูจน์ว่าคุณคือมนุษย์';

  @override
  String get captcha_fail => 'โปรดแก้รหัสปริศนาหมากรุก';

  @override
  String get notACheckmate => 'ไม่ใช่รุกจน';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param to checkmate in one move';
  }

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get reconnecting => 'กำลังเชื่อมต่อใหม่';

  @override
  String get noFriendsOnline => 'No friends online';

  @override
  String get favoriteOpponents => 'คู่แข่งที่ชอบ';

  @override
  String get follow => 'ติดตาม';

  @override
  String get following => 'กำลังติดตาม';

  @override
  String get followingList => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => 'เลิกติดตาม';

  @override
  String get block => 'กีดกัน';

  @override
  String get blocked => 'ถูกกีดกัน';

  @override
  String get unblock => 'เลิกกีดกัน';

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
    return '$param1 ได้เริ่มติดตาม $param2';
  }

  @override
  String get more => 'เพิ่มเติม';

  @override
  String get memberSince => 'สมาชิกตั้งแต่';

  @override
  String lastSeenActive(String param) {
    return 'ลงชื่อเข้าครั้งล่าสุด $param';
  }

  @override
  String get challengeToPlay => 'Challenge to a game';

  @override
  String get viewChallenge => 'View challenge';

  @override
  String get noChallenges => 'No challenges';

  @override
  String get player => 'ผู้เล่น';

  @override
  String get list => 'รายการ';

  @override
  String get graph => 'กราฟ';

  @override
  String get openTournaments => 'ทัวร์นาเมนต์ที่เปิด';

  @override
  String get duration => 'ระยะเวลา';

  @override
  String get winner => 'ผู้ชนะ';

  @override
  String get standing => 'อันดับ';

  @override
  String get createANewTournament => 'สร้างทัวร์นาเมนต์ใหม่';

  @override
  String get tournamentCalendar => 'ปฏิทินทัวร์นาเมนต์';

  @override
  String get conditionOfEntry => 'เงื่อนไขการเข้าร่วม:';

  @override
  String get advancedSettings => 'การตั้งค่าขั้นสูง';

  @override
  String get safeTournamentName => 'เลือกชื่อที่ปลอดภัยสุดสำหรับทัวร์นาเมนต์';

  @override
  String get inappropriateNameWarning => 'อะไรที่ไม่เหมาะสมแม้เพียงเล็กน้อย ก็สามารถทำให้บัญชีของคุณถูกปิดได้';

  @override
  String get emptyTournamentAnimalName => 'Leave empty to name the tournament after a random animal.';

  @override
  String get makePrivateTournament => 'ทำทัวร์นาเมนต์ให้เป็นส่วนตัว และจำกัดการเข้าถึงด้วยรหัสผ่าน';

  @override
  String get join => 'เข้าร่วม';

  @override
  String get askToJoin => 'Ask to join';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get pause => 'พัก';

  @override
  String get denied => 'Denied';

  @override
  String get withdraw => 'ถอนตัว';

  @override
  String get points => 'แต้ม';

  @override
  String get wins => 'ชนะ';

  @override
  String get losses => 'แพ้';

  @override
  String get tournamentPairingsAreNowClosed => 'ตอนนี้การจับคู่ทัวร์นาเมนต์ได้ปิดแล้ว';

  @override
  String standByX(String param) {
    return 'พร้อม $param, กำลังจับคู่ผู้เล่น, เตรียมตัว!';
  }

  @override
  String get waitingForPlayersToPair => 'Waiting for more players to start pairing...';

  @override
  String get youArePlaying => 'คุณกำลังเล่น!';

  @override
  String get winRate => 'อัตราชนะ';

  @override
  String get berserkRate => 'อัตราเบอร์เซิร์ก';

  @override
  String get performance => 'สมรรถนะ';

  @override
  String get tournamentComplete => 'ทัวร์นาเมนต์เสร็จสมบูรณ์';

  @override
  String get movesPlayed => 'การเดินที่ทำ';

  @override
  String xWins(String param) {
    return '$param wins';
  }

  @override
  String get draws => 'เสมอ';

  @override
  String get averageOpponent => 'ค่าเฉลี่ยของคู่แข่ง';

  @override
  String get boardEditor => 'ตัวแก้ไขกระดาน';

  @override
  String get editorDescription => 'Load shogi positions or create your own shogi position on a shogi board editor';

  @override
  String get handicaps => 'Handicaps';

  @override
  String get handicap => 'Handicap';

  @override
  String get startPosition => 'ตำแหน่งเริ่มต้น';

  @override
  String get clearBoard => 'ล้างกระดาน';

  @override
  String fillXHand(String param) {
    return 'Fill hand of $param';
  }

  @override
  String get isPrivate => 'ส่วนตัว';

  @override
  String reportXToModerators(String param) {
    return 'ร้องเรียน $param สู่ผู้ดูแล';
  }

  @override
  String gameCompletionRate(String param) {
    return 'Game completion rate: $param';
  }

  @override
  String get profile => 'ข้อมูลประจำตัว';

  @override
  String get editProfile => 'แก้ไขข้อมูลประจำตัว';

  @override
  String get firstName => 'ชื่อจริง';

  @override
  String get lastName => 'นามสกุล';

  @override
  String get biography => 'ชีวประวัติ';

  @override
  String get country => 'Country';

  @override
  String get socialMediaLinks => 'ลิงก์สื่อโซเชียล';

  @override
  String get watchLishogiTV => 'ดู Lishogi TV';

  @override
  String get watchLishogiTVDescription => 'Sit back, relax, and watch the best Lishogi players compete on Lishogi TV';

  @override
  String get previouslyOnLishogiTV => 'Lishogi TV ก่อนหน้า';

  @override
  String get onlinePlayers => 'ผู้เล่นออนไลน์';

  @override
  String get onlineBots => 'Online bots';

  @override
  String get activePlayers => 'ผู้เล่นที่ขยัน';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'ระวัง, เกมนี้ถูกคิดคะแนนแต่ไม่จับเวลา!';

  @override
  String get goodMove => 'Good move';

  @override
  String get brilliantMove => 'Brilliant move';

  @override
  String get bestMove => 'Best move!';

  @override
  String get success => 'สำเร็จ';

  @override
  String get thankYou => 'ขอบคุณ!';

  @override
  String fromGameLink(String param) {
    return 'From game $param';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'ดำเนินสู่เกมถัดไปอัตโนมัติหลังจากการเดิน';

  @override
  String get autoSwitch => 'สลับอัตโนมัติ';

  @override
  String get puzzles => 'ปริศนา';

  @override
  String get reportPuzzle => 'Report puzzle';

  @override
  String get reportPuzzleReason => 'Why should the puzzle be removed?';

  @override
  String get tournamentWinners => 'ผู้ชนะทัวร์นาเมนต์';

  @override
  String get name => 'ชื่อ';

  @override
  String get description => 'คำอธิบาย';

  @override
  String get no => 'ไม่';

  @override
  String get yes => 'ใช่';

  @override
  String get help => 'ช่วยเหลือ:';

  @override
  String get createANewTopic => 'สร้างหัวข้อใหม่';

  @override
  String get yourTeamBoards => 'Your team boards';

  @override
  String get topics => 'หัวข้อ';

  @override
  String get posts => 'โพสต์';

  @override
  String get lastPost => 'โพสต์ล่าสุด';

  @override
  String get replies => 'ตอบ';

  @override
  String get replyToThisTopic => 'ตอบกลับหัวข้อนี้';

  @override
  String get reply => 'ตอบกลับ';

  @override
  String get message => 'ข้อความ';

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
  String get createTheTopic => 'สร้างหัวข้อ';

  @override
  String get reportAUser => 'ร้องเรียนผู้ใช้';

  @override
  String get user => 'ผู้ใช้';

  @override
  String get reason => 'เหตุผล';

  @override
  String get whatIsIheMatter => 'เกิดอะไรขึ้น?';

  @override
  String get cheat => 'โกง';

  @override
  String get insult => 'ดูหมิ่น';

  @override
  String get troll => 'ป่วน';

  @override
  String get other => 'อื่นๆ';

  @override
  String get reportDescriptionHelp => 'วางลิงค์ที่ไปสู่เกม และอธิบายว่าผู้ใช้นี้มีพฤติกรรมที่ผิดอะไร อย่าบอกเพียงว่า \"พวกเขาโกง\" แต่บอกเราว่าคุณสรุปแบบนี้เพราะอะไร การรายงานของคุณจะเร็วขึ้นถ้าเขียนด้วยภาษาอังกฤษ';

  @override
  String get error_provideOneCheatedGameLink => 'โปรดระบุอย่างน้อยหนึ่งลิงก์ เพื่อเชื่อมโยงไปยังเกมที่มีการโกง';

  @override
  String by(String param) {
    return 'โดย $param';
  }

  @override
  String get thisTopicIsNowClosed => 'หัวข้อนี้ถูกปิดแล้ว';

  @override
  String get notes => 'หมายเหตุ';

  @override
  String get typePrivateNotesHere => 'พิมพ์หมายเหตุส่วนตัวตรงนี้';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Write a private note about this user';

  @override
  String get noNoteYet => 'No note yet';

  @override
  String get invalidUsernameOrPassword => 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get incorrectPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get invalidAuthenticationCode => 'โค้ดยืนยันตัวตนไม่ถูกต้อง';

  @override
  String get emailMeALink => 'ส่งลิงค์ให้ฉันทางอีเมล';

  @override
  String get currentPassword => 'รหัสผ่านปัจจุบัน';

  @override
  String get newPassword => 'รหัสผ่านใหม่';

  @override
  String get newPasswordAgain => 'รหัสผ่านใหม่ (อีกครั้ง)';

  @override
  String get clockInitialTime => 'เวลาเริ่มต้นนาฬิกา';

  @override
  String get clockIncrement => 'การเพิ่มเวลานาฬิกา';

  @override
  String get clockByoyomi => 'Clock byoyomi';

  @override
  String get privacy => 'ความเป็นส่วนตัว';

  @override
  String get letOtherPlayersFollowYou => 'อนุญาตให้ผู้อื่นติดตามคุณได้';

  @override
  String get letOtherPlayersChallengeYou => 'อนุญาตให้ผู้อื่นท้าดวลเกมกับคุณได้';

  @override
  String get letOtherPlayersInviteYouToStudy => 'อนุญาตให้ผู้เล่นคนอื่นเชิญคุณเพื่อศึกษา';

  @override
  String get sound => 'เสียง';

  @override
  String get none => 'ไม่มี';

  @override
  String get fast => 'เร็ว';

  @override
  String get normal => 'ปกติ';

  @override
  String get slow => 'ช้า';

  @override
  String get compact => 'Compact';

  @override
  String get insideTheBoard => 'ด้านในกระดาน';

  @override
  String get outsideTheBoard => 'ด้านนอกกระดาน';

  @override
  String get edgeOfTheBoard => 'Edge of the board';

  @override
  String get onSlowGames => 'ในเกมรูปแบบช้า';

  @override
  String get always => 'เสมอ';

  @override
  String get never => 'ไม่ต้อง';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 แข่งขันใน $param2';
  }

  @override
  String get victory => 'ชัยชนะ';

  @override
  String get youWon => 'You won';

  @override
  String get defeat => 'ปราชัย';

  @override
  String get youLost => 'You lost';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 vs $param2 ใน $param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 vs $param2 ใน $param3';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 vs $param2 ใน $param3';
  }

  @override
  String get timeline => 'ไทม์ไลน์';

  @override
  String get starting => 'กำลังเริ่ม:';

  @override
  String get ending => 'Ending:';

  @override
  String get allInformationIsPublicAndOptional => 'ข้อมูลทั้งหมดเป็นสาธารณะ และไม่บังคับกรอก';

  @override
  String get biographyDescription => 'บอกเกี่ยวกับตัวคุณว่าชอบอะไรในหมากรุก เช่น การเปิดหมาก, เกม, หรือผู้เล่นที่ชอบ ฯลฯ';

  @override
  String get listBlockedPlayers => 'แสดงรายชื่อผู้เล่นที่คุณกีดกันไว้';

  @override
  String get human => 'บุคคล';

  @override
  String get bots => 'Bots';

  @override
  String get computer => 'คอมพิวเตอร์';

  @override
  String get side => 'ฝ่าย';

  @override
  String get clock => 'นาฬิกา';

  @override
  String get opponent => 'คู่แข่ง';

  @override
  String get learnMenu => 'เรียนรู้';

  @override
  String get studyMenu => 'ศึกษา';

  @override
  String get community => 'ชุมชน';

  @override
  String get tools => 'เครื่องมือ';

  @override
  String get increment => 'เพิ่มขึ้น';

  @override
  String get byoyomi => 'Byoyomi';

  @override
  String get periods => 'Periods';

  @override
  String get error_required => 'ช่องนี้จำเป็น';

  @override
  String get error_email => 'ที่อยู่อีเมลนี้ไม่ถูกต้อง';

  @override
  String get error_email_acceptable => 'ที่อยู่อีเมลนี้ไม่ถูกยอมรับ โปรดตรวจสอบซ้ำ และลองอีกครั้ง';

  @override
  String get error_email_unique => 'ที่อยู่อีเมลไม่ถูกต้อง หรือถูกใช้ไปแล้ว';

  @override
  String get error_email_different => 'นี่เป็นที่อยู่อีเมลของคุณอยู่แล้ว';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'ถ้าระดับคะแนน ± $param';
  }

  @override
  String get onlyFriends => 'เฉพาะเพื่อน';

  @override
  String get menu => 'เมนู';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'เวลาที่ใช้เล่น: $param';
  }

  @override
  String get watchGames => 'รับชมเกม';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'เวลาบน TV: $param';
  }

  @override
  String get watch => 'รับชม';

  @override
  String get streamersMenu => 'ผู้สตรีม';

  @override
  String get webmasters => 'เว็บมาสเตอร์';

  @override
  String aboutX(String param) {
    return 'เกี่ยวกับ $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 is a free ($param2), libre, no-ads, open source shogi server.';
  }

  @override
  String get really => 'จริง ๆ';

  @override
  String get contribute => 'เอื้อเฟื้อ';

  @override
  String get termsOfService => 'ข้อกำหนดการใช้';

  @override
  String get sourceCode => 'ซอร์สโค้ด';

  @override
  String get simultaneousExhibitions => 'มหกรรมไซมัลเทเนียส';

  @override
  String xSimul(String param) {
    return '$param simul';
  }

  @override
  String get simulComplete => 'Simul complete';

  @override
  String get backToSimul => 'Back to simul';

  @override
  String get host => 'โฮสต์';

  @override
  String hostColorX(String param) {
    return 'สีโฮสต์: $param';
  }

  @override
  String get createdSimuls => 'ไซมัลที่สร้างใหม่';

  @override
  String get hostANewSimul => 'เป็นโฮสต์ไซมัลใหม่';

  @override
  String get yourPendingSimuls => 'Your pending simuls';

  @override
  String get noSimulFound => 'ไม่พบไซมัล';

  @override
  String get noSimulExplanation => 'ไม่มีมหกรรมไซมัลเทเนียสนี้';

  @override
  String get returnToSimulHomepage => 'กลับสู่หน้าหลักไซมัล';

  @override
  String get aboutSimul => 'ไซมัล หมายถึง ผู้เล่นเดี่ยวเล่นกับผู้เล่นหลายคนในครั้งเดียว';

  @override
  String get aboutSimulImage => 'จาก 50 คู่แข่ง, ฟิสเชอร์ ชนะ 47, เสมอ 2 และ แพ้ 1';

  @override
  String get aboutSimulRealLife => 'ได้ความคิดมาจากการแข่งขันระดับโลกของจริง ในเกมจริงสิ่งนี้หมายถึง โฮสต์ไซมัลจะย้ายจากโต๊ะหนึ่งไปอีกโต๊ะหนึ่ง เพื่อทำการเดินหนึ่งครั้ง';

  @override
  String get aboutSimulRules => 'เมื่อไซมัลเริ่มต้น ผู้เล่นทุกคนจะเล่นเกมกับโฮสต์ผู้ซึ่งจะเล่นเป็นฝ่ายสีขาว ไซมัลจะจบเมื่อทุกเกมจบอย่างสมบูรณ์';

  @override
  String get aboutSimulSettings => 'ไซมัลจะใช้การเล่นแบบธรรมดา  การขอเล่นอีกครั้ง, การเดินใหม่, หรือ \"เพิ่มเวลา\" จะไม่อนุญาตให้ใช้';

  @override
  String get whenCreateSimul => 'เมื่อคุณสร้างไซมัล คุณจะได้เล่นกับหลายผู้เล่นในครั้งเดียว';

  @override
  String get simulVariantsHint => 'ถ้าคุณเลือกหลายตัวแปรกติกา ผู้เล่นแต่ละคนจะเลือกได้ว่าจะเล่นอันไหน';

  @override
  String get simulClockHint => 'การตั้งนาฬิกาฟิสเชอร์ ยิ่งคุณเล่นกับผู้เล่นหลายคน คุณยิ่งต้องการเวลามากขึ้น';

  @override
  String get simulAddExtraTime => 'คุณอาจบวกเวลาพิเศษให้นาฬิกาของคุณ เพื่อช่วยคุณรับมือกับไซมัล';

  @override
  String get simulHostExtraTime => 'เวลานาฬิกาพิเศษโฮสต์';

  @override
  String get numberOfByoyomiPeriods => 'Number of byoyomi periods';

  @override
  String get hostColorForEachGame => 'Host colour for each game';

  @override
  String get onlyMembersOfTeam => 'เฉพาะสมาชิกของทีม';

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
  String get averageCentipawnLoss => 'เบี้ยร้อยละที่เสียโดยเฉลี่ย';

  @override
  String get keyboardShortcuts => 'ปุ่มลัดแป้นพิมพ์';

  @override
  String get keyMoveBackwardOrForward => 'เดินถอยหลัง/ไปหน้า';

  @override
  String get keyGoToStartOrEnd => 'ไปยังตอนเริ่ม/ตอนจบ';

  @override
  String get keyShowOrHideComments => 'แสดง/ซ่อนความคิดเห็น';

  @override
  String get keyEnterOrExitVariation => 'เข้าสู่/ออกจากตัวแปรกติกา';

  @override
  String get newTournament => 'ทัวร์นาเมนต์ใหม่';

  @override
  String get tournamentHomeTitle => 'ทัวร์นาเมนต์หมากรุกซึ่งมีการควบคุมเวลาและตัวแปรกติกาต่างๆ';

  @override
  String get tournamentHomeDescription => 'เล่นทัวร์นาเมนต์หมากรุกได้ทันที! เข้าร่วมทัวร์นาเมนต์ที่กำหนดเวลาไว้อย่างเป็นทางการ หรือสร้างขึ้นด้วยตัวคุณเอง  มีทั้งบุลลิท, บลิทซ์, คลาสสิก, หมากรุก960, ราชันย์แห่งขุนเขา, สามรุก, และตัวเลือกที่มีให้อีกมากมายเพื่อความสนุกที่ไม่รู้จบของหมากรุก';

  @override
  String get tournamentNotFound => 'ไม่พบทัวร์นาเมนต์';

  @override
  String get tournamentDoesNotExist => 'ทัวร์นาเมนต์นี้ไม่มีอยู่';

  @override
  String get tournamentMayHaveBeenCanceled => 'มันอาจถูกยกเลิกไปแล้ว หากผู้เล่นทุกคนออกไปก่อนที่ทัวร์นาเมนต์จะเริ่มต้น';

  @override
  String get returnToTournamentsHomepage => 'กลับสู่หน้าหลักของทัวร์นาเมนต์';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return 'Monthly $param rating distribution';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'ระดับคะแนน $param1 ของคุณคือ $param2';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'คุณทำได้ดีกว่า $param1 ของผู้เล่น $param2';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 เก่งกว่า $param2 ของผู้เล่น $param3 ทั้งหมด';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'คุณยังไม่มีระดับคะแนน $param ที่แท้จริง';
  }

  @override
  String get yourRating => 'ระดับคะแนนของคุณ';

  @override
  String get cumulative => 'สะสม';

  @override
  String get glicko2Rating => 'ระดับคะแนน Glicko-2';

  @override
  String get checkYourEmail => 'ตรวจสอบอีเมลของคุณ';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'เราได้ส่งอีเมลให้คุณแล้ว คลิกลิงค์ในอีเมลนั้นเพื่อให้บัญชีของคุณพร้อมใช้งาน';

  @override
  String get ifYourEmailMatchesWeHaveSentYouALink => 'If your email address matches an eligible account, we\'ve sent you an email with a link.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'ถ้าคุณไม่พบอีเมล ลองตรวจดูในหมวดอื่นๆ เช่น ถังขยะ สแปม โซเชียล หรือโฟลเดอร์อื่นๆ';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'โดยการลงทะเบียน คุณยอมรับที่จะผูกพันธ์ด้วย $param ของเรา';
  }

  @override
  String get networkLagBetweenYouAndLishogi => 'เครือข่ายล่าช้าระหว่างคุณกับ Lishogi';

  @override
  String get timeToProcessAMoveOnLishogiServer => 'เวลาเพื่อทำการเดินหนึ่งครั้งบนเซิร์ฟเวอร์ของ Lishogi';

  @override
  String get downloadImported => 'ดาวน์โหลดสิ่งที่นำเข้า';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'คุณสามารถหมุนเลื่อนเหนือกระดานเพื่อเดินในเกมได้ด้วย';

  @override
  String get analysisShapesHowTo => 'กด shift+คลิก หรือ คลิกขวา เพื่อวาดวงกลมและลูกศรบนกระดาน';

  @override
  String get letOtherPlayersMessageYou => 'อนุญาตให้ผู้อื่นส่งข้อความถึงคุณ';

  @override
  String get shareYourInsightsData => 'แบ่งปันข้อมูลเชิงลึกของคุณ';

  @override
  String get kidMode => 'โหมดเด็ก';

  @override
  String get kidModeExplanation => 'สิ่งนี้เป็นเรื่องเกี่ยวกับความปลอดภัย ในโหมดสำหรับเด็ก การสื่อสารของไซต์ทั้งหมดจะถูกปิด จงใช้งานสิ่งนี้สำหรับเด็กและนักเรียนของคุณ เพื่อปกป้องพวกเขาจากผู้ใช้อินเทอร์เน็ตอื่นๆ';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return 'ในโหมดสำหรับเด็ก โลโก้ Lishogi จะมีไอคอน $param เพื่อให้คุณรู้ว่าเด็กๆของคุณปลอดภัย';
  }

  @override
  String get enableKidMode => 'เปิดใช้งานโหมดสำหรับเด็ก';

  @override
  String get disableKidMode => 'ปิดใช้งานโหมดสำหรับเด็ก';

  @override
  String get security => 'ความปลอดภัย';

  @override
  String alternativelyYouCanX(String param) {
    return 'Alternatively you can $param.';
  }

  @override
  String get revokeAllSessions => 'ยกเลิกวาระทั้งหมด';

  @override
  String get features => 'Features';

  @override
  String get builtForTheLoveOfShogiNotMoney => 'Built for the love of shogi, not money';

  @override
  String get everybodyGetsAllFeaturesForFree => 'ทุกคนจะได้รับคุณลักษณะทั้งหมดฟรี';

  @override
  String get correspondenceShogi => 'Correspondence shogi';

  @override
  String get viewTheSolution => 'ดูเฉลย';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 เป็นโฮสต์ $param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 เข้าร่วม $param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 ชื่นชอบ $param2';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return '$param1 creates study $param2';
  }

  @override
  String get lobby => 'ล็อบบี้';

  @override
  String get presets => 'Presets';

  @override
  String get anonymous => 'นิรนาม';

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String yourScore(String param) {
    return 'สกอร์ของคุณ: $param';
  }

  @override
  String get language => 'ภาษา';

  @override
  String get background => 'พื้นหลัง';

  @override
  String get light => 'สว่าง';

  @override
  String get dark => 'มืด';

  @override
  String get systemBackground => 'System';

  @override
  String get transparent => 'โปร่งใส';

  @override
  String get customTheme => 'Custom theme';

  @override
  String get backgroundImageUrl => 'URL รูปภาพพื้นหลัง:';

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
  String get boardTheme => 'รูปลักษณ์กระดาน';

  @override
  String get pieceSet => 'ชุดหมาก';

  @override
  String get embedInYourWebsite => 'ฝังในเว็บไซต์ของคุณ';

  @override
  String get usernameAlreadyUsed => 'ชื่อผู้ใช้นี้ถูกใช้ไปแล้ว, โปรดตั้งชื่อใหม่';

  @override
  String get usernamePrefixInvalid => 'ชื่อผู้ใช้ต้องขึ้นต้นด้วยตัวอักษร';

  @override
  String get usernameSuffixInvalid => 'ชื่อผู้ใช้ที่ต้องลงท้ายด้วยตัวอักษรหรือตัวเลข';

  @override
  String get usernameCharsInvalid => 'ชื่อผู้ใช้ประกอบด้วยตัวอักษร, ตัวเลข, ขีดล่าง และเครื่องหมายขีด เท่านั้น';

  @override
  String get usernameUnacceptable => 'ไม่ยอมรับชื่อผู้ใช้นี้';

  @override
  String get directlySupportLishogi => 'สนับสนุน Lishogi โดยตรง';

  @override
  String get shogiBasics => 'Shogi basics';

  @override
  String get coaches => 'ผู้ฝึกสอน';

  @override
  String get invalidNotation => 'Invalid notation';

  @override
  String get invalidSfen => 'Invalid SFEN';

  @override
  String error_minLength(String param) {
    return 'ต้องมีความยาวอย่างน้อย $param ตัวอักษร';
  }

  @override
  String error_maxLength(String param) {
    return 'ต้องมีความยาวอย่างมาก $param ตัวอักษร';
  }

  @override
  String error_min(String param) {
    return 'ต้องอย่างน้อย $param';
  }

  @override
  String error_max(String param) {
    return 'ต้องอย่างมาก $param';
  }

  @override
  String get error_unknown => 'ค่าไม่ถูกต้อง';

  @override
  String get custom => 'กำหนด​เอง';

  @override
  String get notifications => 'การแจ้งเตือน';

  @override
  String get challenges => 'Challenges';

  @override
  String perfRatingX(String param) {
    return 'ระดับคะแนน: $param';
  }

  @override
  String get practiceWithComputer => 'ฝึกหัดกับคอมพิวเตอร์';

  @override
  String anotherWasX(String param) {
    return 'อีกที่คือ $param';
  }

  @override
  String bestWasX(String param) {
    return 'ดีที่สุดคือ $param';
  }

  @override
  String get youBrowsedAway => 'คุณได้หลุดออกไป';

  @override
  String get resumePractice => 'ฝึกหัดต่อ';

  @override
  String get theGameIsADraw => 'เกมเสมอกัน';

  @override
  String get computerThinking => 'คอมพิวเตอร์กำลังคิด...';

  @override
  String get seeBestMove => 'ดูการเดินที่ดีที่สุด';

  @override
  String get hideBestMove => 'ซ่อนการเดินที่ดีที่สุด';

  @override
  String get getAHint => 'ขอคำใบ้';

  @override
  String get evaluatingYourMove => 'กำลังประเมินการเดินของคุณ...';

  @override
  String xWinsGame(String param) {
    return '$param wins';
  }

  @override
  String get learnFromYourMistakes => 'เรียนรู้จากความผิดพลาดของคุณ';

  @override
  String get learnFromThisMistake => 'เรียนรู้จากความผิดพลาดนี้';

  @override
  String get skipThisMove => 'ข้ามการเดินนี้';

  @override
  String get next => 'ถัดไป';

  @override
  String get prev => 'Previous';

  @override
  String xWasPlayed(String param) {
    return '$param ถูกเล่น';
  }

  @override
  String findBetterMoveForX(String param) {
    return 'Find a better move for $param';
  }

  @override
  String get resumeLearning => 'เรียนรู้ต่อ';

  @override
  String get youCanDoBetter => 'คุณทำได้ดีกว่านี้';

  @override
  String tryAnotherMoveForX(String param) {
    return 'Try another move for $param';
  }

  @override
  String get solution => 'เฉลย';

  @override
  String get waitingForAnalysis => 'กำลังรอวิเคราะห์';

  @override
  String noMistakesFoundForX(String param) {
    return 'No mistakes found for $param';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return 'Done reviewing $param mistakes';
  }

  @override
  String get doItAgain => 'ทำอีกครั้ง';

  @override
  String reviewXMistakes(String param) {
    return 'Review $param mistakes';
  }

  @override
  String get advantage => 'ความได้เปรียบ';

  @override
  String get registerToSendChallenges => 'Please register to send challenges.';

  @override
  String youCannotChallengeX(String param) {
    return 'You cannot challenge $param.';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param does not accept challenges.';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Your $param1 rating is too far from $param2.';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return 'Cannot challenge due to provisional $param rating.';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param only accepts challenges from friends.';
  }

  @override
  String get conditionalPremoves => 'การเดินล่วงหน้าแบบมีเงื่อนไข';

  @override
  String get addCurrentVariation => 'เพิ่มการแปรผันปัจจุบัน';

  @override
  String get playVariationToCreateConditionalPremoves => 'เล่นหนึ่งการแปรผัน เพื่อสร้างการเดินล่วงหน้าแบบมีเงื่อนไข';

  @override
  String get noConditionalPremoves => 'ไม่มีการเดินล่วงหน้าแบบมีเงื่อนไข';

  @override
  String playX(String param) {
    return 'เล่น $param';
  }

  @override
  String get sorry => 'ขออภัย :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'เราจำเป็นต้องให้คุณรอคอยสักช่วงหนึ่ง';

  @override
  String timeoutExpires(String param) {
    return 'เวลารอคอย สิ้นสุดใน $param';
  }

  @override
  String get why => 'ทำไม?';

  @override
  String get pleasantShogiExperience => 'We aim to provide a pleasant shogi experience for everyone.';

  @override
  String get goodPractice => 'เพื่อให้ได้ผล เราต้องแน่ใจว่าผู้เล่นทุกคนได้ปฏิบัติตามเป็นอย่างดี';

  @override
  String get potentialProblem => 'เมื่อตรวจพบปัญหาที่อาจจะเกิดขึ้น เราจะแสดงข้อความนี้';

  @override
  String get howToAvoidThis => 'จะหลีกเลี่ยงสิ่งนี้อย่างไร?';

  @override
  String get playEveryGame => 'เล่นทุกเกมที่คุณได้เริ่ม';

  @override
  String get tryToWin => 'พยายามเอาชนะ (หรืออย่างน้อยก็เสมอ) ทุกเกมที่คุณเล่น';

  @override
  String get resignLostGames => 'ยอมแพ้ในเกมที่แพ้ (อย่าปล่อยให้นาฬิกาหมดเวลา)';

  @override
  String get temporaryInconvenience => 'เราขออภัยในความไม่สะดวกชั่วคราว';

  @override
  String get wishYouGreatGames => 'และปรารถนาให้คุณมีเกมที่ยอดเยี่ยมบน lishogi.org';

  @override
  String get thankYouForReading => 'ขอบคุณที่อ่าน!';

  @override
  String get lifetimeScore => 'สกอร์ตลอดชีพ';

  @override
  String get currentMatchScore => 'สกอร์เกมปัจจุบัน';

  @override
  String get agreementAssistance => 'ฉันยอมรับว่า จะไม่ใช้ตัวช่วยระหว่างเกมของฉัน (จากคอมพิวเตอร์หมากรุก, หนังสือ, ฐานข้อมูล หรือบุคคลอื่น)';

  @override
  String get agreementNice => 'ฉันยอมรับว่า ฉันจะเคารพผู้เล่นคนอื่นเสมอ';

  @override
  String get agreementAccount => 'I agree that I will not create multiple accounts.';

  @override
  String get agreementPolicy => 'ฉันยอมรับว่า ฉันจะปฏิบัติตามทุกนโยบายของ Lishogi';

  @override
  String agreeWithX(String param) {
    return 'I agree with: $param';
  }

  @override
  String get searchOrStartNewDiscussion => 'ค้นหา หรือเริ่มการสนทนาใหม่';

  @override
  String get edit => 'แก้ไข';

  @override
  String get veryFastShogi => 'Very fast shogi';

  @override
  String get fastShogi => 'Fast shogi';

  @override
  String get puzzleDesc => 'ครูฝึกกลยุทธ์หมากรุก';

  @override
  String get important => 'สำคัญ';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'คำถามของคุณอาจจะมีคำตอบแล้ว$param1';
  }

  @override
  String get inTheFAQ => 'ใน FAQ';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'เพื่อรายงานผู้ใช้ที่ฉ้อโกงหรือพฤติกรรมไม่ดี, $param1';
  }

  @override
  String get useTheReportForm => 'ใช้แบบรายงาน';

  @override
  String toRequestSupport(String param1) {
    return 'เพื่อร้องขอการสนับสนุน, $param1';
  }

  @override
  String get tryTheContactPage => 'ลงใช้หน้าการติดต่อ';

  @override
  String get thisTopicIsArchived => 'หัวข้อนี้ถูกจัดเก็บแล้ว และไม่สามารถตอบกลับได้อีกต่อไป';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'เข้าร่วม $param1, เพื่อโพสต์ในห้องอภิปรายนี้';
  }

  @override
  String teamNamedX(String param1) {
    return 'ทีม $param1';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'คุณยังโพสต์ในห้องอภิปรายไม่ได้ เล่นสักเกมก่อนสิ!';

  @override
  String get subscribe => 'ติดตาม';

  @override
  String get unsubscribe => 'เลิกติดตาม';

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
  String get tournamentIsStarting => 'ทัวร์นาเมนต์กำลังเริ่มต้น';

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
  String get topGames => 'เกมเด่น';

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
      other: 'คู่แข่งของคุณทิ้งเกมไปแล้ว คุณสามารถใช้สิทธิ์ชนะได้ในอีก $count วินาที',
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
      other: '$count ผู้เล่น',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกม',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกมที่หมายไว้',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อันดับถูกอัพเดตทุก $count นาที',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ปริศนา',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกมเล่นกับคุณ',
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
      other: '$count เกมที่คิดคะแนน',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ชนะ $count',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'แพ้ $count',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เสมอ $count',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกมกำลังเล่น',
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
      other: 'ให้ $count วินาที',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แต้มทัวร์นาเมนต์',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count กรณีศึกษา',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count เกมที่คิดคะแนน',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count เกม $param2 ที่คิดคะแนน',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'คุณจำเป็นต้องเล่น $count มากกว่า $param2 เกมที่คิดคะแนน',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกมที่ถูกนำเข้า',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผู้ติดตาม $count',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'กำลังติดตาม $count',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count times',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เกมที่กำลังเล่น',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'สูงสุด: $count ตัวอักษร',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'กีดกันไว้ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count โพสต์อภิปราย',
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
      other: 'รองรับถึง $count ภาษา!',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วินาทีต้องเริ่มเดินตาแรก',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วินาที',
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
      other: 'และบันทึก $count เส้นทางเดินล่วงหน้า',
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
  String get stormMoveToStart => 'เดินหมากเพี่อเริ่มเกม';

  @override
  String get stormPuzzlesSolved => 'ปริศนาที่ถูกแก้แล้ว';

  @override
  String get stormNewDailyHighscore => 'คะแนนสูงสุดประจำวันใหม่!';

  @override
  String get stormNewWeeklyHighscore => 'คะแนนสูงสุดประจำสัปดาห์ใหม่!';

  @override
  String get stormNewMonthlyHighscore => 'คะแนนสูงสุดประจำเดือนใหม่!';

  @override
  String get stormNewAllTimeHighscore => 'คะแนนสูงสุดตลอดเวลาใหม่!';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return 'คะแนนสูงสุดก่อนหน้านี้คือ $param';
  }

  @override
  String get stormPlayAgain => 'เล่นอีกครั้ง';

  @override
  String stormHighscoreX(String param) {
    return 'คะแนนสูงสุด: $param';
  }

  @override
  String get stormScore => 'คะแนน';

  @override
  String get stormMoves => 'จำนวนตาเดิน';

  @override
  String get stormAccuracy => 'ความแม่นยำ';

  @override
  String get stormCombo => 'คอมโบ';

  @override
  String get stormTime => 'เวลา';

  @override
  String get stormTimePerMove => 'เวลาต่อตาเดิน';

  @override
  String get stormHighestSolved => 'ระดับคะแนนสูงสุดของปริศนาที่แก้ได้';

  @override
  String get stormPuzzlesPlayed => 'จำนวนปริศนาที่เล่น';

  @override
  String get stormNewRun => 'เริ่มตาใหม่ (ปุ่มลัด: Space)';

  @override
  String get stormEndRun => 'จบตานี้ (ปุ่มลัด: Enter)';

  @override
  String get stormHighscores => 'คะแนนสูงสุด';

  @override
  String get stormViewBestRuns => 'ดูตาเล่นที่ดีสุด';

  @override
  String get stormBestRunOfDay => 'ตาเล่นที่ดีสุดของวันนี้';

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
  String get studyPrivate => 'ส่วนตัว';

  @override
  String get studyMyStudies => 'กรณีศึกษาของฉัน';

  @override
  String get studyStudiesIContributeTo => 'กรณีศึกษาที่ฉันเอื้อเฟื้อให้';

  @override
  String get studyMyPublicStudies => 'กรณีศึกษาสาธารณะของฉัน';

  @override
  String get studyMyPrivateStudies => 'กรณีศึกษาส่วนตัวของฉัน';

  @override
  String get studyMyFavoriteStudies => 'กรณีศึกษาโปรดของฉัน';

  @override
  String get studyAllStudies => 'กรณีศึกษาทั้งหมด';

  @override
  String studyStudiesCreatedByX(String param) {
    return 'กรณีศึกษาสร้างโดย $param';
  }

  @override
  String studyStudyByX(String param) {
    return 'A shogi study by $param';
  }

  @override
  String get studyNoneYet => 'ยังไม่มี';

  @override
  String get studyHot => 'มาแรง';

  @override
  String get studyDateAddedNewest => 'วันที่เพิ่ม (ใหม่สุด)';

  @override
  String get studyDateAddedOldest => 'วันที่เพิ่ม (เก่าสุด)';

  @override
  String get studyRecentlyUpdated => 'อัพเดตเร็วๆนี้';

  @override
  String get studyMostPopular => 'นิยมที่สุด';

  @override
  String get studyAddNewChapter => 'เพิ่มบทใหม่';

  @override
  String get studyAddMembers => 'เพิ่มสมาชิก';

  @override
  String get studyInviteToTheStudy => 'เชิญเข้าร่วมกรณีศึกษา';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'โปรดเชิญเฉพาะคนที่คุณรู้จักและคนที่ต้องการเข้าร่วมการศึกษานี้จริงๆ';

  @override
  String get studySearchByUsername => 'ค้นหาจากชื่อผู้ใช้';

  @override
  String get studySpectator => 'ผู้ชม';

  @override
  String get studyContributor => 'ผู้ช่วยเอื้อเฟื้อ';

  @override
  String get studyKick => 'เตะ';

  @override
  String get studyLeaveTheStudy => 'ออกจากกรณีศึกษา';

  @override
  String get studyYouAreNowAContributor => 'ตอนนี้คุณเป็นผู้ช่วยเอื้อเฟื้อ';

  @override
  String get studyYouAreNowASpectator => 'ตอนนี้คุณคือผู้ชม';

  @override
  String get studyTags => 'Tags';

  @override
  String get studyLike => 'ชอบ';

  @override
  String get studyNewTag => 'แท็กใหม่';

  @override
  String get studyCommentThisPosition => 'วิจารณ์ตำแหน่งนี้';

  @override
  String get studyCommentThisMove => 'วิจารณ์การเดินนี้';

  @override
  String get studyAnnotateWithGlyphs => 'หมายเหตุด้วยสัญลักษณ์';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'บทสั้นเกินกว่าจะวิเคราะห์ได้';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'เฉพาะผู้ช่วยเอื้อเฟื้อการศึกษาที่สามารถร้องขอการวิเคราะห์ด้วยคอมพิวเตอร์';

  @override
  String get studyGetAFullComputerAnalysis => 'รับการวิเคราะห์ด้วยคอมพิวเตอร์ฝั่งเซิร์ฟเวอร์อย่างสมบูรณ์ของสายหลัก';

  @override
  String get studyMakeSureTheChapterIsComplete => 'โปรดแน่ใจว่าบทนั้นสมบูรณ์แล้ว คุณสามารถร้องขอการวิเคราะห์ได้ครั้งเดียวเท่านั้น';

  @override
  String get studyAnalysisRequestDeclined => 'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'สมาชิก SYNC ทั้งหมดคงอยู่บนตำแหน่งเหมือนเดิม';

  @override
  String get studyShareChanges => 'แชร์การเปลี่ยนแปลงกับผู้ชมและบันทึกลงบนเซิร์ฟเวอร์';

  @override
  String get studyFirst => 'แรก';

  @override
  String get studyPrevious => 'ก่อนหน้า';

  @override
  String get studyNext => 'ถัดไป';

  @override
  String get studyLast => 'สุดท้าย';

  @override
  String get studyShareAndExport => 'แชร์ & ส่งออก';

  @override
  String get studyCloneStudy => 'ทำสำเนา';

  @override
  String get studyChapterKif => 'Chapter KIF';

  @override
  String get studyChapterCsa => 'Chapter CSA';

  @override
  String get studyStudyUrl => 'URL กรณีศึกษา';

  @override
  String get studyCurrentChapterUrl => 'URL บทปัจจุบัน';

  @override
  String get studyCurrentGameUrl => 'Current game URL';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => 'คุณสามารถวางลิงค์นี้ในฟอรั่ม Lishogi หรือบล็อก Lishogi ของคุณเพื่อฝังโค้ด';

  @override
  String get studyStartAtInitialPosition => 'เริ่มที่ตำแหน่งตั้งต้น';

  @override
  String studyStartAtX(String param) {
    return 'เริ่มที่ $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'ฝังในเว็บไซต์ของคุณ';

  @override
  String get studyReadMoreAboutEmbedding => 'อ่านข้อมูลเกี่ยวกับการฝังโค้ดเพิ่มเติม';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'เฉพาะกรณีศึกษาสาธารณะเท่านั้นที่สามารถฝังโค้ดได้!';

  @override
  String get studyOpen => 'เปิด';

  @override
  String get studyStudyNotFound => 'ไม่พบกรณีศึกษา';

  @override
  String get studyEditChapter => 'แก้ไขบท';

  @override
  String get studyNewChapter => 'บทใหม่';

  @override
  String get studyOrientation => 'ทิศทาง';

  @override
  String get studyAnalysisMode => 'โหมดวิเคราะห์';

  @override
  String get studyPinnedChapterComment => 'ความคิดเห็นที่ถูกปักของบท';

  @override
  String get studySaveChapter => 'บันทึกบท';

  @override
  String get studyClearAnnotations => 'ล้างหมายเหตุ';

  @override
  String get studyDeleteChapter => 'ลบบท';

  @override
  String get studyDeleteThisChapter => 'ลบบทหรือไม่? จะคืนกลับมาไม่ได้!';

  @override
  String get studyClearAllCommentsInThisChapter => 'ล้างความคิดเห็น, สัญลักษณ์, และรูปวาดทั้งหมดในบทนี้?';

  @override
  String get studyRightUnderTheBoard => 'ด้านล่างของกระดาน';

  @override
  String get studyNoPinnedComment => 'ไม่มี';

  @override
  String get studyNormalAnalysis => 'การวิเคราะห์ปกติ';

  @override
  String get studyHideNextMoves => 'ซ่อนการเดินถัดไป';

  @override
  String get studyInteractiveLesson => 'บทเรียนเชิงโต้ตอบ';

  @override
  String studyChapterX(String param) {
    return 'บท $param';
  }

  @override
  String get studyEmpty => 'ว่าง';

  @override
  String get studyStartFromInitialPosition => 'เริ่มที่ตำแหน่งตั้งต้น';

  @override
  String get studyEditor => 'ตัวแก้ไข';

  @override
  String get studyStartFromCustomPosition => 'เริ่มที่ตำแหน่งที่กำหนดเอง';

  @override
  String get studyLoadAGameByUrl => 'โหลดเกมโดย URL';

  @override
  String get studyLoadAPositionFromSfen => 'Load a position from SFEN';

  @override
  String get studyAutomatic => 'อัตโนมัติ';

  @override
  String get studyUrlOfTheGame => 'URL ของเกม';

  @override
  String studyLoadAGameFromX(String param1) {
    return 'Load games from $param1';
  }

  @override
  String get studyCreateChapter => 'สร้างบท';

  @override
  String get studyCreateStudy => 'สร้างกรณีศึกษา';

  @override
  String get studyEditStudy => 'แก้ไขกรณีศึกษา';

  @override
  String get studyVisibility => 'การมองเห็นได้';

  @override
  String get studyPublic => 'สาธารณะ';

  @override
  String get studyUnlisted => 'ไม่อยู่ในรายการ';

  @override
  String get studyInviteOnly => 'ถูกเชิญเท่านั้น';

  @override
  String get studyAllowCloning => 'อนุญาตการโคลน';

  @override
  String get studyNobody => 'ไม่มีใคร';

  @override
  String get studyOnlyMe => 'เฉพาะฉัน';

  @override
  String get studyContributors => 'ผู้เอื้อเฟื้อ';

  @override
  String get studyMembers => 'สมาชิก';

  @override
  String get studyEveryone => 'ทุกคน';

  @override
  String get studyEnableSync => 'ใช้งาน sync';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'ใช่: ให้ทุกคนอยู่ตำแหน่งเหมือนเดิม';

  @override
  String get studyNoLetPeopleBrowseFreely => 'ไม่: ให้ผู้คนเรียกดูได้อิสระ';

  @override
  String get studyStart => 'เริ่ม';

  @override
  String get studyClearChat => 'ล้างแชท';

  @override
  String get studyDeleteTheStudyChatHistory => 'ลบประวัติแชทกรณีศึกษาหรือไม่? จะคืนกลับมาไม่ได้!';

  @override
  String get studyDeleteStudy => 'ลบกรณีศึกษา';

  @override
  String get studyDeleteTheEntireStudy => 'Delete the entire study? There is no going back!';

  @override
  String get studyWhereDoYouWantToStudyThat => 'คุณต้องการศึกษาที่ไหน?';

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
      other: '$count บท',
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
      other: '$count สมาชิก',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'การรับรองความถูกต้องแบบสองชั้น';

  @override
  String get tfaAuthenticationCode => 'รหัสรับรองความถูกต้อง';

  @override
  String get tfaOpenAppToViewCode => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';
}
