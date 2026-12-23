// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get mobileAbortTraining => '練習を中止';

  @override
  String get mobileAbout => 'Lishogi 概要';

  @override
  String get mobileAcceptRematch => '再戦を受ける';

  @override
  String get mobileAccount => 'アカウント';

  @override
  String get mobileAccountPreferences => 'アカウント設定';

  @override
  String get mobileAccountPreferencesHelp => 'これらの設定は、あなたの Lishogi アカウントを使用しているすべての端末で有効になります。';

  @override
  String get mobileAddAccount => 'アカウントを追加';

  @override
  String get mobileAddToStudy => '研究に追加';

  @override
  String get mobileAllGames => 'すべて';

  @override
  String get mobileAllowTakebacksAndHints => '待ったとヒントを許可する';

  @override
  String get mobileAmoledBlack => 'AMOLED用ブラック';

  @override
  String get mobileAnalyseImport => '検討盤で開く';

  @override
  String get mobileAppLogs => 'アプリログ';

  @override
  String get mobileAreYouSure => '本当にいいですか？';

  @override
  String get mobileBackgroundImage => '背景画像';

  @override
  String get mobileBlindfold => 'めかくしモード';

  @override
  String get mobileBoardHighlights => '盤面のハイライト（最後の指し手と王手）';

  @override
  String get mobileBoardPositionLandscape => '横向きでの盤の位置';

  @override
  String get mobileBoardReset => '色をデフォルトに戻す';

  @override
  String get mobileBoardSettings => '盤面の設定';

  @override
  String get mobileBotCannotChat => 'ボットとはメッセージのやり取りができません。';

  @override
  String get mobileCalculatingMoves => '手を読んでいます…';

  @override
  String get mobileCanBeDisabledDuringGame => '対局中に盤のメニューから無効にできます';

  @override
  String get mobileCancelRematchOffer => '再対局の提案をキャンセル';

  @override
  String get mobileCancelTakebackOffer => '待ったをキャンセル';

  @override
  String get mobileCannotFilterByUnstableRating => 'あなたのレーティングが不安定なため、レーティングフィルタは使えません。レート戦をプレイすると安定度が上がります。';

  @override
  String get mobileChallengeCreated => '挑戦状を作成しました。対局が始まると通知されます。\nホームタブからアクセスできます。';

  @override
  String get mobileChallengeDeclineCasual => '代わりに非レート戦での挑戦を送ってください。';

  @override
  String get mobileChallengeDeclineGeneric => '現在、挑戦を受け付けていません。';

  @override
  String get mobileChallengeDeclineLater => '今は都合が悪いので、後でもう一度尋ねてください。';

  @override
  String get mobileChallengeDeclineNoBot => 'ボットからの挑戦は受け付けていません。';

  @override
  String get mobileChallengeDeclineOnlyBot => '私はボットからの挑戦しか受け付けません。';

  @override
  String get mobileChallengeDeclineRated => '代わりにレート戦での挑戦を送ってください。';

  @override
  String get mobileChallengeDeclineStandard => '現在、変則将棋での挑戦は受け付けていません。';

  @override
  String get mobileChallengeDeclineTimeControl => '現在、この持時間での挑戦は受け付けていません。';

  @override
  String get mobileChallengeDeclineTooFast => 'この持時間は私には短すぎます。もっと長い持時間で挑戦してください。';

  @override
  String get mobileChallengeDeclineTooSlow => 'この持時間は私には長すぎます。もっと短い持時間で挑戦してください。';

  @override
  String get mobileChallengeDeclineVariant => '今はこの変則将棋で対局するつもりはありません。';

  @override
  String get mobileChallengeFromPosition => 'この局面で挑戦';

  @override
  String mobileChallengeX(String param) {
    return '$param に挑戦';
  }

  @override
  String get mobileChapterMoves => '章の指し手 (USI)';

  @override
  String get mobileChapterName => '章名';

  @override
  String get mobileChooseCustomBackground => 'カスタム背景を選択';

  @override
  String get mobileClearButton => 'クリア';

  @override
  String get mobileClearMoves => '手をクリアする';

  @override
  String get mobileCloseAccountForeverLabel => '永久に閉鎖、つまり再開できなくする';

  @override
  String get mobileCloseAccountForeverWarning => '後でアカウントを再開できないようにします。このボックスにチェックを入れると、要請を受けた管理者でもアカウントを再開できません。';

  @override
  String get mobileCloseYourAccount => 'アカウントを閉鎖';

  @override
  String get mobileCollapseVariations => '変化手順をかくす';

  @override
  String get mobileColorBlue => '青';

  @override
  String get mobileColorGreen => '緑';

  @override
  String get mobileColorRed => '赤';

  @override
  String get mobileColorYellow => '黄';

  @override
  String get mobileComputerAnalysisDisabled => 'コンピュータ解析は不使用です';

  @override
  String get mobileConversationBlocked => 'この会話はブロックされています。';

  @override
  String get mobileCoordinatesFindSquare => 'マスを探す';

  @override
  String get mobileCoordinatesNameSquare => 'マスの名前を入力';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => '30 秒の間にできるだけ多くのマスを正しくクリック！';

  @override
  String get mobileCopied => 'コピーしました。';

  @override
  String get mobileCopyMainLine => '本譜をコピー (USI)';

  @override
  String get mobileCopyToClipboard => 'クリップボードにコピー';

  @override
  String get mobileCopyVariation => '変化をコピー (USI)';

  @override
  String get mobileCorrespondenceClearSavedMove => '保存した手を削除';

  @override
  String get mobileCorrespondenceGameUpdates => '通信将棋の進行状況';

  @override
  String get mobileCustomizeButton => 'カスタマイズ';

  @override
  String get mobileCustomizeHomeTip => 'ヒント：ホーム画面でウィジェットの追加、不要なウィジェットの削除ができます！';

  @override
  String get mobileCustomizeHomeTipDismiss => '使わない';

  @override
  String get mobileDangerZone => '要注意の操作';

  @override
  String get mobileDeclineRematch => '再戦を断る';

  @override
  String get mobileDeleteAccountConfirmText => '私は削除されたアカウントが回復できないことを理解しています';

  @override
  String get mobileDeleteAccountWarning => '「アカウントを削除」すると Lishogi からアカウントが消え、管理者もアカウントを回復できなくなります。';

  @override
  String get mobileDeleteAllLogsConfirmation => 'すべてのログを削除しますか？';

  @override
  String get mobileDeleteConversation => '会話を削除';

  @override
  String get mobileDeleteConversationConfirm => 'この会話を削除してもよろしいですか？';

  @override
  String get mobileDeleteYourAccount => 'アカウントを削除';

  @override
  String get mobileDimBoard => 'ダークモードで盤を暗くする';

  @override
  String mobileDimBoardHint(String param) {
    return '「$param」がオンの間は使えません';
  }

  @override
  String get mobileDisplayModeCompact => 'コンパクト';

  @override
  String get mobileDisplayModeDetailed => '詳細';

  @override
  String get mobileDownloadAnnotated => '解説つきダウンロード';

  @override
  String get mobileDownloadMyGames => '自分の対局をダウンロード';

  @override
  String get mobileDownloadRaw => '棋譜のみダウンロード';

  @override
  String get mobileDoYouAcceptChallenge => '挑戦を受けますか？';

  @override
  String get mobileDrawRate => '引き分け率';

  @override
  String get mobileEnable => '解析する';

  @override
  String get mobileEngineDescription => '将棋をはじめ多くのボードゲームに対応した、無料のオープンソースエンジンです。';

  @override
  String get mobileEngineSettings => 'エンジンの設定';

  @override
  String get mobileEvenGame => '平手';

  @override
  String get mobileFeedbackButton => 'フィードバック';

  @override
  String get mobileFetchPuzzles => 'タップして新しい問題を取得';

  @override
  String get mobileFilters => 'フィルター';

  @override
  String get mobileFlipClock => '時計の上下反転';

  @override
  String get mobileFlipPiecesAfterMove => '1 手ごとに駒と情報を上下反転';

  @override
  String get mobileFollowUs => '最新情報はSNSでお知らせします。';

  @override
  String get mobileGameAsGIF => '対局の GIF';

  @override
  String get mobileGameInformation => '対局情報';

  @override
  String get mobileGetFeedbackOnMoves => '指し手の評価を表示';

  @override
  String mobileGoodDay(String param) {
    return 'こんにちは、$param さん';
  }

  @override
  String get mobileGoodDayWithoutName => 'こんにちは';

  @override
  String mobileGoodEvening(String param) {
    return 'こんばんは、$param さん';
  }

  @override
  String get mobileGoodEveningWithoutName => 'こんばんは';

  @override
  String get mobileGoodMoveButThereIsBetter => 'いい手ですがもっといい手があります';

  @override
  String get mobileGoOnlineForPuzzles => '問題がありません。オンラインに接続すると新しい問題を取得できます。';

  @override
  String get mobileHello => 'ハロー';

  @override
  String get mobileHideEvaluation => '形勢を隠す';

  @override
  String get mobileHomeTab => 'ホーム';

  @override
  String get mobileHttpLogs => 'ネットワークログ';

  @override
  String get mobileInlineNotation => '棋譜を行書き';

  @override
  String get mobileInvalidGame => '局面または棋譜の形式が正しくありません。';

  @override
  String get mobileKidModeIsEnabled => 'キッズモードが有効です。';

  @override
  String get mobileLess => '少なく表示';

  @override
  String get mobileLoadPosition => '局面を読み込む';

  @override
  String get mobileLocalDatabaseSize => 'ローカルデータベース容量';

  @override
  String get mobileManagedAccountCannotBeClosed => 'あなたのアカウントは別の人が管理しており、自分では停止できません。';

  @override
  String get mobileMoveOnRelease => '指を離すと手が確定';

  @override
  String get mobileMoveOnReleaseSubtitle => 'タップして駒を動かすときは、指を離したときに移動先が決まります。指を滑らせて移動先のマスを変更できます。';

  @override
  String get mobileMovesCopied => '指し手をコピーしました。';

  @override
  String get mobileMustBeLoggedIn => 'このページを見るにはログインが必要です。';

  @override
  String get mobileNbOfflinePuzzles => 'オフラインでの問題数';

  @override
  String get mobileNewDirectMessage => '新しいダイレクト メッセージ';

  @override
  String get mobileNewGame => '新しい対局';

  @override
  String get mobileNextChapter => '次の章';

  @override
  String get mobileNextGame => '次の対局へ';

  @override
  String get mobileNextMistake => '次の悪手';

  @override
  String get mobileNoInternet => 'インターネットに接続されていません。';

  @override
  String mobileNoMessagesFromX(String param) {
    return '$paramさんは新しいメッセージを受け付けていません。';
  }

  @override
  String get mobileNoPracticeClock => '練習モードでは持ち時間を使いません。';

  @override
  String get mobileNoPuzzlesToReplay => '解き直す問題はもうありません。';

  @override
  String get mobileNoSearchResults => '検索結果なし';

  @override
  String get mobileNotFollowingAnyUser => '誰もフォローしていません。';

  @override
  String get mobileNothingToSeeHere => '今は何もありません。';

  @override
  String get mobileOkButton => 'OK';

  @override
  String get mobileOngoing => '開催中';

  @override
  String get mobileOnlyExistingConversations => 'すでにある会話のみ';

  @override
  String get mobileOrLetYourOpponentScanQrCode => 'または相手にこの QR コードをスキャンさせてください';

  @override
  String get mobileOverTheBoard => 'オフライン（2人対戦）';

  @override
  String get mobilePasteFromClipboard => 'クリップボードからペースト';

  @override
  String get mobilePasteGameHere => '局面 (SFEN) または指し手 (USI) を貼り付けてください。例：';

  @override
  String get mobilePasteSfenHere => 'SFEN をここに貼り付けてください';

  @override
  String get mobilePerfShortCorrespondence => '通信';

  @override
  String get mobilePerfShortPuzzle => '問題';

  @override
  String get mobilePlayerJoined => '対局に参加中';

  @override
  String get mobilePlayerLeft => '対局から離席中';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return '「$param」を含むプレイヤー';
  }

  @override
  String get mobilePositionLeft => '左';

  @override
  String get mobilePositionRight => '右';

  @override
  String get mobilePracticeMode => '練習モード';

  @override
  String get mobilePracticeSettings => '練習の設定';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'ドラッグ中の駒を拡大';

  @override
  String get mobilePreviousPage => '前';

  @override
  String get mobilePuzzleDownVote => '下げ投票';

  @override
  String get mobilePuzzleHistoryDescription => 'これまでに解いた問題を見直します。';

  @override
  String get mobilePuzzleNoPuzzlesToShow => 'データがありません、まず問題をプレイしてから！';

  @override
  String get mobilePuzzlesTab => '問題';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'このストームを終了しますか？';

  @override
  String get mobilePuzzleStormFilterNothingToShow => '条件に合う問題がありません。フィルターを変更してください';

  @override
  String get mobilePuzzleStormNothingToShow => 'データがありません。まず Tsume Storm をプレイしてください。';

  @override
  String get mobilePuzzleStormSubtitle => '3 分間でできるだけ多くの問題を解いてください。';

  @override
  String get mobilePuzzleThemesSubtitle => '問題のテーマを選びます。';

  @override
  String get mobilePuzzleUpVote => '上げ投票';

  @override
  String get mobileQuickPairing => '自動ペアリング';

  @override
  String get mobileRecentGames => '最近の対局';

  @override
  String get mobileRecentSearches => '最近の検索';

  @override
  String get mobileRemoveBookmark => 'ブックマークから削除';

  @override
  String get mobileReport => '通報';

  @override
  String mobileResignAsX(String param) {
    return '$paramの投了でよろしいですか？';
  }

  @override
  String get mobileResignTheGame => '投了する';

  @override
  String get mobileResult => '結果';

  @override
  String get mobileResume => '再開する';

  @override
  String get mobileSearchTime => '思考時間';

  @override
  String get mobileSearchTimeDescription => '新しい局面を読む時間を設定';

  @override
  String get mobileSelectAStudy => '研究を選択';

  @override
  String get mobileServerAnalysis => 'サーバ解析';

  @override
  String get mobileServerDown => 'Lishogiは現在停止しています。まもなく復旧する見込みです。しばらくお待ちください。';

  @override
  String get mobileServerMaintenance => 'Lishogiは定期メンテナンス中です。まもなく再開する予定です。';

  @override
  String get mobileSessionExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get mobileSettingsClockPosition => '時計の位置';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'プリセット';

  @override
  String get mobileSettingsDraggedPieceTarget => 'ドラッグ移動時の駒の照準';

  @override
  String get mobileSettingsDraggedTargetCircle => '円形';

  @override
  String get mobileSettingsDraggedTargetSquare => '四角形';

  @override
  String get mobileSettingsDrawnShapeColor => '描画形状の色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '二本の指を使って手描きした形がこの色になります。';

  @override
  String get mobileSettingsHomeWidgets => 'ホーム画面のウィジェット';

  @override
  String get mobileSettingsImmersiveMode => '没入モード';

  @override
  String get mobileSettingsImmersiveModeSubtitle => '対局中にシステムの UI を非表示にします。画面端のナビゲーションなどがじゃまだと思う場合に使ってください。対局と問題の画面に適用されます。';

  @override
  String get mobileSettingsPickAnImage => '画像を選択';

  @override
  String get mobileSettingsPickAnImageBlur => '画像をぼかす';

  @override
  String get mobileSettingsPickAnImageHelp => '選んだ背景はダークモードでのみ有効になります。暗い画像を選ぶことをおすすめします。';

  @override
  String get mobileSettingsPickAnImageHideBoard => '盤面を隠す';

  @override
  String get mobileSettingsPickAnImageShowBoard => '盤面を表示する';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'スワイプして他の背景を表示';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'タップとドラッグの両方';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '2つのマスをタップ';

  @override
  String get mobileSettingsPreferencesSaved => '設定はあなたの Lishogi アカウントに保存されました。すべてのデバイスで有効になります。';

  @override
  String get mobileSettingsShapeDrawing => '図形の描画';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '2本の指を使って図形を描くことができます。まず、片方の指で何も無いマスに触れ続けます。その状態で、もう一方の指で盤面をドラッグすると図形を描けます。';

  @override
  String get mobileSettingsShowBorder => '盤面のフチの表示';

  @override
  String get mobileSettingsTouchFeedback => '触覚フィードバック';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '有効にすると、駒を動かしたり取ったりしたときに端末が少し震えます。';

  @override
  String get mobileShare => '共有';

  @override
  String get mobileShareChallengeUrl => '挑戦の URL を共有';

  @override
  String get mobileShareGameURL => '対局の URL を共有';

  @override
  String get mobileShareMoves => '指し手を共有 (USI)';

  @override
  String get mobileSharePositionAsSfen => '局面を SFEN で共有';

  @override
  String get mobileSharePuzzle => 'この問題を共有する';

  @override
  String get mobileShogiEngine => '将棋エンジン';

  @override
  String get mobileShowComments => 'コメントを表示';

  @override
  String get mobileShowEngineLines => 'エンジンの手順を表示';

  @override
  String get mobileShowEvaluationGauge => '評価値ゲージを表示';

  @override
  String get mobileShowPassword => 'パスワードを表示';

  @override
  String get mobileShowPieces => '駒を表示';

  @override
  String get mobileShowResult => '結果を表示';

  @override
  String get mobileShowVariationArrows => '変化手順の矢印を表示';

  @override
  String get mobileSmallBoard => '小さい盤';

  @override
  String get mobileSomethingWentWrong => '問題が発生しました。';

  @override
  String get mobileSortFriends => '友達をソート';

  @override
  String mobileSpectatorsX(String param) {
    return '観戦者（$param）';
  }

  @override
  String get mobileStartingIn => '開始まで';

  @override
  String get mobileStopShowingThreat => '狙いの表示をやめる';

  @override
  String get mobileStormBonusAfter => '以降は10手ごとに+10秒';

  @override
  String mobileStormBonusItem(String param1, String param2) {
    return '$param1手：+$param2秒';
  }

  @override
  String get mobileStormBonusTitle => 'ボーナスの値：';

  @override
  String get mobileStormComboBar => 'コンボバー';

  @override
  String get mobileStormComboRule => '正解の一手ごとにコンボバーが溜まります。満タンになると時間のボーナスがもらえ、次のボーナスの値も増えます。';

  @override
  String get mobileStormGoal => '1問解くごとに1点です。時間切れになるまでに、できるだけ多くの点を取りましょう。';

  @override
  String get mobileStormThisMonth => '今月';

  @override
  String get mobileStormThisWeek => '今週';

  @override
  String get mobileStormWrongMove => '間違えるとコンボバーが空になり、10秒失います。';

  @override
  String get mobileStudiesOffline => 'オフラインでは研究を利用できません。';

  @override
  String get mobileStudyYouCompletedThisLesson => 'おめでとう ！　このレッスンを修了しました。';

  @override
  String get mobileSwitchAccount => 'アカウントを切り替え';

  @override
  String get mobileSystemColors => 'OS と同じ色設定';

  @override
  String get mobileTakeback => '待った';

  @override
  String get mobileTeamStandings => 'チーム順位';

  @override
  String get mobileTheme => 'テーマ';

  @override
  String get mobileThreads => 'スレッド数';

  @override
  String get mobileThreadsDescription => 'スレッド数が多いと解析精度が上がりますがバッテリー消費も増えます';

  @override
  String get mobileTimeagoRightNow => 'たった今';

  @override
  String get mobileToggleGlyphAnnotations => '記号での注釈を切り替え';

  @override
  String get mobileTooManyLoginAttempts => '試行回数が多すぎます。また後でどうぞ。';

  @override
  String get mobileTournamentCompleted => '終了';

  @override
  String get mobileTournamentFAQ => 'アリーナ・トーナメントFAQ';

  @override
  String get mobileTournamentJumpToMyPage => '自分のページに飛ぶ';

  @override
  String get mobileUnlike => 'いいねを取り消す';

  @override
  String get mobileUnsavedChanges => '変更は保存されません。';

  @override
  String mobileUnsupportedVariant(String param) {
    return '$param はこのバージョンでは対応していません。';
  }

  @override
  String get mobileVariantNotSupported => 'この変則将棋にはまだ対応していません。';

  @override
  String get mobileViewGame => '元の対局を見る';

  @override
  String get mobileViewLicenses => 'ライセンスを表示';

  @override
  String get mobileWaitingForOpponentToJoin => '対戦相手の参加を待っています…';

  @override
  String get mobileWatchTab => '見る';

  @override
  String get mobileWereSorryToSeeYouGo => 'とても残念です。';

  @override
  String mobileWouldYouLikeToXInstead(String param) {
    return '代わりに $param しますか？';
  }

  @override
  String get mobileYouCannotChallengeYourself => '自分には挑戦できません';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人の友達が接続中',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 問をプレイ',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 問に再挑戦',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か月後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 週後',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り $count 分',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か月前',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 週前',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => '活動';

  @override
  String get activityHostedALiveStream => '主催したライブ配信';

  @override
  String get activitySignedUp => 'Lishogi.org に登録';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 として lishogi.org を $count か月間支援',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 問の次の一手に解答',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局の $param2 をプレイ',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のメッセージを $param2 に投稿',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 手をプレイ',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '（通信戦 $count 局で）',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局の通信戦を完了',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人をフォロー開始',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人の新規フォロワーを獲得',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回の多面指しを主催',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回の多面指しに参加',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の研究を作成',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回のトーナメントに参加',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param1 位（上位 $param2 %）（$param4 $count 局で）',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count チームに参加',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'アリーナ';

  @override
  String get arenaIsItRated => 'レート戦ですか？';

  @override
  String get arenaIsRated => 'このトーナメントはレート戦で、レーティングが変動します。';

  @override
  String get arenaIsNotRated => 'このトーナメントはレート戦ではなく、レーティングは変動しません。';

  @override
  String get arenaSomeRated => '一部のトーナメントはレート戦で、レーティングが変動します。';

  @override
  String get arenaHowAreScoresCalculated => 'スコアの計算方法は？';

  @override
  String get arenaHowAreScoresCalculatedAnswer => '基本は勝ちが 2 点、引き分けが 1 点、負けが 0 点です。\n2 連勝すると次の対局から「2 倍ボーナス」となり、炎のアイコンが表示されます。\n連勝後の対局は、連勝が途切れるまで基本の点が 2 倍になります。つまり勝ちが 4 点、引き分けが 2 点です。\nたとえば 2 連勝の後引き分けなら合計は 2 + 2 + (2 x 1) = 6 点になります。';

  @override
  String get arenaBerserk => 'バーサーク（Berserk）';

  @override
  String get arenaBerserkAnswer => '対局開始時に時計の横の「バーサーク (berserk) 」ボタンをクリックすると、持ち時間が半分に減る代わりに勝った時に 1 点のボーナス点がもらえます。\n追加秒のある場合は追加秒もなくなります（ただし 1+2 は例外で 1+0 になります）。\n持時間が「0分+追加秒」の場合（0+1、0+2）はバーサークできません。\nバーサーク勝ちのボーナス点を得るには少なくとも 7 手指す必要があります。';

  @override
  String get arenaHowIsTheWinnerDecided => '優勝者の決め方は？';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'トーナメントの予定終了時刻の時点でもっともポイント数の多いプレイヤーが優勝です。\n複数のプレイヤーが同じポイントの場合、トーナメントの成績はタイブレークになります。';

  @override
  String get arenaHowDoesPairingWork => '対局の組み合わせはどう決まりますか？';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'トーナメントの最初はレーティングによって組み合わせが決まります。対局が終わったらすぐにトーナメント・ロビーに戻ってください。間もなく順位の近い相手と対局の組み合わせが決まります。これにより待ち時間は最小限に抑えられますが、他の全ての参加者と対局するわけではありません。\n早く指してロビーに戻れば、それだけ対局数が増えてポイントも増えるでしょう。';

  @override
  String get arenaHowDoesItEnd => '終了のしかたは？';

  @override
  String get arenaHowDoesItEndAnswer => 'トーナメントには時間制限があります。残り時間がゼロになるとその時点で順位が確定し、優勝者が発表されます。この時に進行中の対局は完了する必要がありますが、トーナメントの結果には算入しません。';

  @override
  String get arenaOtherRules => 'その他の重要なルール';

  @override
  String get arenaThereIsACountdown => '初手にはカウントダウン・タイマーがあります。制限時間内に初手を指さないと不戦敗になります。';

  @override
  String get arenaThisIsPrivate => 'これはプライベートのトーナメントです';

  @override
  String arenaShareUrl(String param) {
    return '誰もが参加できるようにこの URL を共有しましょう: $param';
  }

  @override
  String arenaDrawStreak(String param) {
    return '連続引き分け：引き分けが連続した場合、手数が $param 手を超えた対局しかポイントが得られません（最初の引き分けは手数を問わない）。連続引き分けが途切れるのは勝った時だけで、負けや引き分けでは途切れたことになりません。';
  }

  @override
  String get arenaNoBerserkAllowed => 'バーサークなし';

  @override
  String get arenaNoArenaStreaks => 'アリーナ連勝記録を表示しない';

  @override
  String get arenaAveragePerformance => '平均パフォーマンス';

  @override
  String get arenaAverageScore => '平均スコア';

  @override
  String get arenaHowManyPlayersCanJoin => '参加可能な人数は？';

  @override
  String arenaHowManyPlayersCanJoinAnswerDefault(String param) {
    return 'この形式の大会は、通常 $param 人まで参加できます。';
  }

  @override
  String arenaHowManyPlayersCanJoinAnswer(String param) {
    return 'この大会には $param 人が参加可能です。';
  }

  @override
  String get arenaHowManyPlayersCanJoinDenied => '大会開始後に除外されたプレイヤーも、参加可能人数の合計にカウントされます。';

  @override
  String get arenaDefender => '防衛者';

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
      other: '$count 手以内の引き分けでは双方ともポイントが得られません。',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count チームを表示',
    );
    return '$_temp0';
  }

  @override
  String get coachAlphabetical => 'Alphabetical';

  @override
  String get contactContact => '連絡先';

  @override
  String get contactContactLishogi => 'Lishogi へ連絡する';

  @override
  String get coordinatesCoordinates => '符号';

  @override
  String get coordinatesCoordinateTraining => '符号トレーニング';

  @override
  String coordinatesAverageScoreAsXY(String param1, String param2) {
    return '$param1での平均スコア: $param2';
  }

  @override
  String get coordinatesKnowingTheShogiBoard => '将棋盤の符号を知ることは、とても重要なスキルです。';

  @override
  String get coordinatesMostShogiCourses => 'すべての将棋講座、問題では、何らかの表記法が用いられています。日本式と西洋式のいずれかを選ぶことができます。';

  @override
  String get coordinatesTalkToYourShogiFriends => 'また将棋の友人と話をするのも簡単になります。双方がいわば「将棋語」を理解しているからです。';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => '符号を素早く把握できれば、より効果的に対局を検討できます。';

  @override
  String get coordinatesASquareNameAppears => '盤上にマスの名前が表示されるので、そのマスをクリックしてください。30 秒間でできるだけ正しく多くのマスをクリックしてください！';

  @override
  String get coordinatesStartTraining => 'トレーニングを開始';

  @override
  String get learnLearnShogi => '将棋を学ぶ';

  @override
  String get learnByPlaying => '遊びながら！';

  @override
  String learnProgressX(String param) {
    return '進捗: $param';
  }

  @override
  String get learnResetMyProgress => '学習履歴をリセット';

  @override
  String get learnYouWillLoseAllYourProgress => 'すべての学習履歴がリセットされます！';

  @override
  String get learnPlay => 'ここ！';

  @override
  String get learnShogiPieces => '将棋の駒';

  @override
  String get learnTheIntroduction => 'はじめに';

  @override
  String get learnIntroBasics => '基本を学びましょう';

  @override
  String get learnIntroIntro => 'あなたの旅はここから始まります。';

  @override
  String get learnClickHereAfterYouveChosen => '好きな駒デザインを選択したら、ここをクリックしてください。';

  @override
  String get learnChoosePieceDesign => '駒の区別がつくことが大切なので、自分が気に入った駒のデザインを選択しましょう。そのために右上にある歯車かユーザ名をクリックし、そこから「駒のデザイン」をクリックします。';

  @override
  String get learnPromotionZone => 'いくつかの駒は相手の陣地 3 列内に入り、または出たときに、成ることを選択して強くすることができます。';

  @override
  String get learnSenteGoesFirst => '将棋では最初に指す人を先手と呼び、次に指す人を後手と呼びます。先手は黒で、後手は白で表されることがあります。続けるには先手として好きな手を指してください。';

  @override
  String get learnIntroCompleteTwo => '基本を学習しました！それぞれの駒の動かし方を学びましょう。';

  @override
  String get learnTheRook => '飛車';

  @override
  String get learnItMovesInStraightLines => 'タテヨコに動く';

  @override
  String get learnRookIntro => '飛車は強力な駒です。用意はいいですか？';

  @override
  String get learnRookGoal => '飛車をクリックして星印まで動かしましょう！';

  @override
  String get learnGrabAllTheStarsRemember => 'すべての星をつかんでください！盤の外を見ることも忘れないように。';

  @override
  String get learnRookPromotion => '飛車は強力な竜に成ることができます。相手の陣地から出るときも駒が成れることを忘れないでください。';

  @override
  String get learnRookSummary => '飛車は、上下、左右ならどこまでも動くことができます。';

  @override
  String get learnDragonSummaryTwo => '竜は成っていない飛車と同じように動けるだけでなく、どの斜め方向にも1マス移動できるので、とても強力になります。';

  @override
  String get learnGrabAllTheStars => '星印を全部集めて！';

  @override
  String get learnTheFewerMoves => '手数が少ないほど高ポイントです！';

  @override
  String get learnRookComplete => 'おめでとうございます！飛車の動きをマスターしました。';

  @override
  String get learnTheBishop => '角行';

  @override
  String get learnItMovesDiagonally => 'ナナメに動く';

  @override
  String get learnBishopIntro => '次は角行の動き方です！';

  @override
  String get learnEhThereIsNoPiece => 'あれ？盤面に駒がありませんが、その外を見てください。角だ！このマスはあなたが取った駒が行きます。その駒を盤面に戻すことができます。いつものように、星をつかまえましょう。';

  @override
  String get learnBishopPromotion => '角行が成ると、馬と呼ばれるより強い駒に変化します。';

  @override
  String get learnBishopSummary => '角行はどの斜め方向にも動きます。';

  @override
  String get learnHorseSummary => '馬は斜めにも動きますが、上下、左右に1マス進むこともできます';

  @override
  String get learnBishopComplete => 'おめでとう！角行を使えるようになりました。';

  @override
  String get learnTheKing => '王将/玉将';

  @override
  String get learnTheMostImportantPiece => '一番大事な駒';

  @override
  String get learnKingIntro => 'あなたは王将/玉将です。王将/玉将がやられると対局は負けです。';

  @override
  String get learnTheKingIsSlow => '王将/玉将の動きは少しゆっくりです。';

  @override
  String get learnKingSummary => '王将・玉将はどの方向にも動けますが、1マス分しか移動できません。';

  @override
  String get learnKingComplete => '王将/玉将の動きも覚えましたね！';

  @override
  String get learnTheKnight => '桂馬';

  @override
  String get learnItMovesInAnLShape => 'L 字型に動きますが、前方のみです！';

  @override
  String get learnKnightIntro => 'ここでもう1つの課題があります。桂馬は......扱いにくい駒です。';

  @override
  String get learnKnightsHaveAFancyWay => '桂馬は面白い動きで盤上を跳ね回ります！';

  @override
  String get learnKnightSummary => '桂馬は前方に L 字型にジャンプすることができますが、前方に 2 マス、横に 1 マスしかジャンプできません。桂馬の動きは他の駒に制限されず、飛び越えることができます。';

  @override
  String get learnPknightSummary => '成桂の動きは桂馬とは全く異なります。しかし、金将と同じ動きをするのが分かると思いますので、そちらをしっかりと確認してください。';

  @override
  String get learnKnightPromotion => '桂馬は成ることもできます。その後、動きが大きく変化するので注意してください。';

  @override
  String get learnKnightComplete => 'おめでとうございます！桂馬もマスターしました。';

  @override
  String get learnThePawn => '歩兵';

  @override
  String get learnItMovesForwardOnly => '前に進め！';

  @override
  String get learnPawnIntro => '歩兵は弱い駒ですが大きな可能性を秘めています。';

  @override
  String get learnPawnsMoveOneSquareOnly => '歩兵は目の前のマスに動くことができ、同じ動きで相手の駒を取ります。';

  @override
  String get learnPawnPromotion => '歩兵も成ることができ、動きは金将と同じです。';

  @override
  String get learnPawnComplete => 'おめでとう！歩兵の動きも覚えたでしょう。';

  @override
  String get learnPawnSummary => '歩兵は理解するにはむしろ分かりやすい駒です。';

  @override
  String get learnTokinSummary => 'このパターンは今やもう慣れているはずです。';

  @override
  String get learnTheLance => '香車';

  @override
  String get learnItMovesStraightForward => '前に進むことしかできません';

  @override
  String get learnLanceIntro => '賢く使ってください。';

  @override
  String get learnLancesAreStraighforward => '動けるだけ好きに前へ動くだけです。簡単なはずです。';

  @override
  String get learnLancePromotion => '香車が成った後、異なる動きをします。しかし、どこかで既に見たことがあります。金将と同じです。';

  @override
  String get learnLanceSummary => '前に進む、本当に簡単です。';

  @override
  String get learnPlanceSummaryTwo => '成香は金と同じように動きます。';

  @override
  String get learnLanceComplete => 'よくやった！';

  @override
  String get learnTheGold => '金将';

  @override
  String get learnItMovesInAnyDirectionExceptDiagonallyBack => 'ナナメ後ろ以外に動く';

  @override
  String get learnGoldIntro => '金将の動きは最初は覚えるのが少し難しいかもしれませんが、きっとできるようになります。';

  @override
  String get learnGoldDoesntPromote => '金将は王将/玉将と共に成ることができない唯一の駒です。';

  @override
  String get learnGoldSummary => 'これらの動きを覚えておいてください。多くの駒は、成った後に同じ動きをします。';

  @override
  String get learnGoldComplete => 'おめでとうございます！よくできました。';

  @override
  String get learnTheSilver => '銀将';

  @override
  String get learnItMovesEitherForwardOrDiagonallyBack => '前とナナメ前後に動く';

  @override
  String get learnSilverIntro => 'もう一つ通常と異なる動きの駒がありますけれど、これが最後です。約束します！';

  @override
  String get learnSilverPromotion => '銀将が成るとき、動きは金将と同じです。';

  @override
  String get learnSilverSummary => 'これらの動きは、ある程度の練習をすれば必ず覚えられるはずです。';

  @override
  String get learnPsilverSummary => '金将と同じように、よく見かけるようになります。';

  @override
  String get learnSilverComplete => 'おめでとうございます！いい調子です。';

  @override
  String get learnFundamentals => '基本';

  @override
  String get learnCapture => 'つかまえる';

  @override
  String get learnTakeTheEnemyPieces => '相手の駒を取る';

  @override
  String get learnCaptureIntro => '守られていない相手の駒を見つけて、取ってください！';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => '相手の駒を取りましょう！\nそして自分の駒を取られないようにしましょう。';

  @override
  String get learnCaptureComplete => 'おめでとうございます！どうやって将棋で相手の駒を取るかを覚えました！';

  @override
  String get learnPieceDrops => '駒を打つ';

  @override
  String get learnReuseCapturedPieces => '取った駒を使いましょう！';

  @override
  String get learnDropIntro => 'もう一度、自分の駒を取られずに相手のすべての駒を取りましょう！';

  @override
  String get learnCapturedPiecesCanBeDropped => '取った駒は自分の手番に盤面へ打って戻すことができます！';

  @override
  String get learnDropLimitations => '他の駒がいるところや合法手のないマスに駒を打つことはできません。成れる場所に駒を打っても成ることはできません。\n相手の駒を取りましょう！';

  @override
  String get learnYouCannotHaveTwoUnpromotedPawns => '同じ縦の列にまだ成っていない歩兵を2枚置いてはいけません。「二歩」という反則です。';

  @override
  String get learnProtection => '守り';

  @override
  String get learnKeepYourPiecesSafe => '自分の駒を安全に';

  @override
  String get learnProtectionIntro => '相手に攻撃されている自分の駒を見つけ、守ってください！';

  @override
  String get learnProtectionComplete => 'おめでとうございます！駒を取られないことは取るのと同じ価値があります！';

  @override
  String get learnEscape => '攻撃を受けている！\n駒を逃がして！';

  @override
  String get learnNoEscape => '逃げ道はない、\nでも守ることができる！';

  @override
  String get learnMakeSureAllSafe => 'すべての駒が安全であることを確認しましょう！';

  @override
  String get learnDontForgetYouCanDropToDefend => '守りのために駒を打つことができることを忘れないでください！';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'どの駒もただで\n取られないように！';

  @override
  String get learnCheckInOne => '1 手で王手';

  @override
  String get learnAttackTheOpponentsKing => '相手の王将/玉将を攻撃する';

  @override
  String get learnCheckInOneIntro => '王手するには相手の王将/玉将を攻撃します。相手は防ぐしかありません。';

  @override
  String get learnCheckInOneGoal => '1 手で相手の王将/玉将を\n狙ってください！';

  @override
  String get learnCheckInOneComplete => 'おめでとうございます！相手の王将/玉将を王手して、防ぐ手を指させました！';

  @override
  String get learnOutOfCheck => '王手を防ぐ';

  @override
  String get learnDefendYourKing => '王将/玉将を守る';

  @override
  String get learnOutOfCheckIntro => '王手されました！逃げるか合駒で防がなければなりません。';

  @override
  String get learnIfYourKingIsAttacked => '王手がかけられた場合、次の手では必ず王手から逃れなければなりません。';

  @override
  String get learnEscapeWithTheKing => '王将/玉将を逃がして！';

  @override
  String get learnTheKingCannotEscapeButBlock => '駒の利きを他の駒でブロックすることを「合駒」といいます。\n逃げ道がない場合は、合駒を使って王手から逃れましょう！';

  @override
  String get learnYouCanGetOutOfCheckByTaking => '相手の駒を取ることでも王手から逃れることができます。';

  @override
  String get learnGetOutOfCheck => '王手から抜け出してください！';

  @override
  String get learnWatchOutForYourOpponentsReply => '相手の応手に気を付けてください！';

  @override
  String get learnOutOfCheckComplete => 'おめでとうございます！王将/玉将を取られたらおしまいなので、王手が来たら必ず防ぐこと！';

  @override
  String get learnMateInOne => '1 手で詰み';

  @override
  String get learnDefeatTheOpponentsKing => '相手の王将/玉将を詰ませる';

  @override
  String get learnMateInOneIntro => '相手が王手を防げなくなれば、あなたの勝ちです。';

  @override
  String get learnToWinInShogi => '将棋で勝つには、相手が守れないように相手の王将を攻撃してください。これはメイト、または詰みと呼ばれます。';

  @override
  String get learnDropsCommonDeliverMate => '持ち駒を打つことは相手を詰ませるための非常に一般的な方法です。';

  @override
  String get learnAttackYourOpponentsKing => '防げないような\n王手をかけて！';

  @override
  String get learnChooseYourPieceCarefully => '注意して駒を選びましょう！';

  @override
  String get learnMateWithADroppedPawnIs => '持ち駒の歩兵を打って相手を詰ませるのは「打ち歩詰め」という反則です。実際の対局でやってしまうと負けになってしまいます。';

  @override
  String get learnMateWithAPushedPawnIs => '盤上の歩兵を動かして相手を詰ませる「突き歩詰め」は反則になりません。';

  @override
  String get learnMateInOneComplete => 'おめでとうございます！これが将棋で勝つ方法です！';

  @override
  String get learnIntermediate => '中級';

  @override
  String get learnBoardSetup => '盤と駒の用意';

  @override
  String get learnHowTheGameStarts => '対局の始め方';

  @override
  String get learnBoardSetupIntro => '両軍が向かい合い、戦いに備えます。';

  @override
  String get learnThisIsTheInitialPosition => 'これが将棋の初期盤面です。\n続けるには好きな次の手をどうぞ。';

  @override
  String get learnFirstPlaceTheKing => '対局前に駒を並べる伝統的な方法として、「大橋流」と「伊藤流」の2つがあります。今回はプロが最もよく使う「大橋流」をやってみましょう。まずは王将/玉将を一番下の段の真ん中のマスに置きましょう。';

  @override
  String get learnDropAGold => '金将を王将/玉将の左に置きましょう。そうしたら、右にも置きましょう。';

  @override
  String get learnThenPlaceASilver => '今度は左側の金将の横に銀将を置き、右側の金将の横に銀将を置きましょう。';

  @override
  String get learnDropTheKnights => 'さっきと同じように桂馬も置きましょう。ここまでは「大橋流」も「伊藤流」も同じです。';

  @override
  String get learnDropTheLances => '同じように香車も置きましょう。おや？相手は先に左側の歩兵から並べるみたいですね。これが伊藤流です。';

  @override
  String get learnPlaceTheBishopThenRook => '角行を左側の桂馬の上に置き、飛車を右側の桂馬の上に置きましょう。もちろん、実際の対局では、相手のペースに合わせて駒を置く必要はなく、自分のペースで置いて構いません。';

  @override
  String get learnPlaceThePawns => '最後に、下から3段目に、一番下の段と同じように歩兵を置いていきます。丸の位置に歩兵を置きましょう。';

  @override
  String get learnPushingThe3rdPawn => '左から3番目の歩兵を進めて角行の道を開けてあげるのが最も一般的な初手とされています。やってみましょう。';

  @override
  String get learnBoardSetupComplete => 'おめでとう！駒の並べ方を覚えました！';

  @override
  String get learnRepetition => '千日手';

  @override
  String get learnFourfoldRepetitionIsADrawExcept => '同じ盤面が4回現れたら引き分け。ただし…';

  @override
  String get learnRepetitionIntro => '千日手になると引き分けです。ただし連続王手の千日手は反則で、仕掛けた側の負けになります。';

  @override
  String get learnIfTheSamePositionOccurs => '将棋で全く同じ配置の盤面が4回現れた場合、引き分けとなります。この状況を「千日手」といいます。唯一の合法手を指しましょう。';

  @override
  String get learnPerpetualCheckIsALoss => 'しかし、「連続王手の千日手」は、王手を仕掛けた方の負けになります。どうやら相手はそのことを知らないようです。唯一の合法手を指しましょう。';

  @override
  String get learnBoardFlippedFindBestMove => '今度は立場が逆転しました。最善手はどれでしょう？';

  @override
  String get learnRepetitionComplete => '連続王手の千日手が負けになるのは、千日手によって引き分けを強制するのを防ぐためです。';

  @override
  String get learnAdvanced => '上級';

  @override
  String get learnPieceValue => '駒の価値';

  @override
  String get learnEvaluatePieceStrength => '駒の価値を数字で';

  @override
  String get learnPieceValueIntroNew => '機動力の高い駒ほどより価値が高いです。\n王将/玉将は何よりも大切です。これを取られることは敗北を意味します。';

  @override
  String get learnPawnsAreTheLeastValuable => '歩兵は最も価値の低い駒で、香車は歩兵の次に価値が高く、桂馬は香車の次に価値が高いです。\n最も価値の高い駒を取りましょう。';

  @override
  String get learnKnightSilverGold => '桂馬 < 銀将 < 金将\n自分の駒を失うことなく取ることができる、最も価値の高い駒を取りましょう。';

  @override
  String get learnGoldBishopRook => '金将 < 角行 < 飛車\n最も価値の高い駒を取りましょう。';

  @override
  String get learnTakeAllThePiecesStartingFromTheMost => '価値の最も高い駒から最も低い駒まで、順番にすべての駒を取りましょう！';

  @override
  String get learnAnExchangeIs => '駒の交換とは、自分の駒を犠牲に相手の駒を取ることです。飛車で銀将を取るか、桂馬で金将を取るか、どちらがより良い交換になるでしょう？';

  @override
  String get learnTheOpponentJustGaveAway => '相手は貴重な飛車をこちらが取れる状態にしてしまいました。取ってしまいますか？';

  @override
  String get learnYourKingsValueIsInfinite => '飛車と比較すると、王将/玉将の価値は無限です。最善手は何でしょう？';

  @override
  String get learnTwoGeneralsAreBetter => '2つの金将/銀将は1つの大駒よりも価値があることがあります。桂馬と香車は金将/銀将より強い場合もあります。角行を犠牲にし、2つの金将/銀将を取る方法を見つけましょう。';

  @override
  String get learnRememberWhichPieceIsTheMostValuable => 'どの駒が最も価値があるか覚えていますか？';

  @override
  String get learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined => '王将/玉将は他のどの駒よりも大切です。相手の王将/玉将を攻撃するために駒を犠牲にしてもいいかもしれません。自分の王将/玉将を守ることを忘れないでください！';

  @override
  String get learnWhatNext => 'その次は？';

  @override
  String get learnYouKnowHowToPlayShogi => 'おめでとう！あなたは将棋のルールを覚えました。もっと強くなりたいですか？';

  @override
  String get learnRegister => '登録';

  @override
  String get learnGetAFreeLishogiAccount => 'Lishogi の無料アカウントを作る';

  @override
  String get learnExerciseYourTacticalSkills => '戦術の技を磨く';

  @override
  String get learnShogiResources => '英語圏向けの将棋資料';

  @override
  String get learnCuratedShogiResources => '厳選された将棋資料一覧をご覧ください';

  @override
  String get learnPlayPeople => '対人戦';

  @override
  String get learnOpponentsFromAroundTheWorld => '世界中に相手がいます';

  @override
  String get learnPlayMachine => 'マシンと対局';

  @override
  String get learnTestYourSkillsWithTheComputer => 'コンピューター相手に腕前を試そう';

  @override
  String get learnLetsGo => '行こう！';

  @override
  String learnStageX(String param) {
    return 'ステージ $param';
  }

  @override
  String get learnAwesome => 'やったね！';

  @override
  String get learnExcellent => 'すばらしい！';

  @override
  String get learnGreatJob => 'よくやった！';

  @override
  String get learnPerfect => 'かんぺき！';

  @override
  String get learnOutstanding => 'すごいね！';

  @override
  String get learnWayToGo => 'その調子！';

  @override
  String get learnYesYesYes => 'そう、そう、そう！';

  @override
  String get learnYoureGoodAtThis => 'うまくできた！';

  @override
  String get learnNailedIt => '正解！';

  @override
  String get learnRightOn => 'そのとおり！';

  @override
  String learnStageXComplete(String param) {
    return 'ステージ $param 完了';
  }

  @override
  String get learnNext => '次';

  @override
  String get learnBackToMenu => 'メニューに戻る';

  @override
  String get learnPuzzleFailed => '失敗！';

  @override
  String get learnRetry => 'もう一度';

  @override
  String get learnFailedToSaveScore => 'Failed to save your score';

  @override
  String get learnFailedToResetProgress => 'Failed to reset your progress';

  @override
  String get patronDonate => '寄付';

  @override
  String get patronLishogiPatron => 'Lishogi パトロン';

  @override
  String get patronBecomePatron => 'Lishogi パトロンになる';

  @override
  String perfStatPerfStats(String param) {
    return '$param の統計';
  }

  @override
  String get perfStatViewTheGames => '対局を表示';

  @override
  String get perfStatProvisional => '暫定';

  @override
  String get perfStatNotEnoughRatedGames => 'レート戦が少なすぎて信頼できるレーティングが算出できません。';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return '過去 $param 戦での変動：';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'レーティング偏差：$param';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return '数値が低いほどレーティングが信頼できます。$param 以上だと暫定的なレーティングです。';
  }

  @override
  String get perfStatTotalGames => '総対局数';

  @override
  String get perfStatRatedGames => 'レート戦対局数';

  @override
  String get perfStatTournamentGames => 'トーナメント対局数';

  @override
  String get perfStatBerserkedGames => 'バーサーク対局数';

  @override
  String get perfStatTimeSpentPlaying => '総プレイ時間';

  @override
  String get perfStatAverageOpponent => '対局相手の平均';

  @override
  String get perfStatVictories => '勝ち';

  @override
  String get perfStatDefeats => '負け';

  @override
  String get perfStatDisconnections => '接続切れ';

  @override
  String get perfStatNotEnoughGames => '対局数が不十分';

  @override
  String perfStatHighestRating(String param) {
    return '最高レーティング：$param';
  }

  @override
  String perfStatLowestRating(String param) {
    return '最低レーティング：$param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return '$param1 から $param2 まで';
  }

  @override
  String get perfStatWinningStreak => '連勝';

  @override
  String get perfStatLosingStreak => '連敗';

  @override
  String perfStatLongestStreak(String param) {
    return '最長：$param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return '現在：$param';
  }

  @override
  String get perfStatBestRated => '勝った相手の最高レート';

  @override
  String get perfStatWorstRated => '負けた相手の最低レート';

  @override
  String get perfStatGamesInARow => '連続対局数';

  @override
  String get perfStatLessThanOneHour => '対局間隔 1 時間以内';

  @override
  String get perfStatMaxTimePlaying => '最長連続プレイ時間';

  @override
  String get perfStatNow => '現在';

  @override
  String get piecesPawn => '歩兵';

  @override
  String get piecesLance => '香車';

  @override
  String get piecesKnight => '桂馬';

  @override
  String get piecesSilver => '銀将';

  @override
  String get piecesGold => '金将';

  @override
  String get piecesBishop => '角行';

  @override
  String get piecesRook => '飛車';

  @override
  String get piecesKing => '玉将';

  @override
  String get piecesTokin => 'と金';

  @override
  String get piecesPromotedlance => '成香';

  @override
  String get piecesPromotedknight => '成桂';

  @override
  String get piecesPromotedsilver => '成銀';

  @override
  String get piecesHorse => '竜馬';

  @override
  String get piecesDragon => '竜王';

  @override
  String get preferencesPreferences => '設定';

  @override
  String get preferencesGameDisplay => '表示設定';

  @override
  String get preferencesBoardLayout => '盤面のレイアウト';

  @override
  String get preferencesDefaultBoardLayout => 'Default';

  @override
  String get preferencesClearHands => '持ち駒にある駒の影を隠す';

  @override
  String get preferencesHandsBackground => '持ち駒の背景を表示する';

  @override
  String get preferencesPieceAnimation => '駒のアニメーション速度';

  @override
  String get preferencesBoardHighlightsLastDests => '盤面のハイライト - 最後の指し手';

  @override
  String get preferencesBoardHighlightsCheck => '盤面のハイライト - 王手';

  @override
  String get preferencesPieceDestinations => '駒の行き先（ルール上動けるマスとプリムーブ）';

  @override
  String get preferencesDropDestinations => '持ち駒の行き先（ルール上打てるマスとプリドロップ）';

  @override
  String get preferencesBoardCoordinates => '盤の座標（1-9, 1-9）';

  @override
  String get preferencesMoveListWhilePlaying => '対局中の棋譜記録';

  @override
  String get preferencesColorName => '先手/後手の表記方法';

  @override
  String get preferencesDisplayTouchSquareOverlay => 'タッチデバイスにおける四角形ハイライトのオーバーレイ';

  @override
  String get preferencesZenMode => '集中モード';

  @override
  String get preferencesDisplayBoardResizeHandle => '盤サイズ変更マークを表示';

  @override
  String get preferencesOnlyOnInitialPosition => '対局開始時のみ';

  @override
  String get preferencesShogiClock => '対局時計';

  @override
  String get preferencesTenthsOfSeconds => '0.1秒単位で時間表示';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => '持ち時間が残り 10 秒以下の場合';

  @override
  String get preferencesSoundWhenTimeGetsCritical => '時間が迫ってきたら音を鳴らす';

  @override
  String get preferencesGiveMoreTime => '相手に時間追加';

  @override
  String get preferencesGameBehavior => '対局中の動作';

  @override
  String get preferencesHowDoYouMovePieces => 'どのように駒を動かす？';

  @override
  String get preferencesClickTwoSquares => '2 つのマスをクリック';

  @override
  String get preferencesDragPiece => '駒をドラッグ';

  @override
  String get preferencesBothClicksAndDrag => 'どちらでも';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'プリムーブ（相手の手番中に次の自分の手を入力する）';

  @override
  String get preferencesTakebacksWithOpponentApproval => '待ったあり（相手が同意すれば）';

  @override
  String get preferencesInCasualGamesOnly => '非レート戦のみ';

  @override
  String get preferencesMoveConfirmation => '着手を確定';

  @override
  String get preferencesInCorrespondenceGames => '通信対局のみ';

  @override
  String get preferencesCorrespondenceAndUnlimited => '通信戦と持ち時間無制限';

  @override
  String get preferencesConfirmResignationAndDrawOffers => '投了と引き分け提案を確認する';

  @override
  String get preferencesInputMovesWithTheKeyboard => '手をキーボードで入力';

  @override
  String get preferencesScrollOnTheBoardToReplayMoves => '盤面上のスクロールで棋譜を再現する';

  @override
  String get preferencesWesternNotation => '西洋表記';

  @override
  String get preferencesJapaneseNotation => '日本表記';

  @override
  String get preferencesKitaoKawasakiNotation => 'Kitao-Kawasaki 形式';

  @override
  String get preferencesKifNotation => 'KIF(柿木) 形式';

  @override
  String get preferencesYorozuyaNotation => '萬屋式表記';

  @override
  String get preferencesYourPreferencesHaveBeenSaved => '設定が保存されました。';

  @override
  String get preferencesSmallMoves => '小手数';

  @override
  String get preferencesTraditional => 'Traditional';

  @override
  String get preferencesAudibleClocks => '時計の音声を有効にする';

  @override
  String get preferencesSystemSound => 'システム';

  @override
  String get preferencesMyClock => '自分の時計のみ';

  @override
  String get preferencesMyAndOpponentClock => '自分と相手の対局時計';

  @override
  String get preferencesAllClocks => 'すべての時計';

  @override
  String get preferencesNoFlags => 'すべての国旗を非表示';

  @override
  String get preferencesNoRanks => '段級位を非表示にする';

  @override
  String get puzzlePuzzleThemes => '問題のテーマ';

  @override
  String get puzzleRecommended => 'おすすめ';

  @override
  String get puzzlePhases => '序盤・中盤・終盤';

  @override
  String get puzzleMotifs => 'モチーフ';

  @override
  String get puzzleLengths => '手数';

  @override
  String get puzzleMates => '詰み';

  @override
  String get puzzleGoals => '目標';

  @override
  String get puzzleOrigin => '出所';

  @override
  String get puzzleDidYouLikeThisPuzzle => 'この問題は気に入りましたか？';

  @override
  String get puzzleVoteToLoadNextOne => '投票すると次を読み込みます！';

  @override
  String puzzleYourPuzzleRatingX(String param) {
    return 'あなたのレーティング: $param';
  }

  @override
  String puzzleFindTheBestMoveForX(String param) {
    return '$paramの最善手を見つけてください。';
  }

  @override
  String get puzzleToGetPersonalizedPuzzles => 'あなたに合わせた問題を解くには:';

  @override
  String puzzlePuzzleId(String param) {
    return '問題番号 $param';
  }

  @override
  String get puzzlePuzzleOfTheDay => '本日の問題';

  @override
  String get puzzleClickToSolve => '問題を解く';

  @override
  String get puzzleBestMove => '最善手！';

  @override
  String get puzzleKeepGoing => '続ける…';

  @override
  String get puzzlePuzzleSuccess => '成功！';

  @override
  String get puzzlePuzzleComplete => '問題終了！';

  @override
  String get puzzleNotTheMove => 'その手は違います！';

  @override
  String get puzzleTrySomethingElse => '別の手をどうぞ。';

  @override
  String puzzleRatingX(String param) {
    return 'レーティング: $param';
  }

  @override
  String get puzzleHidden => '非表示';

  @override
  String puzzlePuzzleSource(String param) {
    return '出典: $param';
  }

  @override
  String get puzzleContinueTraining => 'トレーニングを続ける';

  @override
  String get puzzleDifficultyLevel => '難易度';

  @override
  String get puzzleNormal => '普通';

  @override
  String get puzzleEasier => '易しい';

  @override
  String get puzzleEasiest => '非常に易しい';

  @override
  String get puzzleHarder => '難しい';

  @override
  String get puzzleHardest => '非常に難しい';

  @override
  String get puzzleAddAnotherTheme => '別のテーマを追加';

  @override
  String get puzzleJumpToNextPuzzleImmediately => '解いたらすぐ次の問題を読み込む';

  @override
  String get puzzlePuzzleDashboard => '解答成績';

  @override
  String get puzzlePuzzleDashboardSubtitle => '練習、分析、上達';

  @override
  String get puzzleImprovementAreas => '改善ポイント';

  @override
  String get puzzleImprovementAreasSubtitle => 'ここのテーマを練習して前進！';

  @override
  String get puzzleStrengths => '得意テーマ';

  @override
  String get puzzleStrengthsSubtitle => 'これらのテーマで好成績でした';

  @override
  String get puzzleHistory => '解答履歴';

  @override
  String get puzzleSolved => '正解';

  @override
  String get puzzleFailed => '失敗';

  @override
  String get puzzleFromMyGames => '自分の対局から';

  @override
  String get puzzleLookupOfPlayer => 'ユーザーの対局から次の一手を検索する';

  @override
  String puzzleFromXGames(String param) {
    return '$param の対局からの次の一手';
  }

  @override
  String get puzzleSubmissions => '投稿';

  @override
  String get puzzleSearchPuzzles => '次の一手を検索';

  @override
  String puzzleFromXGamesFound(String param1, String param2) {
    return '$param2 対局で $param1 問の次の一手が見つかりました';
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
      other: '$count 回プレイ',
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
  String get puzzleThemeAdvantage => '優位';

  @override
  String get puzzleThemeAdvantageDescription => '決定的な優位を得てください。';

  @override
  String get puzzleThemeCrushing => '圧倒';

  @override
  String get puzzleThemeCrushingDescription => '相手の悪手をとがめて圧倒的な優位を築きます。';

  @override
  String get puzzleThemeEquality => '互角';

  @override
  String get puzzleThemeEqualityDescription => '劣勢の局面から、引き分けを確保するか互角の局面に戻します。';

  @override
  String get puzzleThemeEndgame => '終盤';

  @override
  String get puzzleThemeEndgameDescription => '対局の終盤のタクティクス。';

  @override
  String get puzzleThemeFork => '両取り';

  @override
  String get puzzleThemeForkDescription => '動いた駒が相手の 2 つの駒を同時に攻撃する手。';

  @override
  String get puzzleThemeLong => '長手数問題';

  @override
  String get puzzleThemeLongDescription => '5 手で勝ちになります。';

  @override
  String get puzzleThemeMate => '詰み';

  @override
  String get puzzleThemeMateDescription => 'きれいに勝ちを決める。';

  @override
  String get puzzleThemeMateIn1 => '1 手詰';

  @override
  String get puzzleThemeMateIn1Description => '1 手で詰みにします。';

  @override
  String get puzzleThemeMateIn3 => '3 手詰';

  @override
  String get puzzleThemeMateIn3Description => '3 手で詰みにします。';

  @override
  String get puzzleThemeMateIn5 => '5 手詰';

  @override
  String get puzzleThemeMateIn5Description => '5 手で詰みにします。';

  @override
  String get puzzleThemeMateIn7 => '7 手詰';

  @override
  String get puzzleThemeMateIn7Description => '7 手で詰みにします。';

  @override
  String get puzzleThemeMateIn9 => '９手詰、もしくはそれ以上';

  @override
  String get puzzleThemeMateIn9Description => '長い詰めの手順を考える。';

  @override
  String get puzzleThemeMiddlegame => '中盤';

  @override
  String get puzzleThemeMiddlegameDescription => '対局の中盤でのタクティクス。';

  @override
  String get puzzleThemeOneMove => '1 手問題';

  @override
  String get puzzleThemeOneMoveDescription => '1 手だけ動かす問題。';

  @override
  String get puzzleThemeOpening => '序盤';

  @override
  String get puzzleThemeOpeningDescription => '対局の序盤でのタクティクス。';

  @override
  String get puzzleThemePin => 'ピン';

  @override
  String get puzzleThemePinDescription => 'ピンを含む問題。ラインピースに狙われた駒が動くと、より価値の高い駒が取られてしまう状況。';

  @override
  String get puzzleThemeSacrifice => '捨て駒';

  @override
  String get puzzleThemeSacrificeDescription => '短期的な駒損を含み、強制的な手順の後に優位を築く問題。';

  @override
  String get puzzleThemeShort => '短手数問題';

  @override
  String get puzzleThemeShortDescription => '3 手で勝ちになります。';

  @override
  String get puzzleThemeHealthyMix => '混合';

  @override
  String get puzzleThemeHealthyMixDescription => 'いろいろな問題を少しずつ。どんな問題が来るかわからないので油断しないで！実戦と同じです。';

  @override
  String get puzzleThemeTsume => '詰め筋';

  @override
  String get puzzleThemeTsumeDescription => 'あなたの目標は相手を詰ますことです。全ての指し手は王手である必要があります。';

  @override
  String get puzzleThemeStrikingPawn => '叩きの歩';

  @override
  String get puzzleThemeStrikingPawnDescription => '相手の駒の前に歩を捨て、攻撃する手筋';

  @override
  String get puzzleThemeJoiningPawn => '継ぎ歩';

  @override
  String get puzzleThemeJoiningPawnDescription => '歩を犠牲にして他の駒の効きに吊り上げる手筋。';

  @override
  String get puzzleThemeEdgeAttack => '端攻め';

  @override
  String get puzzleThemeEdgeAttackDescription => '相手の 1 筋、または 9 筋を攻撃する問題。';

  @override
  String get puzzleThemeVeryLong => '超長手数問題';

  @override
  String get puzzleThemeVeryLongDescription => '7 手以上で勝ちになります。';

  @override
  String get puzzleThemeLishogiGames => 'Lishogiの対局から';

  @override
  String get puzzleThemeLishogiGamesDescription => 'lishogiの対局から生成された問題。';

  @override
  String get puzzleThemeOtherSources => '他のソースから';

  @override
  String get puzzleThemeOtherSourcesDescription => 'これらの問題を提供し、lishogiでの使用を許可してくださった全ての方々に感謝いたします！';

  @override
  String get searchSearch => '検索';

  @override
  String get settingsSettings => '設定';

  @override
  String get settingsCloseAccount => 'アカウント停止';

  @override
  String get settingsClosingIsDefinitive => 'アカウント停止は不可逆で、元には戻せません。ほんとうに停止しますか？';

  @override
  String get settingsCantOpenSimilarAccount => 'ケースが異なっていても、同じ名前で新しいアカウントを開設することはできません。';

  @override
  String get settingsChangedMindDoNotCloseAccount => '気が変わったのでアカウントを停止しない';

  @override
  String get settingsCloseAccountExplanation => '本当にアカウントを停止しますか？　一度削除されたアカウントは復元できません。';

  @override
  String get settingsThisAccountIsClosed => 'このアカウントは閉鎖されました。';

  @override
  String get shogi => '将棋';

  @override
  String get playWithAFriend => '友達と対局する';

  @override
  String get playWithTheMachine => 'AI と対局する';

  @override
  String get playOtherPlayers => '他のプレイヤーと対局';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => '対局に招待するとき、下記のリンク先を知らせてください';

  @override
  String get gameOver => '終局';

  @override
  String get waitingForOpponent => '相手を待っています';

  @override
  String get waiting => '待機中';

  @override
  String get yourTurn => 'あなたの手番です';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return '倒された $param1 レベル $param2';
  }

  @override
  String get level => 'レベル';

  @override
  String levelX(String param) {
    return 'レベル $param';
  }

  @override
  String get toggleTheChat => 'チャットのオン・オフ';

  @override
  String get chat => 'チャット';

  @override
  String get page => 'ページ';

  @override
  String get resign => '投了';

  @override
  String get checkmate => '詰み';

  @override
  String get stalemate => 'ステイルメイト';

  @override
  String get resignation => '投了';

  @override
  String get check => '王手';

  @override
  String get impasse => '持将棋';

  @override
  String get repetition => '千日手';

  @override
  String get perpetualCheck => '連続王手の千日手';

  @override
  String get royalsLost => '突き落とし';

  @override
  String get bareKing => '裸玉';

  @override
  String get lionCaptured => 'ライオンが取られました';

  @override
  String get tryRule => 'トライルール';

  @override
  String get illegalMove => '違法手';

  @override
  String xPlayedY(String param1, String param2) {
    return '$param1 は $param2 と対局しました。';
  }

  @override
  String xIsPlayingY(String param1, String param2) {
    return '$param1 は今、$param2 と対局中です。';
  }

  @override
  String xWon(String param) {
    return '$param の勝ち！';
  }

  @override
  String xLost(String param) {
    return '$param が負けました！';
  }

  @override
  String get gameWasDraw => '引き分けでした！';

  @override
  String get winnerIsNotYetDecided => '勝者はまだ決まっていません。';

  @override
  String get gote => '後手';

  @override
  String get white => '白';

  @override
  String get sente => '先手';

  @override
  String get black => '黒';

  @override
  String get shitate => '下手';

  @override
  String get uwate => '上手';

  @override
  String get randomColor => 'ランダム';

  @override
  String get createAGame => '対局する';

  @override
  String xIsVictorious(String param) {
    return '$paramの勝ちです';
  }

  @override
  String youPlayAsX(String param) {
    return 'あなたは$paramです';
  }

  @override
  String get itsYourTurn => 'あなたの手番です！';

  @override
  String get cheatDetected => '不正行為検出';

  @override
  String get newOpponent => '新しい相手';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => '相手が再対局を申し込みました。';

  @override
  String get joinTheGame => '対局に参加する';

  @override
  String get registeredJoinTheGame => '登録ユーザー同士のみ対局に参加できます。';

  @override
  String get outsideYourRating => 'あなたのレーティングは、この対局の許可範囲外です。';

  @override
  String get gameWasNotCreated => 'Game was not created';

  @override
  String get gamesOutsideYourRatingRange => 'レーティング範囲外の対局を表示';

  @override
  String xPlays(String param) {
    return '$param番です';
  }

  @override
  String get opponentLeftChoices => '相手が退席したようです。投了させる、引き分けにする、相手を待つ、のどれかを選んでください。';

  @override
  String get forceResignation => '投了させる';

  @override
  String get forceDraw => '引き分けにする';

  @override
  String get talkInChat => 'チャットでは礼儀を忘れず';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get noTeamAdsInChat => 'Please don\'t advertise teams in the chat.';

  @override
  String get voiceChat => 'Voice chat';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'このURLを最初にクリックした人があなたと対局します。';

  @override
  String xResigned(String param) {
    return '$paramが投了しました';
  }

  @override
  String xLeftTheGame(String param) {
    return '$paramが退席しました';
  }

  @override
  String xDidntMove(String param) {
    return '$param は動けない';
  }

  @override
  String xPlayedIllegalMove(String param) {
    return '$param が違法手を指しました';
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
  String get requestAComputerAnalysis => 'コンピューター解析をリクエスト';

  @override
  String get computerAnalysis => 'コンピューター解析';

  @override
  String get computerAnalysisAvailable => 'コンピューター解析がされています';

  @override
  String get analysis => '棋譜解析';

  @override
  String get analysisDescription => 'インタラクティブな将棋盤で局面や変化を解析しよう';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get serverAnalysis => 'サーバー解析';

  @override
  String get usingServerAnalysis => 'サーバー解析を使用';

  @override
  String get loadingEngine => 'エンジン読み込み中…';

  @override
  String get engineFailedToLoad => 'Engine failed to load';

  @override
  String get cloudAnalysis => 'クラウド解析';

  @override
  String get localAnalysis => 'ローカル解析';

  @override
  String get goDeeper => 'もっと深く';

  @override
  String get showThreat => '狙いを表示';

  @override
  String get inLocalBrowser => 'ローカル ブラウザ内での解析';

  @override
  String get toggleLocalEvaluation => 'ローカル評価値のオン/オフ';

  @override
  String get promoteVariation => '変化を主手順にする';

  @override
  String get makeMainLine => '主手順にする';

  @override
  String get deleteFromHere => 'ここから削除';

  @override
  String get forceVariation => '変化として表示';

  @override
  String get move => '手';

  @override
  String get capture => '駒取り';

  @override
  String get close => 'チームを解散する';

  @override
  String get unknown => '不明';

  @override
  String averageRatingX(String param) {
    return '平均レーティング: $param';
  }

  @override
  String get noGameFound => '対局が見つかりません';

  @override
  String get pageNotFound => 'ページが見つかりません';

  @override
  String get returnToHomepage => 'トップページに戻る';

  @override
  String get kif => '棋譜';

  @override
  String get csa => 'CSA';

  @override
  String get importKif => 'KIFをインポート';

  @override
  String get importCsa => 'CSAのインポート';

  @override
  String get delete => '削除';

  @override
  String get deleteThisImportedGame => 'ほんとうに削除しますか？';

  @override
  String get replayMode => '再現方式';

  @override
  String get realtimeReplay => 'リアルタイム';

  @override
  String get byCPL => '評価値変化';

  @override
  String get bestMoveArrow => '最善手を表示';

  @override
  String get evaluationGauge => '評価値を表示';

  @override
  String get multipleLines => '解析ライン数';

  @override
  String get cpus => 'スレッド数';

  @override
  String get memory => 'メモリ';

  @override
  String get infiniteAnalysis => '無限解析';

  @override
  String get removesTheDepthLimit => '探索手数の制限をなくし、できるかぎりの解析を行う';

  @override
  String get blunder => '大悪手';

  @override
  String get blunders => '大悪手';

  @override
  String get mistake => '悪手';

  @override
  String get mistakes => '悪手';

  @override
  String get inaccuracy => '疑問手';

  @override
  String get inaccuracies => '疑問手';

  @override
  String get moveTimes => '消費時間';

  @override
  String get flipBoard => '盤の上下反転';

  @override
  String get offerDraw => '引き分けの提案';

  @override
  String get offerAdjournment => '封じ手を申し出る';

  @override
  String get offerResumption => '再開を申し出る';

  @override
  String get acceptResumption => '再開を承諾';

  @override
  String get draw => '引き分け';

  @override
  String get gameAdjourned => '封じ手されました';

  @override
  String get gameResumed => '対局は再開されました。';

  @override
  String get currentGames => '現在対局中';

  @override
  String get viewInFullSize => '全画面で見る';

  @override
  String get logOut => 'ログアウト';

  @override
  String get signIn => 'ログイン';

  @override
  String get youNeedAnAccountToDoThat => 'アカウントが必要です';

  @override
  String get signUp => '登録';

  @override
  String get computersAreNotAllowedToPlay => 'コンピューターの力を借りての対局は禁止されています。対局中に将棋ソフト、データベース、他のプレイヤーの助言を利用しないでください。また複数アカウントの使用もしないでください。ひどい場合は追放されます。';

  @override
  String get games => '対局';

  @override
  String get forum => 'フォーラム';

  @override
  String get forumDescription => '将棋の議論とlishogiの発展についてのフィードバック';

  @override
  String xPostedInForumY(String param1, String param2) {
    return '$param1 が $param2 に投稿しました';
  }

  @override
  String get latestForumPosts => '最新のフォーラム記事';

  @override
  String get players => 'プレイヤー';

  @override
  String get friends => '友達';

  @override
  String get discussions => 'トピック';

  @override
  String get today => '今日';

  @override
  String get yesterday => '昨日';

  @override
  String get minutesPerSide => '持ち時間';

  @override
  String get variant => '変則ルール';

  @override
  String get variants => '変則将棋';

  @override
  String get timeControl => '持ち時間';

  @override
  String get realTime => '実時間';

  @override
  String get correspondence => '通信将棋';

  @override
  String get daysPerTurn => '1 手あたりの日数';

  @override
  String get oneDay => '1日';

  @override
  String get time => '時間';

  @override
  String get rating => 'レーティング';

  @override
  String get ratingStats => 'レーティングの統計';

  @override
  String get username => 'アカウント名';

  @override
  String get usernameOrEmail => 'ユーザー名あるいはメールアドレス';

  @override
  String get changeUsername => 'ユーザー名の変更';

  @override
  String get changeUsernameNotSame => '大文字・小文字の変更だけができます（johndoe を JohnDoeに、など）';

  @override
  String get changeUsernameDescription => 'ユーザー名を変更します。これは一回限りで、行なえるのはユーザー名の大文字・小文字の変更だけです。';

  @override
  String get password => 'パスワード';

  @override
  String get changePassword => 'パスワードの変更';

  @override
  String get changeEmail => 'メールアドレスの変更';

  @override
  String get email => 'メールアドレス';

  @override
  String get passwordReset => 'パスワードをリセットする';

  @override
  String get loginByEmail => 'メールでログインする';

  @override
  String get rank => 'ランク';

  @override
  String get rankGrade => 'Rank';

  @override
  String rankX(String param) {
    return 'ランク: $param';
  }

  @override
  String get gamesPlayed => '対局数';

  @override
  String get confirm => '確認';

  @override
  String get cancel => 'キャンセル';

  @override
  String get start => '開始';

  @override
  String get timeOut => '時間切れ';

  @override
  String get drawOfferSent => '引き分けの申し込みを送信しました';

  @override
  String get drawOfferAccepted => '引き分けの申し込みに合意しました';

  @override
  String get drawOfferCanceled => '引き分けの申し込みをキャンセルしました';

  @override
  String get adjournmentOfferSent => '封じ手の申し出が送信されました';

  @override
  String get adjournmentOfferCanceled => '封じ手の申し出がキャンセルされました。';

  @override
  String get adjournmentOfferAccepted => '封じ手の申し出が承認されました。';

  @override
  String get resumptionOfferSent => '再開の申し出が送信されました。';

  @override
  String get resumptionOfferCanceled => '再開の申し出がキャンセルされました。';

  @override
  String xOffersDraw(String param) {
    return '$paramが引き分けを申し込んでいます';
  }

  @override
  String xDeclinesDraw(String param) {
    return '$paramが引き分けを拒否しました';
  }

  @override
  String get yourOpponentOffersADraw => '相手が引き分けを申し込みました';

  @override
  String xOffersAdjournment(String param) {
    return '$param が封じ手を申し出ました。';
  }

  @override
  String xDeclinesAdjournment(String param) {
    return '$param が封じ手を拒否しました。';
  }

  @override
  String get yourOpponentOffersAnAdjournment => '相手が封じ手を申し込みました';

  @override
  String xOffersResumption(String param) {
    return '$param が再開を提案しました。';
  }

  @override
  String xDeclinesResumption(String param) {
    return '$param が再開を拒否しました。';
  }

  @override
  String get yourOpponentProposesResumption => 'あなたの対戦相手が再開を提案しています。';

  @override
  String xGetsMoreTime(String param) {
    return '$param gets more time';
  }

  @override
  String get lishogiHasBeenUpdated => 'Lishogi has been updated! Sorry for the inconvenience.';

  @override
  String get makeASealedMove => '再開後に指される封じ手を指してください。';

  @override
  String get waitingForASealedMove => '対戦相手が封じ手を指すのを待っています。';

  @override
  String get accept => '承諾';

  @override
  String get decline => '拒否';

  @override
  String get playingRightNow => '現在対局中';

  @override
  String get eventInProgress => '対局中';

  @override
  String get finished => '終了';

  @override
  String finishesX(String param) {
    return '終了まで $param';
  }

  @override
  String get abortGame => '対局を中止する';

  @override
  String get gameAborted => '対局を中止しました';

  @override
  String get rules => 'ルール';

  @override
  String get standard => '本将棋';

  @override
  String get minishogi => '5五将棋';

  @override
  String get chushogi => '中将棋';

  @override
  String get annanshogi => '安南将棋';

  @override
  String get kyotoshogi => '京都将棋';

  @override
  String get checkshogi => '王手将棋';

  @override
  String get dobutsu => 'どうぶつしょうぎ';

  @override
  String get standardDescription => '将棋の標準ルール';

  @override
  String get minishogiDescription => '標準将棋と同じルールですが、より小さな5×5の盤で行われます。';

  @override
  String get chushogiDescription => '12×12の盤で指される、最も人気のある歴史的な将棋の変種です。';

  @override
  String get kyotoshogiDescription => '5×5の盤で交互に独特な成りを持つ現代的な将棋の変種です。';

  @override
  String get annanshogiDescription => '標準将棋に似た変種で、駒は後ろの味方駒と同じ動きをします。';

  @override
  String get checkshogiDescription => '標準将棋と同じルールですが、相手の王に最初に王手をかけた方が勝ちです。';

  @override
  String get dobutsuDescription => '小さな盤で遊ぶ、初心者向けの将棋の一種';

  @override
  String get unlimited => '無制限';

  @override
  String get mode => 'モード';

  @override
  String get casual => '非レート戦';

  @override
  String get rated => 'レート戦';

  @override
  String get casualTournament => '非レート戦';

  @override
  String get ratedTournament => 'レート戦';

  @override
  String get rematch => '再対局';

  @override
  String get rematchOfferSent => '再対局の申し込みを送信しました';

  @override
  String get rematchOfferAccepted => '再対局の申し込みを受け入れました';

  @override
  String get rematchOfferCanceled => '再対局キャンセル';

  @override
  String get rematchOfferDeclined => '再対局拒否';

  @override
  String get viewRematch => '再戦を観戦する';

  @override
  String get confirmMove => '手を確定';

  @override
  String get play => '対局';

  @override
  String get inbox => '受信箱';

  @override
  String get streamerManager => '配信者用マネージャー';

  @override
  String get coachManager => 'コーチ用設定';

  @override
  String get chatRoom => 'チャットルーム';

  @override
  String get loginToChat => '（ログインが必要）';

  @override
  String get youHaveBeenTimedOut => '（チャットは一時禁止中）';

  @override
  String get composeMessage => 'メッセージを作成する';

  @override
  String get subject => '件名';

  @override
  String get send => '送信する';

  @override
  String get incrementInSeconds => '１手ごとに増える秒数';

  @override
  String get byoyomiInSeconds => '秒読み';

  @override
  String get numberOfPeriods => '考慮時間';

  @override
  String get freeOnlineShogi => '無料オンライン将棋';

  @override
  String get exportGames => '対局をエクスポートする';

  @override
  String get export => 'エクスポート';

  @override
  String get ratingRange => 'レーティングの範囲';

  @override
  String get thisAccountViolatedTos => 'このアカウントは Lishogi の利用規約に違反しました';

  @override
  String get proposeATakeback => '待ったのお願い';

  @override
  String get takebackPropositionSent => '待ったのお願いを送りました';

  @override
  String get takebackPropositionDeclined => '待ったを拒否';

  @override
  String get takebackPropositionAccepted => '待ったを認める';

  @override
  String get takebackPropositionCanceled => '待ったのお願いをキャンセル';

  @override
  String get yourOpponentProposesATakeback => '対局相手が待ったをしていいか聞いています';

  @override
  String get bookmarkThisGame => 'この対局をブックマークする';

  @override
  String get tournament => 'トーナメント';

  @override
  String get tournamentLeaderboard => 'トーナメント優勝者';

  @override
  String get tournaments => 'トーナメント';

  @override
  String get myTournaments => '私のトーナメント';

  @override
  String get tournamentPoints => 'トーナメントポイント';

  @override
  String get viewTournament => 'トーナメントを見る';

  @override
  String get backToTournament => 'トーナメントに戻る';

  @override
  String get thematic => '局面指定';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'あなたの $param レーティングは仮レートです';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return '$param1 レーティング ($param2) が高すぎます';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return '$param1 の週間パフォーマンス ($param2) が高すぎます';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return '$param1 レーティング ($param2) が低すぎます';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return '$param2 のレーティング $param1 以上';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return '$param2 レーティング $param1 以下';
  }

  @override
  String mustBeInTeam(String param) {
    return 'チーム $param のメンバー限定';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'チーム $param に入っていません';
  }

  @override
  String get backToGame => '対局に戻る';

  @override
  String get siteDescription => '無料オンライン将棋。簡素なインターフェースですぐに対局を。登録不要、広告なし、プラグイン不要。コンピューターと、友達と、知らない相手とも対局できます。';

  @override
  String get shogiDescription => '将棋（しょうぎ）は、日本で古くから遊ばれている二人対戦の戦略ボードゲームです。独特のルールと深い戦術が魅力で、プロから初心者まで幅広い層に愛されています。';

  @override
  String learnShogiHereX(String param) {
    return 'もしあなたが将棋のルールについて詳しくないなら、 $param を確認してください。';
  }

  @override
  String xJoinedTeamY(String param1, String param2) {
    return '$param1 がチーム $param2 に参加';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return '$param1 がチーム $param2 を作成';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param が配信を開始';
  }

  @override
  String get averageElo => '平均レーティング';

  @override
  String get location => '住所';

  @override
  String get filterGames => '条件で絞り込む';

  @override
  String get reset => 'リセット';

  @override
  String get apply => '適用';

  @override
  String get save => '保存';

  @override
  String get leaderboard => 'ランキング';

  @override
  String get leaderboards => 'リーダー掲示板';

  @override
  String get bestPlayersInVariousCategories => '各カテゴリーの最強棋士';

  @override
  String topXPlayersInY(String param1, String param2) {
    return '$param2 の上位 $param1 名の棋士（レーティング順）';
  }

  @override
  String get pasteTheKifCsaStringHere => 'KIFあるいはCSAをここに貼り付けてください';

  @override
  String get orUploadKifCsaFile => 'Or upload a KIF/CSA file';

  @override
  String get fromPosition => '特定の局面から';

  @override
  String get continueFromHere => '中断した所から再開';

  @override
  String get toStudy => '研究';

  @override
  String get importGame => '棋譜をインポート';

  @override
  String get importCategory => 'インポート';

  @override
  String get importedGame => '対局がインポートされました。';

  @override
  String importedByX(String param) {
    return '$param によるインポート';
  }

  @override
  String get importGameKifCsaExplanation => '対局のKIFあるいはCSAを貼り付けて、ブラウザ上での再現\nサーバー解析、対局チャット、共有可能なURLを取得';

  @override
  String get thisIsAShogiCaptcha => 'これはロボットよけの認証です。';

  @override
  String get clickOnTheBoardToMakeYourMove => '駒を動かしてあなたが人間である事を証明して下さい。';

  @override
  String get captcha_fail => '問題を解いて人間だと証明してください。';

  @override
  String get notACheckmate => '詰みではありません';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param 1 手で詰み';
  }

  @override
  String get retry => 'もう一度';

  @override
  String get reconnecting => '再接続';

  @override
  String get noFriendsOnline => '接続中の友達はいません';

  @override
  String get favoriteOpponents => 'お気に入りの対局相手';

  @override
  String get follow => 'フォローする';

  @override
  String get following => 'フォローしています';

  @override
  String get followingList => 'Following';

  @override
  String get followers => 'フォロワー';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => 'フォローをやめる';

  @override
  String get block => 'ブロックする';

  @override
  String get blocked => 'ブロック済';

  @override
  String get unblock => 'ブロックを外す';

  @override
  String get thanksForReport => 'ご報告ありがとうございます';

  @override
  String get reportedSomeoneBanned => 'あなたが通報したユーザーはアカウント停止になりました';

  @override
  String get moderatorsReportReview => 'モデレーターがまもなく確認し、適切な対応を行います。';

  @override
  String get blockSuggestions => 'その間、このユーザーをブロックできます：';

  @override
  String xStartedFollowingY(String param1, String param2) {
    return '$param1 が $param2 のフォローを開始';
  }

  @override
  String get more => 'さらに表示';

  @override
  String get memberSince => '登録日';

  @override
  String lastSeenActive(String param) {
    return '最後のログイン $param';
  }

  @override
  String get challengeToPlay => '対局を申し込む';

  @override
  String get viewChallenge => '挑戦を見る';

  @override
  String get noChallenges => '挑戦はありません';

  @override
  String get player => 'プレイヤー';

  @override
  String get list => 'リスト';

  @override
  String get graph => 'グラフ';

  @override
  String get openTournaments => '参加募集中のトーナメント';

  @override
  String get duration => '対局継続時間';

  @override
  String get winner => '優勝者';

  @override
  String get standing => '順位';

  @override
  String get createANewTournament => '新しいトーナメントを作る';

  @override
  String get tournamentCalendar => 'トーナメント・カレンダー';

  @override
  String get conditionOfEntry => '参加条件:';

  @override
  String get advancedSettings => '高度な設定';

  @override
  String get safeTournamentName => 'トーナメントの名前は無難なものにしてください。';

  @override
  String get inappropriateNameWarning => '少しでも不適切な名前の場合、あなたのアカウントを停止することがあります。';

  @override
  String get emptyTournamentAnimalName => 'トーナメントを空白のままにしておくと、自動でランダムなランダムな動物がつきます。';

  @override
  String get makePrivateTournament => 'トーナメントを「非公開」にすると参加にパスワードが必要になります';

  @override
  String get join => '参加する';

  @override
  String get askToJoin => '参加リクエスト';

  @override
  String get waitingForApproval => '承認を待っています';

  @override
  String get pause => '一時停止';

  @override
  String get denied => '拒否';

  @override
  String get withdraw => '一時停止する';

  @override
  String get points => 'ポイント';

  @override
  String get wins => '勝';

  @override
  String get losses => '敗';

  @override
  String get tournamentPairingsAreNowClosed => 'トーナメントの対局の組み合わせは終了しました。';

  @override
  String standByX(String param) {
    return '$param さん、現在ペアリング中です。用意して！';
  }

  @override
  String get waitingForPlayersToPair => '他の参加者を待っています…';

  @override
  String get youArePlaying => '参加中！';

  @override
  String get winRate => '勝率';

  @override
  String get berserkRate => 'バーサーク率';

  @override
  String get performance => 'パフォーマンス';

  @override
  String get tournamentComplete => 'トーナメント終了';

  @override
  String get movesPlayed => '総手数';

  @override
  String xWins(String param) {
    return '$param 勝';
  }

  @override
  String get draws => '引き分け';

  @override
  String get averageOpponent => '対局相手の平均';

  @override
  String get boardEditor => '盤面入力';

  @override
  String get editorDescription => '将棋盤エディターで局面を読み込むか、自分で局面を作成しよう。';

  @override
  String get handicaps => '手合割';

  @override
  String get handicap => '手合割';

  @override
  String get startPosition => '開始局面';

  @override
  String get clearBoard => '盤面をクリアする';

  @override
  String fillXHand(String param) {
    return '$param の持ち駒に残りを追加';
  }

  @override
  String get isPrivate => 'プライベート';

  @override
  String reportXToModerators(String param) {
    return 'モデレーターに$paramを通報する。';
  }

  @override
  String gameCompletionRate(String param) {
    return '対局完了率：$param';
  }

  @override
  String get profile => 'プロフィール';

  @override
  String get editProfile => 'プロフィールの編集';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get biography => '自己紹介';

  @override
  String get country => '国';

  @override
  String get socialMediaLinks => 'ソーシャルメディアへのリンク';

  @override
  String get watchLishogiTV => 'Lishogi TVを観戦';

  @override
  String get watchLishogiTVDescription => 'ゆったりくつろいで、Lishogi TVで最高のプレイヤーたちの対局を楽しもう。';

  @override
  String get previouslyOnLishogiTV => '過去のLishogi TV対局';

  @override
  String get onlinePlayers => '接続中のプレイヤー';

  @override
  String get onlineBots => 'オンラインのボット';

  @override
  String get activePlayers => '総対局数上位';

  @override
  String get bewareTheGameIsRatedButHasNoClock => '注意！レーティング対象ですが時間無制限です';

  @override
  String get goodMove => '好手';

  @override
  String get brilliantMove => '鮮やかな一手';

  @override
  String get bestMove => '最善手！';

  @override
  String get success => '成功';

  @override
  String get thankYou => 'ありがとう！';

  @override
  String fromGameLink(String param) {
    return '対局 $param から';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => '指した後 自動的に次の対局に進む';

  @override
  String get autoSwitch => '自動切り替え';

  @override
  String get puzzles => '次の一手';

  @override
  String get reportPuzzle => '次の一手を報告する';

  @override
  String get reportPuzzleReason => 'なぜこの次の一手問題を削除すべきですか？';

  @override
  String get tournamentWinners => 'トーナメント優勝者';

  @override
  String get name => '名称';

  @override
  String get description => '説明';

  @override
  String get no => 'いいえ';

  @override
  String get yes => 'はい';

  @override
  String get help => 'ヘルプ：';

  @override
  String get createANewTopic => '新しいトピックを作成';

  @override
  String get yourTeamBoards => 'あなたのチーム掲示板';

  @override
  String get topics => 'トピック';

  @override
  String get posts => '投稿数';

  @override
  String get lastPost => '最終投稿';

  @override
  String get replies => '返信数';

  @override
  String get replyToThisTopic => 'このトピックに返信';

  @override
  String get reply => '返信';

  @override
  String get message => 'メッセージ';

  @override
  String xIsTyping(String param) {
    return '$param が入力中...';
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
  String get createTheTopic => 'トピックを作成';

  @override
  String get reportAUser => 'プレイヤーの報告';

  @override
  String get user => 'プレイヤー';

  @override
  String get reason => '理由';

  @override
  String get whatIsIheMatter => 'どうされましたか？';

  @override
  String get cheat => 'ソフト使用';

  @override
  String get insult => '侮辱';

  @override
  String get troll => '荒らし';

  @override
  String get other => 'その他';

  @override
  String get reportDescriptionHelp => '問題の対局へのリンクを貼って、相手ユーザーの問題点を説明してください。ただ「イカサマだ」と言うのではなく、なぜそう思うか理由を書いてください。英語で書くと対応が早くできます。';

  @override
  String get error_provideOneCheatedGameLink => '不正のあった対局 1 局以上へのリンクを添えてください。';

  @override
  String by(String param) {
    return '$param によって';
  }

  @override
  String get thisTopicIsNowClosed => 'このトピックは閉鎖されました。';

  @override
  String get notes => 'メモ';

  @override
  String get typePrivateNotesHere => '自分用のメモ欄';

  @override
  String get writeAPrivateNoteAboutThisUser => 'このユーザーについて自分用のメモを書く';

  @override
  String get noNoteYet => 'メモはまだありません';

  @override
  String get invalidUsernameOrPassword => '無効なユーザー名 または パスワード';

  @override
  String get incorrectPassword => 'パスワードが違います';

  @override
  String get invalidAuthenticationCode => '無効な認証コード';

  @override
  String get emailMeALink => 'リンクをメールで送る';

  @override
  String get currentPassword => '現在のパスワード';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get newPasswordAgain => '新しいパスワード（確認）';

  @override
  String get clockInitialTime => '初期持ち時間';

  @override
  String get clockIncrement => '追加時間';

  @override
  String get clockByoyomi => '秒読み';

  @override
  String get privacy => 'プライバシー';

  @override
  String get letOtherPlayersFollowYou => '他人からのフォローを可能にする';

  @override
  String get letOtherPlayersChallengeYou => '他人からの挑戦を可能にする';

  @override
  String get letOtherPlayersInviteYouToStudy => '研究について他の人からの招待を認める';

  @override
  String get sound => '音声';

  @override
  String get none => '無効';

  @override
  String get fast => '速い';

  @override
  String get normal => '普通';

  @override
  String get slow => '遅い';

  @override
  String get compact => 'コンパクト';

  @override
  String get insideTheBoard => '盤の内';

  @override
  String get outsideTheBoard => '盤の外';

  @override
  String get edgeOfTheBoard => '盤の端';

  @override
  String get onSlowGames => '長時間の対局のみ';

  @override
  String get always => '常に有効';

  @override
  String get never => '無効';

  @override
  String xCompetesInY(String param1, String param2) {
    return '$param1 が $param2 で対局しました。';
  }

  @override
  String get victory => '勝ち';

  @override
  String get youWon => '勝利';

  @override
  String get defeat => '負け';

  @override
  String get youLost => '負';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 対 $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 対 $param2、$param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 対 $param2、$param3 で';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 対 $param2、$param3 で';
  }

  @override
  String get timeline => 'タイムライン';

  @override
  String get starting => '開始時刻：';

  @override
  String get ending => '終了：';

  @override
  String get allInformationIsPublicAndOptional => 'すべての情報は任意で、かつ公開されます。';

  @override
  String get biographyDescription => '自分自身、興味のあること、将棋のどこが好きか、好きな序盤の形、棋士など...を語ってください。';

  @override
  String get listBlockedPlayers => 'ブロックしたプレイヤーリスト';

  @override
  String get human => '人間';

  @override
  String get bots => 'ボット';

  @override
  String get computer => 'コンピューター';

  @override
  String get side => '先手後手';

  @override
  String get clock => '対局時計';

  @override
  String get opponent => '対局相手';

  @override
  String get learnMenu => '学ぶ';

  @override
  String get studyMenu => '研究';

  @override
  String get community => 'コミュニティ';

  @override
  String get tools => 'ツール';

  @override
  String get increment => '追加時間';

  @override
  String get byoyomi => '秒読み';

  @override
  String get periods => '考慮時間';

  @override
  String get error_required => 'この欄は入力必須です';

  @override
  String get error_email => 'このメールアドレスは無効です';

  @override
  String get error_email_acceptable => 'このメールアドレスは認められません。再確認してもう一度試してください。';

  @override
  String get error_email_unique => 'このメールアドレスはすでに使用されています';

  @override
  String get error_email_different => 'すでにあなたのメールアドレスになっています';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'レーティング差が±$param以内のとき';
  }

  @override
  String get onlyFriends => '友達のみ';

  @override
  String get menu => 'メニュー';

  @override
  String tpTimeSpentPlaying(String param) {
    return '対局時間:$param';
  }

  @override
  String get watchGames => '対局を見る';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'TVに映った時間:$param';
  }

  @override
  String get watch => '見る';

  @override
  String get streamersMenu => '配信者';

  @override
  String get webmasters => 'ウェブサイト運営者の方へ';

  @override
  String aboutX(String param) {
    return '$param について';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 は無料 ($param2)・ 自由・広告なし・オープンソースの将棋サーバーです。';
  }

  @override
  String get really => '本当に';

  @override
  String get contribute => '貢献する';

  @override
  String get termsOfService => '利用規約（英文）';

  @override
  String get sourceCode => 'ソースコード';

  @override
  String get simultaneousExhibitions => '多面指し';

  @override
  String xSimul(String param) {
    return '$param 多面指し';
  }

  @override
  String get simulComplete => '多面指し終了';

  @override
  String get backToSimul => '多面指しに戻る';

  @override
  String get host => 'ホスト';

  @override
  String hostColorX(String param) {
    return 'ホストの手番: $param';
  }

  @override
  String get createdSimuls => '新たな多面指し';

  @override
  String get hostANewSimul => '新たな多面指しを作る';

  @override
  String get yourPendingSimuls => '保留中の多面指し';

  @override
  String get noSimulFound => '多面指しが見つかりません';

  @override
  String get noSimulExplanation => 'この多面指しは存在しません';

  @override
  String get returnToSimulHomepage => '多面指しトップに戻る';

  @override
  String get aboutSimul => '多面指しでは、1 人が多数の相手と同時に対局します。';

  @override
  String get aboutSimulImage => 'この時フィッシャーは 50 人と対局して 47 勝 2 分 1 敗でした。';

  @override
  String get aboutSimulRealLife => 'コンセプトは現実の多面指しと同じです。現実世界では 1 人がテーブルを回って 1 手ずつ指していきます。';

  @override
  String get aboutSimulRules => '多面指しが始まると、全員がホスト（先手）と対局します。多面指しはすべての対局が終わった時に終了します。';

  @override
  String get aboutSimulSettings => '多面指しは非レート戦です。再対局、待った、持ち時間追加はできません。';

  @override
  String get whenCreateSimul => '多面指しを作成すると、同時に複数の相手と対局できます。';

  @override
  String get simulVariantsHint => '複数のバリアントを選ぶと、どのバリアントにするか相手が選べます。';

  @override
  String get simulClockHint => 'フィッシャーモードの設定。相手が多いほど追加時間は長めに。';

  @override
  String get simulAddExtraTime => '多面指しの手間を考え、自分に持ち時間をさらに追加できます。';

  @override
  String get simulHostExtraTime => 'ホスト延長時間';

  @override
  String get numberOfByoyomiPeriods => '考慮時間';

  @override
  String get hostColorForEachGame => 'ホストの手番';

  @override
  String get onlyMembersOfTeam => 'チームメンバーのみ';

  @override
  String get noRestriction => '制限なし';

  @override
  String get estimatedStart => '開始予定時刻';

  @override
  String get simulDescription => '多面指しの詳細';

  @override
  String get anythingTellParticipants => '参加者に伝えたいことはありますか?';

  @override
  String get lishogiTournaments => 'Lishogiトーナメント';

  @override
  String get tournamentShields => 'トーナメント表彰楯';

  @override
  String get averageCentipawnLoss => '平均センチポーン差';

  @override
  String get keyboardShortcuts => 'キーボード・ショートカット';

  @override
  String get keyMoveBackwardOrForward => '手を戻す/進める';

  @override
  String get keyGoToStartOrEnd => '最初/最後に戻る';

  @override
  String get keyShowOrHideComments => 'コメントを表示する/隠す';

  @override
  String get keyEnterOrExitVariation => '変化に入る/出る';

  @override
  String get newTournament => '新しいトーナメント';

  @override
  String get tournamentHomeTitle => 'さまざまな持ち時間とルールの将棋トーナメント';

  @override
  String get tournamentHomeDescription => '早指しの将棋トーナメントに参加しよう！　定時のトーナメントに参加するほか、自分で作ることもできます。ブレット、ブリッツ、クラシック、その他に選べる選択肢より無限の将棋の楽しみを。';

  @override
  String get tournamentNotFound => 'トーナメントが見つかりません';

  @override
  String get tournamentDoesNotExist => 'このトーナメントは存在しません';

  @override
  String get tournamentMayHaveBeenCanceled => '開始前に全員が退場してキャンセルされた可能性があります。';

  @override
  String get returnToTournamentsHomepage => 'トーナメントトップに戻る';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return '月別 $param レーティング分布';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'あなたの $param1 レーティングは $param2 です。';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'あなたは全体の $param1 の$param2参加者より上です。';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return '$param1 は全体の $param2 の $param3 参加者より上です。';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'まだ $param レーティングが確定していません。';
  }

  @override
  String get yourRating => 'あなたの位置';

  @override
  String get cumulative => '累積百分率';

  @override
  String get glicko2Rating => 'グリコ-2 レーティング';

  @override
  String get checkYourEmail => 'メールを確認してください';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'メールを送信しました。リンクをクリックしてアカウントの作成を完了してください。';

  @override
  String get ifYourEmailMatchesWeHaveSentYouALink => 'If your email address matches an eligible account, we\'ve sent you an email with a link.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'メールが見つからない場合は、他の場所（スパムフォルダなど）を確認してください。';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return '登録するとあなたは $param に従うと同意したことになります。';
  }

  @override
  String get networkLagBetweenYouAndLishogi => 'あなたと Lishogi の間のネットワークラグ';

  @override
  String get timeToProcessAMoveOnLishogiServer => 'Lishogi サーバーが手を処理する時間';

  @override
  String get downloadImported => 'インポート分のダウンロード';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => '盤上で駒を動かすことでも手を入力できます。';

  @override
  String get analysisShapesHowTo => 'Shift + クリックや右クリックで盤上に丸や矢印が描けます。';

  @override
  String get letOtherPlayersMessageYou => '他のプレイヤーからのメッセージを受け付ける';

  @override
  String get shareYourInsightsData => 'Insights のデータを共有する';

  @override
  String get kidMode => 'キッズモード';

  @override
  String get kidModeExplanation => 'これは安全対策です。「キッズモード」ではサイト上の会話がすべて無効になります。子供や生徒のアカウントでこのモードを有効にしておけば、彼らを他のユーザーから守ることができます。';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return 'キッズモードでは Lishogi のロゴに $param のアイコンが付き、安全であることを示します。';
  }

  @override
  String get enableKidMode => 'キッズモードを有効化';

  @override
  String get disableKidMode => 'キッズモードを無効化';

  @override
  String get security => 'セキュリティ';

  @override
  String alternativelyYouCanX(String param) {
    return 'あるいは $param こともできます。';
  }

  @override
  String get revokeAllSessions => 'すべてのセッションを取り消す';

  @override
  String get features => '機能';

  @override
  String get builtForTheLoveOfShogiNotMoney => 'お金のためではなく将棋愛のために作られた';

  @override
  String get everybodyGetsAllFeaturesForFree => '誰でもすべての機能が無料です';

  @override
  String get correspondenceShogi => '通信将棋';

  @override
  String get viewTheSolution => '解答を見る';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 が $param2 を作成';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1が $param2 に参加';
  }

  @override
  String xLikesY(String param1, String param2) {
    return '$param1 が $param2 に「いいね」しました。';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return '$param1 が研究 $param2 を作成';
  }

  @override
  String get lobby => 'ロビー';

  @override
  String get presets => 'プリセット';

  @override
  String get anonymous => '匿名';

  @override
  String get anonymousUser => '匿名';

  @override
  String yourScore(String param) {
    return '通算成績：$param';
  }

  @override
  String get language => '言語';

  @override
  String get background => '背景';

  @override
  String get light => '明るい';

  @override
  String get dark => '暗い';

  @override
  String get systemBackground => 'システム';

  @override
  String get transparent => '透明';

  @override
  String get customTheme => 'カスタムテーマ';

  @override
  String get backgroundImageUrl => '背景画像URL:';

  @override
  String get backgroundColor => '背景色：';

  @override
  String get gridColor => 'グリッドカラー：';

  @override
  String get gridWidth => 'グリッド幅：';

  @override
  String get board => '盤';

  @override
  String get grid => 'グリッド';

  @override
  String get gridSlim => '細い';

  @override
  String get gridThick => '太い';

  @override
  String get gridVeryThick => '非常に太い';

  @override
  String get hands => '持駒';

  @override
  String get boardTheme => '盤のデザイン';

  @override
  String get pieceSet => '駒のデザイン';

  @override
  String get embedInYourWebsite => '自分のウェブサイトに埋め込む';

  @override
  String get usernameAlreadyUsed => 'このユーザー名は既に使用されています。別の名前にしてください。';

  @override
  String get usernamePrefixInvalid => 'ユーザー名の最初は英字でなくてはなりません。';

  @override
  String get usernameSuffixInvalid => 'ユーザー名の最後は英字か数字でなくてはなりません。';

  @override
  String get usernameCharsInvalid => 'ユーザー名に使えるのは英字、数字、アンダースコア、ハイフンだけです。';

  @override
  String get usernameUnacceptable => 'このユーザー名は認められません。';

  @override
  String get directlySupportLishogi => 'Lishogi を直接支援';

  @override
  String get shogiBasics => '将棋の基本';

  @override
  String get coaches => 'コーチ';

  @override
  String get invalidNotation => '無効な棋譜';

  @override
  String get invalidSfen => '無効なSFEN';

  @override
  String error_minLength(String param) {
    return '最小の長さは $param 文字です';
  }

  @override
  String error_maxLength(String param) {
    return '最大の長さは $param 文字です';
  }

  @override
  String error_min(String param) {
    return '$param 以上にしてください';
  }

  @override
  String error_max(String param) {
    return '$param 以下にしてください';
  }

  @override
  String get error_unknown => 'エラー';

  @override
  String get custom => '自由設定';

  @override
  String get notifications => '通知';

  @override
  String get challenges => '挑戦';

  @override
  String perfRatingX(String param) {
    return 'レーティング: $param';
  }

  @override
  String get practiceWithComputer => 'コンピューターと練習する';

  @override
  String anotherWasX(String param) {
    return '別の手は $param';
  }

  @override
  String bestWasX(String param) {
    return '最善手は $param';
  }

  @override
  String get youBrowsedAway => 'ページを離れました';

  @override
  String get resumePractice => '練習を続ける';

  @override
  String get theGameIsADraw => 'ドロー（引き分け）です。';

  @override
  String get computerThinking => 'コンピューター思考中…';

  @override
  String get seeBestMove => '最善手を見る';

  @override
  String get hideBestMove => '最善手をかくす';

  @override
  String get getAHint => 'ヒントを見る';

  @override
  String get evaluatingYourMove => 'あなたの手を評価中…';

  @override
  String xWinsGame(String param) {
    return '$param勝';
  }

  @override
  String get learnFromYourMistakes => '自分の悪手に学ぼう';

  @override
  String get learnFromThisMistake => 'この悪手に学ぶ';

  @override
  String get skipThisMove => 'この手を飛ばす';

  @override
  String get next => '次';

  @override
  String get prev => '前';

  @override
  String xWasPlayed(String param) {
    return '指されたのは $param';
  }

  @override
  String findBetterMoveForX(String param) {
    return '$paramのもっといい手を見つけてください';
  }

  @override
  String get resumeLearning => '学習を続ける';

  @override
  String get youCanDoBetter => 'もっといい手があります';

  @override
  String tryAnotherMoveForX(String param) {
    return '$paramの別の手を考えてください';
  }

  @override
  String get solution => '答え';

  @override
  String get waitingForAnalysis => '解析を待っています';

  @override
  String noMistakesFoundForX(String param) {
    return '$paramに悪手はありませんでした';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return '$paramの悪手チェックが終了';
  }

  @override
  String get doItAgain => 'もう一度どうぞ';

  @override
  String reviewXMistakes(String param) {
    return '$paramの悪手を確認する';
  }

  @override
  String get advantage => '優位';

  @override
  String get registerToSendChallenges => '挑戦を送るには登録が必要です。';

  @override
  String youCannotChallengeX(String param) {
    return '$param に挑戦できません。';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param は挑戦を受け付けていません。';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return '$param1 レーティングが $param2 と離れすぎです。';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return '$param が仮レーティングのため挑戦できません。';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param は友達からの挑戦しか受け付けません。';
  }

  @override
  String get conditionalPremoves => 'コンディショナルムーブ';

  @override
  String get addCurrentVariation => '現在の変化を追加する';

  @override
  String get playVariationToCreateConditionalPremoves => '駒を動かしてコンディショナルムーブを設定します';

  @override
  String get noConditionalPremoves => 'コンディショナルムーブなし';

  @override
  String playX(String param) {
    return '指し手は $param';
  }

  @override
  String get sorry => '残念です :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'しばらく対局を禁止します。';

  @override
  String timeoutExpires(String param) {
    return '禁止は $param 後に解けます。';
  }

  @override
  String get why => 'どうして？';

  @override
  String get pleasantShogiExperience => 'Lishogi ではすべての人に楽しい将棋体験を提供しています。';

  @override
  String get goodPractice => 'そのためには、すべての人にマナーを守っていただく必要があります。';

  @override
  String get potentialProblem => '問題があった場合、このメッセージ画面が表示されます。';

  @override
  String get howToAvoidThis => 'どう避ければいいの？';

  @override
  String get playEveryGame => '始めた対局を最後までこなす';

  @override
  String get tryToWin => 'すべての対局で勝ち（または引き分け）を目指す';

  @override
  String get resignLostGames => '敗勢なら投了する（時間切れまで放置しない）';

  @override
  String get temporaryInconvenience => 'しばらくご不便をおかけしますが';

  @override
  String get wishYouGreatGames => '今後も Lishogi ですばらしい対局を楽しまれるよう願っています。';

  @override
  String get thankYouForReading => '熟読ありがとう！';

  @override
  String get lifetimeScore => '通算成績';

  @override
  String get currentMatchScore => '現在のスコア';

  @override
  String get agreementAssistance => '私はいかなる場合も対局中に外部の力を借りないことに同意します（コンピューター、書籍、データベース、別の人物）。';

  @override
  String get agreementNice => '私は常に他のプレイヤーへの礼儀を守ることに同意します。';

  @override
  String get agreementAccount => '私は複数のアカウントを持たないことに同意します。';

  @override
  String get agreementPolicy => '私は Lishogi のすべてのポリシーに従うことに同意します。';

  @override
  String agreeWithX(String param) {
    return '$param に賛成';
  }

  @override
  String get searchOrStartNewDiscussion => '検索または新しいトピックを始める';

  @override
  String get edit => '編集';

  @override
  String get veryFastShogi => '超早指し';

  @override
  String get fastShogi => '早指し';

  @override
  String get puzzleDesc => '次の一手';

  @override
  String get important => '重要';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'ご質問の答えはすでに $param1 にあるかもしれません';
  }

  @override
  String get inTheFAQ => 'FAQ 内';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return '不正行為や不適切な行動の通報には $param1';
  }

  @override
  String get useTheReportForm => '通報フォームをお使いください';

  @override
  String toRequestSupport(String param1) {
    return 'サポートを求める時には $param1';
  }

  @override
  String get tryTheContactPage => '「連絡先」のページをご覧ください';

  @override
  String get thisTopicIsArchived => 'このトピックはすでにアーカイブ化されており返信はできません。';

  @override
  String joinTheTeamXToPost(String param1) {
    return '投稿するには $param1 に加入してください';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 チーム';
  }

  @override
  String get youCannotPostYetPlaySomeGames => '何局か指し終えるまで投稿はできません。対局をしよう！';

  @override
  String get subscribe => '投稿をフォロー';

  @override
  String get unsubscribe => '投稿のフォローをはずす';

  @override
  String get notationSystem => '表記方法';

  @override
  String get invadingPieces => '無効な駒';

  @override
  String get enteringKing => '入玉';

  @override
  String get totalImpasseValue => '合計点数';

  @override
  String get postGameStudy => '感想戦';

  @override
  String get postGameStudies => '感想戦の一覧';

  @override
  String get postGameStudyExplanation => '感想戦の研究はそれぞれのカテゴリでリスト化され、また直接再対局の提案や新しい対局を探せる。';

  @override
  String get postGameStudiesOfGame => 'この対局の感想戦';

  @override
  String get studyWithOpponent => '相手と研究する';

  @override
  String get studyOfPlayers => '研究相手';

  @override
  String get studyWith => '一緒に研究する：';

  @override
  String get optional => 'オプション';

  @override
  String get standardStudy => '通常の研究';

  @override
  String welcomeToX(String param) {
    return '$param へようこそ！';
  }

  @override
  String get hangOn => '待って！';

  @override
  String gameInProgressWithX(String param) {
    return '$param と進行中の対局があります。';
  }

  @override
  String get or => 'または';

  @override
  String get gameInProgressDescription => 'この対局が終わるまで、別の対局は開始できません。';

  @override
  String get challengeDeclined => '挑戦が拒否されました。';

  @override
  String get challengeAccepted => '挑戦を受けました';

  @override
  String get challengeCanceled => '挑戦がキャンセルされました';

  @override
  String get challengeCorrespondenceDescription => '通信将棋の挑戦は、このページを離れても有効なままです。';

  @override
  String get openChallenge => 'オープ挑戦';

  @override
  String get challengeDescription => '挑戦に参加するか、対局を観戦する';

  @override
  String challengeFromX(String param) {
    return '$paramからの挑戦';
  }

  @override
  String xChallengesY(String param1, String param2) {
    return '$param1 が $param2 に挑戦！';
  }

  @override
  String pressXtoFocus(String param) {
    return '$paramキーを押してフォーカスする';
  }

  @override
  String pressXtoSubmit(String param) {
    return '$param を押して送信';
  }

  @override
  String get clickGame => 'クリックして対局を再生・解析・議論しよう！';

  @override
  String get analyse => '解析';

  @override
  String get back => '戻る';

  @override
  String get preview => 'プレビュー';

  @override
  String get variantNotSupported => 'バリアントはサポートされていません。';

  @override
  String get readyToPlay => '準備完了';

  @override
  String get generalShogiDiscussionForum => '将棋一般のディスカッション';

  @override
  String get gameAnalysisForum => '棋譜解析';

  @override
  String get lishogiFeedbackForum => 'Lishogi のフィードバック';

  @override
  String get offTopicDiscussionForum => '雑談フォーラム';

  @override
  String get kickPlayer => '対局者を除外する';

  @override
  String get managePlayers => '対局者管理';

  @override
  String get notReversible => '不可逆的';

  @override
  String get shareMainlineUrl => '主手順のURLを共有する';

  @override
  String get tourCreated => '作成した大会';

  @override
  String get tourRecent => '最近対局した大会';

  @override
  String get tourFormat => '大会形式';

  @override
  String get tourUpcoming => '開催予定';

  @override
  String get bestResults => '最高成績';

  @override
  String get stats => '統計';

  @override
  String get dateStartedNewest => '開始日（新しい順）';

  @override
  String get timeAlmostUp => '残り時間わずか！';

  @override
  String gameAgainstX(String param) {
    return '$param との対局';
  }

  @override
  String get pageReload => 'ページをリロードする必要があります。';

  @override
  String get acceptPlayersStartSimul => '2人以上の対局者を承認したら、多面指しを開始できます。';

  @override
  String get acceptRandomCandidate => 'ランダムな参加希望者を承認する';

  @override
  String get simulIsFull => 'Full';

  @override
  String get exploreSiteAndHaveFun => 'サイトを探索して楽しんでください :)';

  @override
  String get hakoiriMusumeExplanation => '駒をスライドさせて、王様を盤の下の出口から脱出させよう。';

  @override
  String get startDate => '開始日';

  @override
  String get endDate => '終了日';

  @override
  String xJoinedTheGame(String param) {
    return '$paramが対局に参加しました';
  }

  @override
  String get connectingToTheGame => '対局に接続中';

  @override
  String bestMoveWasX(String param) {
    return '最善手は $param';
  }

  @override
  String get mateCreatedDescription => '詰みが避けられません';

  @override
  String get mateDelayedDescription => '最善の詰み手順ではありません';

  @override
  String get mateLostDescription => '必至の詰み手順を逃しました';

  @override
  String get dotSymbol => '。';

  @override
  String get colonSymbol => '：';

  @override
  String get tournamentCandidates => '大会参加希望者';

  @override
  String get kickedAndDeniedPlayers => '参加を拒否・追放された参加者';

  @override
  String get noPlayersJoinedYet => 'まだ参加者がいません';

  @override
  String get tourClosed => '募集終了';

  @override
  String get proMode => '厳格モード';

  @override
  String get proModeDescription => '違法手は即敗北となり、プリムーブ（相手の手番中に次の自分の手を入力する）は無効化されます。王手のハイライトは表示されず、使用できる駒のセットも限定されます。';

  @override
  String get icon => 'アイコン';

  @override
  String get online => 'オンライン';

  @override
  String get offline => 'オフライン';

  @override
  String get ranks => '段級位';

  @override
  String get youRankedUp => '昇級しました！';

  @override
  String get ranksAfterStable => '段級位は、レーティングが安定してから付与されます。';

  @override
  String get oneUrlPerLine => '1行につき1つのURL';

  @override
  String get translate => '翻訳';

  @override
  String get translationUnavailable => 'Translation unavailable';

  @override
  String get newPlayerIntro => 'Lishogiへようこそ。初めての方は、この簡単な案内で使い始め方やサイトでできることが分かります。';

  @override
  String get newPlayerRegisterCta => 'アカウントを作成してすべての機能を利用';

  @override
  String get newPlayerPreferences => '駒のデザイン、盤面、棋譜表記、効果音など、サイトの見た目や使い心地をカスタマイズできます。';

  @override
  String get newPlayerLearn => '各駒の動かし方や基本ルールを学び、ガイド付きレッスンで練習できます。';

  @override
  String get newPlayerPlayPeople => '他のプレイヤーとレート戦やカジュアル対局をしたり、友だちに挑戦できます。';

  @override
  String get newPlayerPlayAi => 'コンピューター相手に練習し、自分のレベルに合った難易度を選べます。';

  @override
  String get newPlayerTournaments => '他のプレイヤーと将棋大会に参加したり、自分で大会を開催できます。';

  @override
  String get newPlayerPuzzles => '将棋の詰将棋や局面問題を解いて実力を伸ばしましょう。';

  @override
  String get newPlayerStudies => 'コミュニティが作成した研究やレッスンを学べます。自分で作って共有することもできます。';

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
  String get tournamentIsStarting => 'トーナメント開始';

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
  String get topGames => 'トップ対局';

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
      other: '相手がいなくなりました。後 $count 秒で勝ちにできます。',
    );
    return '$_temp0';
  }

  @override
  String nbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 手',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の ブックマーク',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '順位は $count 分ごとに更新',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次の一手',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あなたと $count 局対局',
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
      other: '$count 局レート戦',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 勝',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 敗',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局進行中',
    );
    return '$_temp0';
  }

  @override
  String nbAdjourned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の封じ手対局',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒を与える',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count トーナメントポイント',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 研究',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レート戦 $count 局以上',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 レート戦 $count 局以上',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 のレート戦があと $count 局必要です',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局をインポート',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count フォロワー',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人をフォロー',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解答数のべ $count 回',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 局対局中',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最大: $count 文字',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 名をブロック',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のフォーラム投稿',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisMonth(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この 1 月の参加者 $count 人（$param2）。',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 言語で利用可能',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと $count 秒以内に初手を指してください',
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
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 手のプリムーブを保存',
    );
    return '$_temp0';
  }

  @override
  String nbCandidatePlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人の参加希望者',
    );
    return '$_temp0';
  }

  @override
  String nbAcceptedPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人の承認済み参加者',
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
  String get stormMoveToStart => '一手指すとスタート';

  @override
  String get stormPuzzlesSolved => '正解数';

  @override
  String get stormNewDailyHighscore => '今日のハイスコア更新！';

  @override
  String get stormNewWeeklyHighscore => '今週のハイスコア更新！';

  @override
  String get stormNewMonthlyHighscore => '今月のハイスコア更新！';

  @override
  String get stormNewAllTimeHighscore => '歴代のハイスコア更新！';

  @override
  String stormPreviousHighscoreWasX(String param) {
    return '以前のハイスコアは $param';
  }

  @override
  String get stormPlayAgain => 'もう一度プレイ';

  @override
  String stormHighscoreX(String param) {
    return 'ハイスコア：$param';
  }

  @override
  String get stormScore => 'スコア';

  @override
  String get stormMoves => '指し手';

  @override
  String get stormAccuracy => '精度';

  @override
  String get stormCombo => 'コンボ';

  @override
  String get stormTime => '時間';

  @override
  String get stormTimePerMove => '１手あたり時間';

  @override
  String get stormHighestSolved => '正解最高レート';

  @override
  String get stormPuzzlesPlayed => 'プレイした問題';

  @override
  String get stormNewRun => '新たなストーム（スペースキー）';

  @override
  String get stormEndRun => 'ストーム終了（Enter キー）';

  @override
  String get stormHighscores => 'ハイスコア';

  @override
  String get stormViewBestRuns => '最高記録を表示';

  @override
  String get stormBestRunOfDay => '日別最高';

  @override
  String get stormRuns => '実行済み';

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
      other: '$count 回',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$param2 を $count 回プレイ',
    );
    return '$_temp0';
  }

  @override
  String get streamerLishogiStreamers => 'Lishogi 配信者';

  @override
  String get studyPrivate => '非公開';

  @override
  String get studyMyStudies => '自分の研究';

  @override
  String get studyStudiesIContributeTo => '参加した研究';

  @override
  String get studyMyPublicStudies => '自分の公開研究';

  @override
  String get studyMyPrivateStudies => '自分の非公開研究';

  @override
  String get studyMyFavoriteStudies => 'お気に入りの研究';

  @override
  String get studyAllStudies => 'すべての研究';

  @override
  String studyStudiesCreatedByX(String param) {
    return '$param による研究';
  }

  @override
  String studyStudyByX(String param) {
    return '$param による将棋研究';
  }

  @override
  String get studyNoneYet => 'まだなし';

  @override
  String get studyHot => '注目';

  @override
  String get studyDateAddedNewest => '投稿日（新しい順）';

  @override
  String get studyDateAddedOldest => '投稿日（古い順）';

  @override
  String get studyRecentlyUpdated => '更新順';

  @override
  String get studyMostPopular => '人気順';

  @override
  String get studyAddNewChapter => '新たな章を追加';

  @override
  String get studyAddMembers => 'メンバーを追加する';

  @override
  String get studyInviteToTheStudy => 'この研究に招待する';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => '招待する相手は、あなたが知っていて参加したい人だけにしてください。';

  @override
  String get studySearchByUsername => 'ユーザー名で検索';

  @override
  String get studySpectator => '観戦者';

  @override
  String get studyContributor => '投稿参加者';

  @override
  String get studyKick => '追放';

  @override
  String get studyLeaveTheStudy => 'この研究から出る';

  @override
  String get studyYouAreNowAContributor => '参加者になりました';

  @override
  String get studyYouAreNowASpectator => '観戦者になりました';

  @override
  String get studyTags => 'タグ';

  @override
  String get studyLike => 'いいね';

  @override
  String get studyNewTag => '新しいタグ';

  @override
  String get studyCommentThisPosition => 'この局面にコメントする';

  @override
  String get studyCommentThisMove => 'この手にコメントする';

  @override
  String get studyAnnotateWithGlyphs => '記号で解説する';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => '章が短すぎて解析できません。';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'コンピューター解析をリクエストできるのは投稿参加者だけです。';

  @override
  String get studyGetAFullComputerAnalysis => '主手順についてサーバー上でのコンピューター解析を行なう。';

  @override
  String get studyMakeSureTheChapterIsComplete => '章が完成したか確認してください。解析の要請は 1 回だけです。';

  @override
  String get studyAnalysisRequestDeclined => 'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => '同期したメンバーは同じ局面に留まります';

  @override
  String get studyShareChanges => '変更を観戦者と共有し、サーバーに保存する';

  @override
  String get studyFirst => '最初';

  @override
  String get studyPrevious => '前';

  @override
  String get studyNext => '次';

  @override
  String get studyLast => '最後';

  @override
  String get studyShareAndExport => '共有とエクスポート';

  @override
  String get studyCloneStudy => '研究をコピー';

  @override
  String get studyChapterKif => '章の KIF';

  @override
  String get studyChapterCsa => '章の CSA';

  @override
  String get studyStudyUrl => '研究の URL';

  @override
  String get studyCurrentChapterUrl => '現在の章の URL';

  @override
  String get studyCurrentGameUrl => '現在の対局の URL';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => 'これをフォーラムにペーストすれば埋め込み表示できます';

  @override
  String get studyStartAtInitialPosition => '開始局面から';

  @override
  String studyStartAtX(String param) {
    return '$param に開始';
  }

  @override
  String get studyEmbedInYourWebsite => '自分のウェブサイト／ブログに埋め込む';

  @override
  String get studyReadMoreAboutEmbedding => '埋め込み（embedding）の説明を読む';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => '埋め込みできるのは公開研究だけです！';

  @override
  String get studyOpen => '開く';

  @override
  String get studyStudyNotFound => '研究が見つかりません';

  @override
  String get studyEditChapter => '章を編集';

  @override
  String get studyNewChapter => '新しい章';

  @override
  String get studyOrientation => '盤の上下';

  @override
  String get studyAnalysisMode => '解析モード';

  @override
  String get studyPinnedChapterComment => '章の優先表示コメント';

  @override
  String get studySaveChapter => '章を保存';

  @override
  String get studyClearAnnotations => '注釈をクリア';

  @override
  String get studyDeleteChapter => '章を削除';

  @override
  String get studyDeleteThisChapter => 'ほんとうに削除しますか？　戻せませんよ！';

  @override
  String get studyClearAllCommentsInThisChapter => 'この章のコメントと図形をすべて削除しますか？';

  @override
  String get studyRightUnderTheBoard => '盤のすぐ下に';

  @override
  String get studyNoPinnedComment => 'なし';

  @override
  String get studyNormalAnalysis => '通常解析';

  @override
  String get studyHideNextMoves => '次の手順をかくす';

  @override
  String get studyInteractiveLesson => '対話形式のレッスン';

  @override
  String studyChapterX(String param) {
    return '章 $param';
  }

  @override
  String get studyEmpty => '空白';

  @override
  String get studyStartFromInitialPosition => '開始局面から';

  @override
  String get studyEditor => 'エディタ';

  @override
  String get studyStartFromCustomPosition => '指定した局面から';

  @override
  String get studyLoadAGameByUrl => '棋譜を URL で読み込み';

  @override
  String get studyLoadAPositionFromSfen => 'SFENから局面を読み込み';

  @override
  String get studyAutomatic => '自動';

  @override
  String get studyUrlOfTheGame => '対局棋譜の URL、１行に一つ';

  @override
  String studyLoadAGameFromX(String param1) {
    return '$param1 から対局を読み込み';
  }

  @override
  String get studyCreateChapter => '章を作成';

  @override
  String get studyCreateStudy => '研究を作成';

  @override
  String get studyEditStudy => '研究を編集';

  @override
  String get studyVisibility => '公開範囲';

  @override
  String get studyPublic => '公開';

  @override
  String get studyUnlisted => '非公開';

  @override
  String get studyInviteOnly => '招待のみ';

  @override
  String get studyAllowCloning => 'コピーの許可';

  @override
  String get studyNobody => '不許可';

  @override
  String get studyOnlyMe => '自分のみ';

  @override
  String get studyContributors => '参加者のみ';

  @override
  String get studyMembers => 'メンバー';

  @override
  String get studyEveryone => '全員';

  @override
  String get studyEnableSync => '同期';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => '同期する＝全員が同じ局面を見る';

  @override
  String get studyNoLetPeopleBrowseFreely => '同期しない＝各人が自由に閲覧';

  @override
  String get studyStart => '開始';

  @override
  String get studyClearChat => 'チャットを消去';

  @override
  String get studyDeleteTheStudyChatHistory => 'ほんとうに削除しますか？　戻せませんよ！';

  @override
  String get studyDeleteStudy => '研究を削除';

  @override
  String get studyDeleteTheEntireStudy => 'ほんとうに削除しますか？　戻せませんよ！';

  @override
  String get studyWhereDoYouWantToStudyThat => 'どこで研究しますか？';

  @override
  String get studyStudyTopics => '研究トピック';

  @override
  String get studyTopicsDescription => '研究を整理するためのトピック';

  @override
  String get studyMyTopics => '自分のトピック';

  @override
  String get studyPopularTopics => '人気のトピック';

  @override
  String get studyManageTopics => 'トピック管理';

  @override
  String get studyStartTag => '開始';

  @override
  String get studyEndTag => '終了';

  @override
  String get studySiteTag => '場所';

  @override
  String get studyEventTag => 'イベント';

  @override
  String get studyTimeControlTag => '持ち時間';

  @override
  String studyXTeamTag(String param) {
    return '$paramのチーム';
  }

  @override
  String get studyOpeningTag => '戦型';

  @override
  String get studyProblemNameTag => '作品名';

  @override
  String get studyProblemIdTag => '作品番号';

  @override
  String get studyDateOfPublicationTag => '発表年月';

  @override
  String get studyComposerTag => '作者';

  @override
  String get studyPublicationTag => '発表誌';

  @override
  String get studyCollectionTag => '出典';

  @override
  String get studyLengthTag => '手数';

  @override
  String get studyPrizeTag => '受賞';

  @override
  String get studyInitHelp => 'プレイヤーが初手を見つけられるよう、コメントでサポートしてください。';

  @override
  String get studyIntroGamebook => 'コメントで棋書（ゲームブック）を紹介してください。';

  @override
  String get studyPutFirstMove => '相手の初手を盤上に置いてください。';

  @override
  String get studyExplainMove => '相手の指し手を解説し、コメントでプレイヤーが次の一手を見つけられるようサポートしてください。';

  @override
  String get studyReflectOnMove => 'プレイヤーの正しい手についてコメントで振り返ることができます。空欄のままにすると次の手に進みます。';

  @override
  String get studyVariationMoves => 'なぜ特定の他の手が悪いのかを説明するために、変化手順を追加してください。';

  @override
  String get studyExplainWrongMove => 'この手が悪い理由をコメントで説明してください。';

  @override
  String get studyOrPromote => '正しい手であれば、本筋として登録してください。';

  @override
  String get studyOtherMove => '他の誤った手が指された場合：';

  @override
  String get studyExplainAllWrong => '他のすべての手がなぜ悪いのかを説明してください。';

  @override
  String get studyHintOnDemand => '任意の、プレイヤー向けの必要時ヒント：';

  @override
  String get studyPlayerTip => 'プレイヤーが正しい手を見つけられるようにヒントを与えてください。';

  @override
  String get studyPlayQuestion => 'この局面であなたならどの手を指しますか？';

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
      other: '$count 章',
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
      other: '$count 人のメンバー',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => '2 要素認証';

  @override
  String get tfaAuthenticationCode => '認証コード';

  @override
  String get tfaOpenAppToViewCode => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';
}
