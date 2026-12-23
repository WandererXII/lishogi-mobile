import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'l10n_af.dart';
import 'l10n_ar.dart';
import 'l10n_be.dart';
import 'l10n_ca.dart';
import 'l10n_cs.dart';
import 'l10n_da.dart';
import 'l10n_de.dart';
import 'l10n_el.dart';
import 'l10n_en.dart';
import 'l10n_es.dart';
import 'l10n_fa.dart';
import 'l10n_fi.dart';
import 'l10n_fr.dart';
import 'l10n_gl.dart';
import 'l10n_he.dart';
import 'l10n_hi.dart';
import 'l10n_hu.dart';
import 'l10n_id.dart';
import 'l10n_it.dart';
import 'l10n_ja.dart';
import 'l10n_ko.dart';
import 'l10n_lt.dart';
import 'l10n_nb.dart';
import 'l10n_nl.dart';
import 'l10n_pl.dart';
import 'l10n_pt.dart';
import 'l10n_ro.dart';
import 'l10n_ru.dart';
import 'l10n_sr.dart';
import 'l10n_sv.dart';
import 'l10n_th.dart';
import 'l10n_tl.dart';
import 'l10n_tr.dart';
import 'l10n_uk.dart';
import 'l10n_vi.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('af'),
    Locale('ar'),
    Locale('be'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en', 'US'),
    Locale('es'),
    Locale('fa'),
    Locale('fi'),
    Locale('fr'),
    Locale('gl'),
    Locale('he'),
    Locale('hi'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('lt'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sr'),
    Locale('sv'),
    Locale('th'),
    Locale('tl'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW')
  ];

  /// No description provided for @mobileAbortTraining.
  ///
  /// In en, this message translates to:
  /// **'Abort training'**
  String get mobileAbortTraining;

  /// No description provided for @mobileAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get mobileAbout;

  /// No description provided for @mobileAcceptRematch.
  ///
  /// In en, this message translates to:
  /// **'Accept rematch'**
  String get mobileAcceptRematch;

  /// No description provided for @mobileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get mobileAccount;

  /// No description provided for @mobileAccountPreferences.
  ///
  /// In en, this message translates to:
  /// **'Account preferences'**
  String get mobileAccountPreferences;

  /// No description provided for @mobileAccountPreferencesHelp.
  ///
  /// In en, this message translates to:
  /// **'These preferences are applied to your Lishogi account and will be used across all devices.'**
  String get mobileAccountPreferencesHelp;

  /// No description provided for @mobileAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get mobileAddAccount;

  /// No description provided for @mobileAddToStudy.
  ///
  /// In en, this message translates to:
  /// **'Add to study'**
  String get mobileAddToStudy;

  /// No description provided for @mobileAllGames.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get mobileAllGames;

  /// No description provided for @mobileAllowTakebacksAndHints.
  ///
  /// In en, this message translates to:
  /// **'Allow takebacks and hints'**
  String get mobileAllowTakebacksAndHints;

  /// No description provided for @mobileAmoledBlack.
  ///
  /// In en, this message translates to:
  /// **'Amoled black'**
  String get mobileAmoledBlack;

  /// No description provided for @mobileAnalyseImport.
  ///
  /// In en, this message translates to:
  /// **'Open on the analysis board'**
  String get mobileAnalyseImport;

  /// No description provided for @mobileAppLogs.
  ///
  /// In en, this message translates to:
  /// **'App logs'**
  String get mobileAppLogs;

  /// No description provided for @mobileAreYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get mobileAreYouSure;

  /// No description provided for @mobileBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Background image'**
  String get mobileBackgroundImage;

  /// No description provided for @mobileBlindfold.
  ///
  /// In en, this message translates to:
  /// **'Blindfold'**
  String get mobileBlindfold;

  /// No description provided for @mobileBoardHighlights.
  ///
  /// In en, this message translates to:
  /// **'Board highlights (last move and check)'**
  String get mobileBoardHighlights;

  /// No description provided for @mobileBoardPositionLandscape.
  ///
  /// In en, this message translates to:
  /// **'Board position in landscape mode'**
  String get mobileBoardPositionLandscape;

  /// No description provided for @mobileBoardReset.
  ///
  /// In en, this message translates to:
  /// **'Reset colours to default'**
  String get mobileBoardReset;

  /// No description provided for @mobileBoardSettings.
  ///
  /// In en, this message translates to:
  /// **'Board settings'**
  String get mobileBoardSettings;

  /// No description provided for @mobileBotCannotChat.
  ///
  /// In en, this message translates to:
  /// **'Bot accounts cannot send nor receive messages.'**
  String get mobileBotCannotChat;

  /// No description provided for @mobileCalculatingMoves.
  ///
  /// In en, this message translates to:
  /// **'Calculating moves...'**
  String get mobileCalculatingMoves;

  /// No description provided for @mobileCanBeDisabledDuringGame.
  ///
  /// In en, this message translates to:
  /// **'Can be disabled during a game with the board menu'**
  String get mobileCanBeDisabledDuringGame;

  /// No description provided for @mobileCancelRematchOffer.
  ///
  /// In en, this message translates to:
  /// **'Cancel rematch offer'**
  String get mobileCancelRematchOffer;

  /// No description provided for @mobileCancelTakebackOffer.
  ///
  /// In en, this message translates to:
  /// **'Cancel takeback offer'**
  String get mobileCancelTakebackOffer;

  /// No description provided for @mobileCannotFilterByUnstableRating.
  ///
  /// In en, this message translates to:
  /// **'It is not possible to filter by rating because your rating is not stable.\nPlaying rated games will increase stability.'**
  String get mobileCannotFilterByUnstableRating;

  /// No description provided for @mobileChallengeCreated.
  ///
  /// In en, this message translates to:
  /// **'Challenge created: You will be notified when the game starts.\nYou can access it from the home tab.'**
  String get mobileChallengeCreated;

  /// No description provided for @mobileChallengeDeclineCasual.
  ///
  /// In en, this message translates to:
  /// **'Please send me a casual challenge instead.'**
  String get mobileChallengeDeclineCasual;

  /// No description provided for @mobileChallengeDeclineGeneric.
  ///
  /// In en, this message translates to:
  /// **'I\'m not accepting challenges at the moment.'**
  String get mobileChallengeDeclineGeneric;

  /// No description provided for @mobileChallengeDeclineLater.
  ///
  /// In en, this message translates to:
  /// **'This is not the right time for me, please ask again later.'**
  String get mobileChallengeDeclineLater;

  /// No description provided for @mobileChallengeDeclineNoBot.
  ///
  /// In en, this message translates to:
  /// **'I\'m not accepting challenges from bots.'**
  String get mobileChallengeDeclineNoBot;

  /// No description provided for @mobileChallengeDeclineOnlyBot.
  ///
  /// In en, this message translates to:
  /// **'I\'m only accepting challenges from bots.'**
  String get mobileChallengeDeclineOnlyBot;

  /// No description provided for @mobileChallengeDeclineRated.
  ///
  /// In en, this message translates to:
  /// **'Please send me a rated challenge instead.'**
  String get mobileChallengeDeclineRated;

  /// No description provided for @mobileChallengeDeclineStandard.
  ///
  /// In en, this message translates to:
  /// **'I\'m not accepting variant challenges right now.'**
  String get mobileChallengeDeclineStandard;

  /// No description provided for @mobileChallengeDeclineTimeControl.
  ///
  /// In en, this message translates to:
  /// **'I\'m not accepting challenges with this time control.'**
  String get mobileChallengeDeclineTimeControl;

  /// No description provided for @mobileChallengeDeclineTooFast.
  ///
  /// In en, this message translates to:
  /// **'This time control is too fast for me, please challenge again with a slower game.'**
  String get mobileChallengeDeclineTooFast;

  /// No description provided for @mobileChallengeDeclineTooSlow.
  ///
  /// In en, this message translates to:
  /// **'This time control is too slow for me, please challenge again with a faster game.'**
  String get mobileChallengeDeclineTooSlow;

  /// No description provided for @mobileChallengeDeclineVariant.
  ///
  /// In en, this message translates to:
  /// **'I\'m not willing to play this variant right now.'**
  String get mobileChallengeDeclineVariant;

  /// No description provided for @mobileChallengeFromPosition.
  ///
  /// In en, this message translates to:
  /// **'Challenge from position'**
  String get mobileChallengeFromPosition;

  /// No description provided for @mobileChallengeX.
  ///
  /// In en, this message translates to:
  /// **'Challenge {param}'**
  String mobileChallengeX(String param);

  /// No description provided for @mobileChapterMoves.
  ///
  /// In en, this message translates to:
  /// **'Chapter moves (USI)'**
  String get mobileChapterMoves;

  /// No description provided for @mobileChapterName.
  ///
  /// In en, this message translates to:
  /// **'Chapter Name'**
  String get mobileChapterName;

  /// No description provided for @mobileChooseCustomBackground.
  ///
  /// In en, this message translates to:
  /// **'Choose a custom background'**
  String get mobileChooseCustomBackground;

  /// No description provided for @mobileClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get mobileClearButton;

  /// No description provided for @mobileClearMoves.
  ///
  /// In en, this message translates to:
  /// **'Clear moves'**
  String get mobileClearMoves;

  /// No description provided for @mobileCloseAccountForeverLabel.
  ///
  /// In en, this message translates to:
  /// **'Close forever: make it impossible to reopen'**
  String get mobileCloseAccountForeverLabel;

  /// No description provided for @mobileCloseAccountForeverWarning.
  ///
  /// In en, this message translates to:
  /// **'Prevent reopening the account later. If you tick this box, even administrators will be unable to reopen your account at your request.'**
  String get mobileCloseAccountForeverWarning;

  /// No description provided for @mobileCloseYourAccount.
  ///
  /// In en, this message translates to:
  /// **'close your account'**
  String get mobileCloseYourAccount;

  /// No description provided for @mobileCollapseVariations.
  ///
  /// In en, this message translates to:
  /// **'Collapse variations'**
  String get mobileCollapseVariations;

  /// No description provided for @mobileColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get mobileColorBlue;

  /// No description provided for @mobileColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get mobileColorGreen;

  /// No description provided for @mobileColorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get mobileColorRed;

  /// No description provided for @mobileColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get mobileColorYellow;

  /// No description provided for @mobileComputerAnalysisDisabled.
  ///
  /// In en, this message translates to:
  /// **'Computer analysis disabled'**
  String get mobileComputerAnalysisDisabled;

  /// No description provided for @mobileConversationBlocked.
  ///
  /// In en, this message translates to:
  /// **'This conversation is blocked.'**
  String get mobileConversationBlocked;

  /// No description provided for @mobileCoordinatesFindSquare.
  ///
  /// In en, this message translates to:
  /// **'Find square'**
  String get mobileCoordinatesFindSquare;

  /// No description provided for @mobileCoordinatesNameSquare.
  ///
  /// In en, this message translates to:
  /// **'Name square'**
  String get mobileCoordinatesNameSquare;

  /// No description provided for @mobileCoordinatesYouHaveThirtySeconds.
  ///
  /// In en, this message translates to:
  /// **'You have 30 seconds to correctly map as many squares as possible!'**
  String get mobileCoordinatesYouHaveThirtySeconds;

  /// No description provided for @mobileCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get mobileCopied;

  /// No description provided for @mobileCopyMainLine.
  ///
  /// In en, this message translates to:
  /// **'Copy main line (USI)'**
  String get mobileCopyMainLine;

  /// No description provided for @mobileCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get mobileCopyToClipboard;

  /// No description provided for @mobileCopyVariation.
  ///
  /// In en, this message translates to:
  /// **'Copy variation (USI)'**
  String get mobileCopyVariation;

  /// No description provided for @mobileCorrespondenceClearSavedMove.
  ///
  /// In en, this message translates to:
  /// **'Clear saved move'**
  String get mobileCorrespondenceClearSavedMove;

  /// No description provided for @mobileCorrespondenceGameUpdates.
  ///
  /// In en, this message translates to:
  /// **'Correspondence game updates'**
  String get mobileCorrespondenceGameUpdates;

  /// No description provided for @mobileCustomizeButton.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get mobileCustomizeButton;

  /// No description provided for @mobileCustomizeHomeTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: You can add more widgets to the Home Screen or remove those you don\'t need!'**
  String get mobileCustomizeHomeTip;

  /// No description provided for @mobileCustomizeHomeTipDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get mobileCustomizeHomeTipDismiss;

  /// No description provided for @mobileDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get mobileDangerZone;

  /// No description provided for @mobileDeclineRematch.
  ///
  /// In en, this message translates to:
  /// **'Decline rematch'**
  String get mobileDeclineRematch;

  /// No description provided for @mobileDeleteAccountConfirmText.
  ///
  /// In en, this message translates to:
  /// **'I understand that deleted accounts aren\'t recoverable'**
  String get mobileDeleteAccountConfirmText;

  /// No description provided for @mobileDeleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Once you delete your account, it\'s removed from Lishogi and our administrators won\'t be able to bring it back for you.'**
  String get mobileDeleteAccountWarning;

  /// No description provided for @mobileDeleteAllLogsConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete all logs?'**
  String get mobileDeleteAllLogsConfirmation;

  /// No description provided for @mobileDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get mobileDeleteConversation;

  /// No description provided for @mobileDeleteConversationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this conversation?'**
  String get mobileDeleteConversationConfirm;

  /// No description provided for @mobileDeleteYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get mobileDeleteYourAccount;

  /// No description provided for @mobileDimBoard.
  ///
  /// In en, this message translates to:
  /// **'Dim board in dark mode'**
  String get mobileDimBoard;

  /// No description provided for @mobileDimBoardHint.
  ///
  /// In en, this message translates to:
  /// **'Not available while “{param}” is on'**
  String mobileDimBoardHint(String param);

  /// No description provided for @mobileDisplayModeCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get mobileDisplayModeCompact;

  /// No description provided for @mobileDisplayModeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get mobileDisplayModeDetailed;

  /// No description provided for @mobileDownloadAnnotated.
  ///
  /// In en, this message translates to:
  /// **'Download annotated'**
  String get mobileDownloadAnnotated;

  /// No description provided for @mobileDownloadMyGames.
  ///
  /// In en, this message translates to:
  /// **'Download my games'**
  String get mobileDownloadMyGames;

  /// No description provided for @mobileDownloadRaw.
  ///
  /// In en, this message translates to:
  /// **'Download raw'**
  String get mobileDownloadRaw;

  /// No description provided for @mobileDoYouAcceptChallenge.
  ///
  /// In en, this message translates to:
  /// **'Do you accept the challenge?'**
  String get mobileDoYouAcceptChallenge;

  /// No description provided for @mobileDrawRate.
  ///
  /// In en, this message translates to:
  /// **'Draw rate'**
  String get mobileDrawRate;

  /// No description provided for @mobileEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get mobileEnable;

  /// No description provided for @mobileEngineDescription.
  ///
  /// In en, this message translates to:
  /// **'Free and open source engine for shogi and many other board games.'**
  String get mobileEngineDescription;

  /// No description provided for @mobileEngineSettings.
  ///
  /// In en, this message translates to:
  /// **'Engine settings'**
  String get mobileEngineSettings;

  /// No description provided for @mobileEvenGame.
  ///
  /// In en, this message translates to:
  /// **'Even game'**
  String get mobileEvenGame;

  /// No description provided for @mobileFeedbackButton.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get mobileFeedbackButton;

  /// No description provided for @mobileFetchPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Tap to fetch new puzzles.'**
  String get mobileFetchPuzzles;

  /// No description provided for @mobileFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get mobileFilters;

  /// No description provided for @mobileFlipClock.
  ///
  /// In en, this message translates to:
  /// **'Flip clock'**
  String get mobileFlipClock;

  /// No description provided for @mobileFlipPiecesAfterMove.
  ///
  /// In en, this message translates to:
  /// **'Flip pieces and opponent info after move'**
  String get mobileFlipPiecesAfterMove;

  /// No description provided for @mobileFollowUs.
  ///
  /// In en, this message translates to:
  /// **'To get updates, follow us on social media.'**
  String get mobileFollowUs;

  /// No description provided for @mobileGameAsGIF.
  ///
  /// In en, this message translates to:
  /// **'Game as GIF'**
  String get mobileGameAsGIF;

  /// No description provided for @mobileGameInformation.
  ///
  /// In en, this message translates to:
  /// **'Game information'**
  String get mobileGameInformation;

  /// No description provided for @mobileGetFeedbackOnMoves.
  ///
  /// In en, this message translates to:
  /// **'Get feedback on your moves'**
  String get mobileGetFeedbackOnMoves;

  /// No description provided for @mobileGoodDay.
  ///
  /// In en, this message translates to:
  /// **'Good day, {param}'**
  String mobileGoodDay(String param);

  /// No description provided for @mobileGoodDayWithoutName.
  ///
  /// In en, this message translates to:
  /// **'Good day'**
  String get mobileGoodDayWithoutName;

  /// No description provided for @mobileGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {param}'**
  String mobileGoodEvening(String param);

  /// No description provided for @mobileGoodEveningWithoutName.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get mobileGoodEveningWithoutName;

  /// No description provided for @mobileGoodMoveButThereIsBetter.
  ///
  /// In en, this message translates to:
  /// **'Good move, but there\'s better'**
  String get mobileGoodMoveButThereIsBetter;

  /// No description provided for @mobileGoOnlineForPuzzles.
  ///
  /// In en, this message translates to:
  /// **'No more puzzles. Go online to get more.'**
  String get mobileGoOnlineForPuzzles;

  /// No description provided for @mobileHello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get mobileHello;

  /// No description provided for @mobileHideEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Hide evaluation'**
  String get mobileHideEvaluation;

  /// No description provided for @mobileHomeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get mobileHomeTab;

  /// No description provided for @mobileHttpLogs.
  ///
  /// In en, this message translates to:
  /// **'Network logs'**
  String get mobileHttpLogs;

  /// No description provided for @mobileInlineNotation.
  ///
  /// In en, this message translates to:
  /// **'Inline notation'**
  String get mobileInlineNotation;

  /// No description provided for @mobileInvalidGame.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid position or game.'**
  String get mobileInvalidGame;

  /// No description provided for @mobileKidModeIsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Kid mode is enabled.'**
  String get mobileKidModeIsEnabled;

  /// No description provided for @mobileLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get mobileLess;

  /// No description provided for @mobileLoadPosition.
  ///
  /// In en, this message translates to:
  /// **'Load position'**
  String get mobileLoadPosition;

  /// No description provided for @mobileLocalDatabaseSize.
  ///
  /// In en, this message translates to:
  /// **'Local database size'**
  String get mobileLocalDatabaseSize;

  /// No description provided for @mobileManagedAccountCannotBeClosed.
  ///
  /// In en, this message translates to:
  /// **'Your account is managed, and cannot be closed.'**
  String get mobileManagedAccountCannotBeClosed;

  /// No description provided for @mobileMoveOnRelease.
  ///
  /// In en, this message translates to:
  /// **'Move on release'**
  String get mobileMoveOnRelease;

  /// No description provided for @mobileMoveOnReleaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When moving a piece by tapping, the move is made when you lift your finger, letting you slide to change the destination square.'**
  String get mobileMoveOnReleaseSubtitle;

  /// No description provided for @mobileMovesCopied.
  ///
  /// In en, this message translates to:
  /// **'Moves copied.'**
  String get mobileMovesCopied;

  /// No description provided for @mobileMustBeLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to view this page.'**
  String get mobileMustBeLoggedIn;

  /// No description provided for @mobileNbOfflinePuzzles.
  ///
  /// In en, this message translates to:
  /// **'Offline puzzles'**
  String get mobileNbOfflinePuzzles;

  /// No description provided for @mobileNewDirectMessage.
  ///
  /// In en, this message translates to:
  /// **'New direct message'**
  String get mobileNewDirectMessage;

  /// No description provided for @mobileNewGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get mobileNewGame;

  /// No description provided for @mobileNextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get mobileNextChapter;

  /// No description provided for @mobileNextGame.
  ///
  /// In en, this message translates to:
  /// **'Go to the next game'**
  String get mobileNextGame;

  /// No description provided for @mobileNextMistake.
  ///
  /// In en, this message translates to:
  /// **'Next mistake'**
  String get mobileNextMistake;

  /// No description provided for @mobileNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get mobileNoInternet;

  /// No description provided for @mobileNoMessagesFromX.
  ///
  /// In en, this message translates to:
  /// **'{param} doesn’t accept new messages.'**
  String mobileNoMessagesFromX(String param);

  /// No description provided for @mobileNoPracticeClock.
  ///
  /// In en, this message translates to:
  /// **'Practice mode is played without a clock.'**
  String get mobileNoPracticeClock;

  /// No description provided for @mobileNoPuzzlesToReplay.
  ///
  /// In en, this message translates to:
  /// **'No more puzzles to replay.'**
  String get mobileNoPuzzlesToReplay;

  /// No description provided for @mobileNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get mobileNoSearchResults;

  /// No description provided for @mobileNotFollowingAnyUser.
  ///
  /// In en, this message translates to:
  /// **'You are not following any users.'**
  String get mobileNotFollowingAnyUser;

  /// No description provided for @mobileNothingToSeeHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing to see here at the moment.'**
  String get mobileNothingToSeeHere;

  /// No description provided for @mobileOkButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get mobileOkButton;

  /// No description provided for @mobileOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get mobileOngoing;

  /// No description provided for @mobileOnlyExistingConversations.
  ///
  /// In en, this message translates to:
  /// **'Only existing conversations'**
  String get mobileOnlyExistingConversations;

  /// No description provided for @mobileOrLetYourOpponentScanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Or let your opponent scan this QR code'**
  String get mobileOrLetYourOpponentScanQrCode;

  /// No description provided for @mobileOverTheBoard.
  ///
  /// In en, this message translates to:
  /// **'Over the board'**
  String get mobileOverTheBoard;

  /// No description provided for @mobilePasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get mobilePasteFromClipboard;

  /// No description provided for @mobilePasteGameHere.
  ///
  /// In en, this message translates to:
  /// **'Paste a position (SFEN) or moves (USI), for example:'**
  String get mobilePasteGameHere;

  /// No description provided for @mobilePasteSfenHere.
  ///
  /// In en, this message translates to:
  /// **'Paste the SFEN text here'**
  String get mobilePasteSfenHere;

  /// No description provided for @mobilePerfShortCorrespondence.
  ///
  /// In en, this message translates to:
  /// **'Corresp.'**
  String get mobilePerfShortCorrespondence;

  /// No description provided for @mobilePerfShortPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle'**
  String get mobilePerfShortPuzzle;

  /// No description provided for @mobilePlayerJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined the game'**
  String get mobilePlayerJoined;

  /// No description provided for @mobilePlayerLeft.
  ///
  /// In en, this message translates to:
  /// **'Left the game'**
  String get mobilePlayerLeft;

  /// No description provided for @mobilePlayersMatchingSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Players with \"{param}\"'**
  String mobilePlayersMatchingSearchTerm(String param);

  /// No description provided for @mobilePositionLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get mobilePositionLeft;

  /// No description provided for @mobilePositionRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get mobilePositionRight;

  /// No description provided for @mobilePracticeMode.
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get mobilePracticeMode;

  /// No description provided for @mobilePracticeSettings.
  ///
  /// In en, this message translates to:
  /// **'Practice settings'**
  String get mobilePracticeSettings;

  /// No description provided for @mobilePrefMagnifyDraggedPiece.
  ///
  /// In en, this message translates to:
  /// **'Magnify dragged piece'**
  String get mobilePrefMagnifyDraggedPiece;

  /// No description provided for @mobilePreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get mobilePreviousPage;

  /// No description provided for @mobilePuzzleDownVote.
  ///
  /// In en, this message translates to:
  /// **'Bad puzzle!'**
  String get mobilePuzzleDownVote;

  /// No description provided for @mobilePuzzleHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review your past puzzle attempts.'**
  String get mobilePuzzleHistoryDescription;

  /// No description provided for @mobilePuzzleNoPuzzlesToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show, go play some puzzles first!'**
  String get mobilePuzzleNoPuzzlesToShow;

  /// No description provided for @mobilePuzzlesTab.
  ///
  /// In en, this message translates to:
  /// **'Puzzles'**
  String get mobilePuzzlesTab;

  /// No description provided for @mobilePuzzleStormConfirmEndRun.
  ///
  /// In en, this message translates to:
  /// **'Do you want to end this run?'**
  String get mobilePuzzleStormConfirmEndRun;

  /// No description provided for @mobilePuzzleStormFilterNothingToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show, please change the filters'**
  String get mobilePuzzleStormFilterNothingToShow;

  /// No description provided for @mobilePuzzleStormNothingToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show. Play some runs of Tsume Storm.'**
  String get mobilePuzzleStormNothingToShow;

  /// No description provided for @mobilePuzzleStormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Solve as many puzzles as possible in 3 minutes.'**
  String get mobilePuzzleStormSubtitle;

  /// No description provided for @mobilePuzzleThemesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the theme of your puzzles.'**
  String get mobilePuzzleThemesSubtitle;

  /// No description provided for @mobilePuzzleUpVote.
  ///
  /// In en, this message translates to:
  /// **'Great puzzle!'**
  String get mobilePuzzleUpVote;

  /// No description provided for @mobileQuickPairing.
  ///
  /// In en, this message translates to:
  /// **'Quick pairing'**
  String get mobileQuickPairing;

  /// No description provided for @mobileRecentGames.
  ///
  /// In en, this message translates to:
  /// **'Recent games'**
  String get mobileRecentGames;

  /// No description provided for @mobileRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get mobileRecentSearches;

  /// No description provided for @mobileRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get mobileRemoveBookmark;

  /// No description provided for @mobileReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get mobileReport;

  /// No description provided for @mobileResignAsX.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to resign as {param}?'**
  String mobileResignAsX(String param);

  /// No description provided for @mobileResignTheGame.
  ///
  /// In en, this message translates to:
  /// **'Resign the game'**
  String get mobileResignTheGame;

  /// No description provided for @mobileResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get mobileResult;

  /// No description provided for @mobileResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get mobileResume;

  /// No description provided for @mobileSearchTime.
  ///
  /// In en, this message translates to:
  /// **'Search time'**
  String get mobileSearchTime;

  /// No description provided for @mobileSearchTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Set time to evaluate fresh positions'**
  String get mobileSearchTimeDescription;

  /// No description provided for @mobileSelectAStudy.
  ///
  /// In en, this message translates to:
  /// **'Select a study'**
  String get mobileSelectAStudy;

  /// No description provided for @mobileServerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Server analysis'**
  String get mobileServerAnalysis;

  /// No description provided for @mobileServerDown.
  ///
  /// In en, this message translates to:
  /// **'Lishogi is down. We expect to be back very soon. Thanks for your patience.'**
  String get mobileServerDown;

  /// No description provided for @mobileServerMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Lishogi is undergoing scheduled maintenance. We expect to be back very soon.'**
  String get mobileServerMaintenance;

  /// No description provided for @mobileSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired, please sign in again.'**
  String get mobileSessionExpired;

  /// No description provided for @mobileSettingsClockPosition.
  ///
  /// In en, this message translates to:
  /// **'Clock position'**
  String get mobileSettingsClockPosition;

  /// No description provided for @mobileSettingsCustomBackgroundPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get mobileSettingsCustomBackgroundPresets;

  /// No description provided for @mobileSettingsDraggedPieceTarget.
  ///
  /// In en, this message translates to:
  /// **'Dragged piece target'**
  String get mobileSettingsDraggedPieceTarget;

  /// No description provided for @mobileSettingsDraggedTargetCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get mobileSettingsDraggedTargetCircle;

  /// No description provided for @mobileSettingsDraggedTargetSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get mobileSettingsDraggedTargetSquare;

  /// No description provided for @mobileSettingsDrawnShapeColor.
  ///
  /// In en, this message translates to:
  /// **'Drawn shape color'**
  String get mobileSettingsDrawnShapeColor;

  /// No description provided for @mobileSettingsDrawnShapeColorHelp.
  ///
  /// In en, this message translates to:
  /// **'This color is used for shapes drawn by hand using two fingers.'**
  String get mobileSettingsDrawnShapeColorHelp;

  /// No description provided for @mobileSettingsHomeWidgets.
  ///
  /// In en, this message translates to:
  /// **'Home widgets'**
  String get mobileSettingsHomeWidgets;

  /// No description provided for @mobileSettingsImmersiveMode.
  ///
  /// In en, this message translates to:
  /// **'Immersive mode'**
  String get mobileSettingsImmersiveMode;

  /// No description provided for @mobileSettingsImmersiveModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide system UI while playing. Use this if you are bothered by the system\'s navigation gestures at the edges of the screen. Applies to game and puzzle screens.'**
  String get mobileSettingsImmersiveModeSubtitle;

  /// No description provided for @mobileSettingsPickAnImage.
  ///
  /// In en, this message translates to:
  /// **'Pick an image'**
  String get mobileSettingsPickAnImage;

  /// No description provided for @mobileSettingsPickAnImageBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur the image'**
  String get mobileSettingsPickAnImageBlur;

  /// No description provided for @mobileSettingsPickAnImageHelp.
  ///
  /// In en, this message translates to:
  /// **'Custom background works only in dark mode. A dark image is recommended.'**
  String get mobileSettingsPickAnImageHelp;

  /// No description provided for @mobileSettingsPickAnImageHideBoard.
  ///
  /// In en, this message translates to:
  /// **'Hide board'**
  String get mobileSettingsPickAnImageHideBoard;

  /// No description provided for @mobileSettingsPickAnImageShowBoard.
  ///
  /// In en, this message translates to:
  /// **'Show board'**
  String get mobileSettingsPickAnImageShowBoard;

  /// No description provided for @mobileSettingsPickAnImageSwipeToDisplay.
  ///
  /// In en, this message translates to:
  /// **'Swipe to display other backgrounds'**
  String get mobileSettingsPickAnImageSwipeToDisplay;

  /// No description provided for @mobileSettingsPieceShiftMethodEither.
  ///
  /// In en, this message translates to:
  /// **'Either tap or drag'**
  String get mobileSettingsPieceShiftMethodEither;

  /// No description provided for @mobileSettingsPieceShiftMethodTapTwoSquares.
  ///
  /// In en, this message translates to:
  /// **'Tap two squares'**
  String get mobileSettingsPieceShiftMethodTapTwoSquares;

  /// No description provided for @mobileSettingsPreferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Your preferences have been saved in your Lishogi account. They will be synchronized across all your devices.'**
  String get mobileSettingsPreferencesSaved;

  /// No description provided for @mobileSettingsShapeDrawing.
  ///
  /// In en, this message translates to:
  /// **'Shape drawing'**
  String get mobileSettingsShapeDrawing;

  /// No description provided for @mobileSettingsShapeDrawingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draw shapes using two fingers: maintain one finger on an empty square and drag another finger to draw a shape.'**
  String get mobileSettingsShapeDrawingSubtitle;

  /// No description provided for @mobileSettingsShowBorder.
  ///
  /// In en, this message translates to:
  /// **'Show border'**
  String get mobileSettingsShowBorder;

  /// No description provided for @mobileSettingsTouchFeedback.
  ///
  /// In en, this message translates to:
  /// **'Touch feedback'**
  String get mobileSettingsTouchFeedback;

  /// No description provided for @mobileSettingsTouchFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When enabled, the device will vibrate shortly when you move or capture a piece.'**
  String get mobileSettingsTouchFeedbackSubtitle;

  /// No description provided for @mobileShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get mobileShare;

  /// No description provided for @mobileShareChallengeUrl.
  ///
  /// In en, this message translates to:
  /// **'Share challenge URL'**
  String get mobileShareChallengeUrl;

  /// No description provided for @mobileShareGameURL.
  ///
  /// In en, this message translates to:
  /// **'Share game URL'**
  String get mobileShareGameURL;

  /// No description provided for @mobileShareMoves.
  ///
  /// In en, this message translates to:
  /// **'Share moves (USI)'**
  String get mobileShareMoves;

  /// No description provided for @mobileSharePositionAsSfen.
  ///
  /// In en, this message translates to:
  /// **'Share position as SFEN'**
  String get mobileSharePositionAsSfen;

  /// No description provided for @mobileSharePuzzle.
  ///
  /// In en, this message translates to:
  /// **'Share this puzzle'**
  String get mobileSharePuzzle;

  /// No description provided for @mobileShogiEngine.
  ///
  /// In en, this message translates to:
  /// **'Shogi engine'**
  String get mobileShogiEngine;

  /// No description provided for @mobileShowComments.
  ///
  /// In en, this message translates to:
  /// **'Show comments'**
  String get mobileShowComments;

  /// No description provided for @mobileShowEngineLines.
  ///
  /// In en, this message translates to:
  /// **'Show engine lines'**
  String get mobileShowEngineLines;

  /// No description provided for @mobileShowEvaluationGauge.
  ///
  /// In en, this message translates to:
  /// **'Show evaluation gauge'**
  String get mobileShowEvaluationGauge;

  /// No description provided for @mobileShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get mobileShowPassword;

  /// No description provided for @mobileShowPieces.
  ///
  /// In en, this message translates to:
  /// **'Show pieces'**
  String get mobileShowPieces;

  /// No description provided for @mobileShowResult.
  ///
  /// In en, this message translates to:
  /// **'Show result'**
  String get mobileShowResult;

  /// No description provided for @mobileShowVariationArrows.
  ///
  /// In en, this message translates to:
  /// **'Show variation arrows'**
  String get mobileShowVariationArrows;

  /// No description provided for @mobileSmallBoard.
  ///
  /// In en, this message translates to:
  /// **'Small board'**
  String get mobileSmallBoard;

  /// No description provided for @mobileSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get mobileSomethingWentWrong;

  /// No description provided for @mobileSortFriends.
  ///
  /// In en, this message translates to:
  /// **'Sort friends'**
  String get mobileSortFriends;

  /// No description provided for @mobileSpectatorsX.
  ///
  /// In en, this message translates to:
  /// **'Spectators ({param})'**
  String mobileSpectatorsX(String param);

  /// No description provided for @mobileStartingIn.
  ///
  /// In en, this message translates to:
  /// **'Starting in'**
  String get mobileStartingIn;

  /// No description provided for @mobileStopShowingThreat.
  ///
  /// In en, this message translates to:
  /// **'Stop showing threat'**
  String get mobileStopShowingThreat;

  /// No description provided for @mobileStormBonusAfter.
  ///
  /// In en, this message translates to:
  /// **'Then +10s every 10 other moves.'**
  String get mobileStormBonusAfter;

  /// No description provided for @mobileStormBonusItem.
  ///
  /// In en, this message translates to:
  /// **'{param1} moves: +{param2}s'**
  String mobileStormBonusItem(String param1, String param2);

  /// No description provided for @mobileStormBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'Bonus values:'**
  String get mobileStormBonusTitle;

  /// No description provided for @mobileStormComboBar.
  ///
  /// In en, this message translates to:
  /// **'Combo bar'**
  String get mobileStormComboBar;

  /// No description provided for @mobileStormComboRule.
  ///
  /// In en, this message translates to:
  /// **'Each correct move fills the combo bar. When the bar is full, you get a time bonus, and you increase the value of the next bonus.'**
  String get mobileStormComboRule;

  /// No description provided for @mobileStormGoal.
  ///
  /// In en, this message translates to:
  /// **'Each puzzle grants one point. The goal is to get as many points as you can before the time runs out.'**
  String get mobileStormGoal;

  /// No description provided for @mobileStormThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get mobileStormThisMonth;

  /// No description provided for @mobileStormThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get mobileStormThisWeek;

  /// No description provided for @mobileStormWrongMove.
  ///
  /// In en, this message translates to:
  /// **'When you play a wrong move, the combo bar is depleted, and you lose 10 seconds.'**
  String get mobileStormWrongMove;

  /// No description provided for @mobileStudiesOffline.
  ///
  /// In en, this message translates to:
  /// **'Studies are not available offline.'**
  String get mobileStudiesOffline;

  /// No description provided for @mobileStudyYouCompletedThisLesson.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You completed this lesson.'**
  String get mobileStudyYouCompletedThisLesson;

  /// No description provided for @mobileSwitchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get mobileSwitchAccount;

  /// No description provided for @mobileSystemColors.
  ///
  /// In en, this message translates to:
  /// **'System colors'**
  String get mobileSystemColors;

  /// No description provided for @mobileTakeback.
  ///
  /// In en, this message translates to:
  /// **'Takeback'**
  String get mobileTakeback;

  /// No description provided for @mobileTeamStandings.
  ///
  /// In en, this message translates to:
  /// **'Team standings'**
  String get mobileTeamStandings;

  /// No description provided for @mobileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get mobileTheme;

  /// No description provided for @mobileThreads.
  ///
  /// In en, this message translates to:
  /// **'Threads'**
  String get mobileThreads;

  /// No description provided for @mobileThreadsDescription.
  ///
  /// In en, this message translates to:
  /// **'More threads will use more battery for better analysis'**
  String get mobileThreadsDescription;

  /// No description provided for @mobileTimeagoRightNow.
  ///
  /// In en, this message translates to:
  /// **'right now'**
  String get mobileTimeagoRightNow;

  /// No description provided for @mobileToggleGlyphAnnotations.
  ///
  /// In en, this message translates to:
  /// **'Toggle move annotations'**
  String get mobileToggleGlyphAnnotations;

  /// No description provided for @mobileTooManyLoginAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get mobileTooManyLoginAttempts;

  /// No description provided for @mobileTournamentCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get mobileTournamentCompleted;

  /// No description provided for @mobileTournamentFAQ.
  ///
  /// In en, this message translates to:
  /// **'Arena tournament FAQ'**
  String get mobileTournamentFAQ;

  /// No description provided for @mobileTournamentJumpToMyPage.
  ///
  /// In en, this message translates to:
  /// **'Jump to my page'**
  String get mobileTournamentJumpToMyPage;

  /// No description provided for @mobileUnlike.
  ///
  /// In en, this message translates to:
  /// **'Stop liking'**
  String get mobileUnlike;

  /// No description provided for @mobileUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get mobileUnsavedChanges;

  /// No description provided for @mobileUnsupportedVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant {param} is not supported in this version.'**
  String mobileUnsupportedVariant(String param);

  /// No description provided for @mobileVariantNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This variant is not supported yet.'**
  String get mobileVariantNotSupported;

  /// No description provided for @mobileViewGame.
  ///
  /// In en, this message translates to:
  /// **'View Game'**
  String get mobileViewGame;

  /// No description provided for @mobileViewLicenses.
  ///
  /// In en, this message translates to:
  /// **'View licences'**
  String get mobileViewLicenses;

  /// No description provided for @mobileWaitingForOpponentToJoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting for opponent to join...'**
  String get mobileWaitingForOpponentToJoin;

  /// No description provided for @mobileWatchTab.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get mobileWatchTab;

  /// No description provided for @mobileWereSorryToSeeYouGo.
  ///
  /// In en, this message translates to:
  /// **'We\'re sorry to see you go.'**
  String get mobileWereSorryToSeeYouGo;

  /// No description provided for @mobileWouldYouLikeToXInstead.
  ///
  /// In en, this message translates to:
  /// **'Would you like to {param} instead?'**
  String mobileWouldYouLikeToXInstead(String param);

  /// No description provided for @mobileYouCannotChallengeYourself.
  ///
  /// In en, this message translates to:
  /// **'You cannot challenge yourself'**
  String get mobileYouCannotChallengeYourself;

  /// No description provided for @mobileNbFriendsOnline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} friend online} other{{count} friends online}}'**
  String mobileNbFriendsOnline(int count);

  /// No description provided for @mobilePuzzleNbPlayed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} played}}'**
  String mobilePuzzleNbPlayed(int count);

  /// No description provided for @mobilePuzzleNbToReplay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} to replay}}'**
  String mobilePuzzleNbToReplay(int count);

  /// No description provided for @mobileTimeagoInNbDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} day} other{in {count} days}}'**
  String mobileTimeagoInNbDays(int count);

  /// No description provided for @mobileTimeagoInNbHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} hour} other{in {count} hours}}'**
  String mobileTimeagoInNbHours(int count);

  /// No description provided for @mobileTimeagoInNbMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} minute} other{in {count} minutes}}'**
  String mobileTimeagoInNbMinutes(int count);

  /// No description provided for @mobileTimeagoInNbMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} month} other{in {count} months}}'**
  String mobileTimeagoInNbMonths(int count);

  /// No description provided for @mobileTimeagoInNbSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} second} other{in {count} seconds}}'**
  String mobileTimeagoInNbSeconds(int count);

  /// No description provided for @mobileTimeagoInNbWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} week} other{in {count} weeks}}'**
  String mobileTimeagoInNbWeeks(int count);

  /// No description provided for @mobileTimeagoNbDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day ago} other{{count} days ago}}'**
  String mobileTimeagoNbDaysAgo(int count);

  /// No description provided for @mobileTimeagoNbHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour ago} other{{count} hours ago}}'**
  String mobileTimeagoNbHoursAgo(int count);

  /// No description provided for @mobileTimeagoNbMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute ago} other{{count} minutes ago}}'**
  String mobileTimeagoNbMinutesAgo(int count);

  /// No description provided for @mobileTimeagoNbMinutesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute remaining} other{{count} minutes remaining}}'**
  String mobileTimeagoNbMinutesRemaining(int count);

  /// No description provided for @mobileTimeagoNbMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} month ago} other{{count} months ago}}'**
  String mobileTimeagoNbMonthsAgo(int count);

  /// No description provided for @mobileTimeagoNbWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} week ago} other{{count} weeks ago}}'**
  String mobileTimeagoNbWeeksAgo(int count);

  /// No description provided for @activityActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityActivity;

  /// No description provided for @activityHostedALiveStream.
  ///
  /// In en, this message translates to:
  /// **'Hosted a live stream'**
  String get activityHostedALiveStream;

  /// No description provided for @activitySignedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed up to lishogi.org'**
  String get activitySignedUp;

  /// No description provided for @activitySupportedNbMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Supported lishogi.org for {count} month as a {param2}} other{Supported lishogi.org for {count} months as a {param2}}}'**
  String activitySupportedNbMonths(int count, String param2);

  /// No description provided for @activitySolvedNbPuzzles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Solved {count} tactical puzzle} other{Solved {count} tactical puzzles}}'**
  String activitySolvedNbPuzzles(int count);

  /// No description provided for @activityPlayedNbGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played {count} {param2} game} other{Played {count} {param2} games}}'**
  String activityPlayedNbGames(int count, String param2);

  /// No description provided for @activityPostedNbMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Posted {count} message in {param2}} other{Posted {count} messages in {param2}}}'**
  String activityPostedNbMessages(int count, String param2);

  /// No description provided for @activityPlayedNbMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played {count} move} other{Played {count} moves}}'**
  String activityPlayedNbMoves(int count);

  /// No description provided for @activityInNbCorrespondenceGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} correspondence game} other{in {count} correspondence games}}'**
  String activityInNbCorrespondenceGames(int count);

  /// No description provided for @activityCompletedNbGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Completed {count} correspondence game} other{Completed {count} correspondence games}}'**
  String activityCompletedNbGames(int count);

  /// No description provided for @activityFollowedNbPlayers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Started following {count} player} other{Started following {count} players}}'**
  String activityFollowedNbPlayers(int count);

  /// No description provided for @activityGainedNbFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Gained {count} new follower} other{Gained {count} new followers}}'**
  String activityGainedNbFollowers(int count);

  /// No description provided for @activityHostedNbSimuls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hosted {count} simultaneous exhibition} other{Hosted {count} simultaneous exhibitions}}'**
  String activityHostedNbSimuls(int count);

  /// No description provided for @activityJoinedNbSimuls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Participated in {count} simultaneous exhibition} other{Participated in {count} simultaneous exhibitions}}'**
  String activityJoinedNbSimuls(int count);

  /// No description provided for @activityCreatedNbStudies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Created {count} new study} other{Created {count} new studies}}'**
  String activityCreatedNbStudies(int count);

  /// No description provided for @activityCompetedInNbTournaments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Competed in {count} tournament} other{Competed in {count} tournaments}}'**
  String activityCompetedInNbTournaments(int count);

  /// No description provided for @activityRankedInTournament.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ranked #{param1} (top {param2}%) with {count} game in {param4}} other{Ranked #{param1} (top {param2}%) with {count} games in {param4}}}'**
  String activityRankedInTournament(int count, String param1, String param2, String param4);

  /// No description provided for @activityJoinedNbTeams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Joined {count} team} other{Joined {count} teams}}'**
  String activityJoinedNbTeams(int count);

  /// No description provided for @arenaArena.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get arenaArena;

  /// No description provided for @arenaIsItRated.
  ///
  /// In en, this message translates to:
  /// **'Is it rated?'**
  String get arenaIsItRated;

  /// No description provided for @arenaIsRated.
  ///
  /// In en, this message translates to:
  /// **'This tournament is rated and will affect your rating.'**
  String get arenaIsRated;

  /// No description provided for @arenaIsNotRated.
  ///
  /// In en, this message translates to:
  /// **'This tournament is *not* rated and will *not* affect your rating.'**
  String get arenaIsNotRated;

  /// No description provided for @arenaSomeRated.
  ///
  /// In en, this message translates to:
  /// **'Some tournaments are rated and will affect your rating.'**
  String get arenaSomeRated;

  /// No description provided for @arenaHowAreScoresCalculated.
  ///
  /// In en, this message translates to:
  /// **'How are scores calculated?'**
  String get arenaHowAreScoresCalculated;

  /// No description provided for @arenaHowAreScoresCalculatedAnswer.
  ///
  /// In en, this message translates to:
  /// **'A win has a base score of 2 points, a draw 1 point, and a loss is worth no points.\nIf you win two games consecutively you will start a double point streak, represented by a flame icon.\nThe following games will continue to be worth double points until you fail to win a game.\nThat is, a win will be worth 4 points, a draw 2 points, and a loss will still not award any points.\n\nFor example, two wins followed by a draw will be worth 6 points: 2 + 2 + (2 x 1)'**
  String get arenaHowAreScoresCalculatedAnswer;

  /// No description provided for @arenaBerserk.
  ///
  /// In en, this message translates to:
  /// **'Arena Berserk'**
  String get arenaBerserk;

  /// No description provided for @arenaBerserkAnswer.
  ///
  /// In en, this message translates to:
  /// **'When a player clicks the Berserk button at the beginning of the game, they lose half of their clock time, but the win is worth one extra tournament point.\n\nGoing Berserk in time controls with an increment and byoyomi also cancels the increment and byoyomi time (1+2 is an exception, it gives 1+0).\n\nBerserk is not available for games with zero initial time (0+1, 0+2).\n\nBerserk only grants an extra point if you play at least 7 moves in the game.'**
  String get arenaBerserkAnswer;

  /// No description provided for @arenaHowIsTheWinnerDecided.
  ///
  /// In en, this message translates to:
  /// **'How is the winner decided?'**
  String get arenaHowIsTheWinnerDecided;

  /// No description provided for @arenaHowIsTheWinnerDecidedAnswer.
  ///
  /// In en, this message translates to:
  /// **'The player(s) with the most points at the conclusion of the tournament\'s set time limit will be announced winner(s).\n\nWhen two or more players have the same number of points, the tournament performance is the tie break.'**
  String get arenaHowIsTheWinnerDecidedAnswer;

  /// No description provided for @arenaHowDoesPairingWork.
  ///
  /// In en, this message translates to:
  /// **'How does the pairing work?'**
  String get arenaHowDoesPairingWork;

  /// No description provided for @arenaHowDoesPairingWorkAnswer.
  ///
  /// In en, this message translates to:
  /// **'At the beginning of the tournament, players are paired based on their rating.\nAs soon as you finish a game, return to the tournament lobby: you will then be paired with a player close to your ranking. This ensures minimum wait time, however you may not face all other players in the tournament.\nPlay fast and return to the lobby to play more games and win more points.'**
  String get arenaHowDoesPairingWorkAnswer;

  /// No description provided for @arenaHowDoesItEnd.
  ///
  /// In en, this message translates to:
  /// **'How does it end?'**
  String get arenaHowDoesItEnd;

  /// No description provided for @arenaHowDoesItEndAnswer.
  ///
  /// In en, this message translates to:
  /// **'The tournament has a countdown clock. When it reaches zero, the tournament rankings are frozen, and the winner is announced. Games in progress must be finished, however they don\'t count for the tournament.'**
  String get arenaHowDoesItEndAnswer;

  /// No description provided for @arenaOtherRules.
  ///
  /// In en, this message translates to:
  /// **'Other important rules'**
  String get arenaOtherRules;

  /// No description provided for @arenaThereIsACountdown.
  ///
  /// In en, this message translates to:
  /// **'There is a countdown for your first move. Failing to make a move within this time will forfeit the game to your opponent.'**
  String get arenaThereIsACountdown;

  /// No description provided for @arenaThisIsPrivate.
  ///
  /// In en, this message translates to:
  /// **'This is a private tournament'**
  String get arenaThisIsPrivate;

  /// No description provided for @arenaShareUrl.
  ///
  /// In en, this message translates to:
  /// **'Share this URL to let people join: {param}'**
  String arenaShareUrl(String param);

  /// No description provided for @arenaDrawStreak.
  ///
  /// In en, this message translates to:
  /// **'Draw streaks: When a player has consecutive draws in an arena, only the first draw will result in a point, or draws lasting more than {param} moves. The draw streak can only be broken by a win, not a loss or a draw.'**
  String arenaDrawStreak(String param);

  /// No description provided for @arenaNoBerserkAllowed.
  ///
  /// In en, this message translates to:
  /// **'No Berserk allowed'**
  String get arenaNoBerserkAllowed;

  /// No description provided for @arenaNoArenaStreaks.
  ///
  /// In en, this message translates to:
  /// **'No Arena streaks'**
  String get arenaNoArenaStreaks;

  /// No description provided for @arenaAveragePerformance.
  ///
  /// In en, this message translates to:
  /// **'Average performance'**
  String get arenaAveragePerformance;

  /// No description provided for @arenaAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get arenaAverageScore;

  /// No description provided for @arenaHowManyPlayersCanJoin.
  ///
  /// In en, this message translates to:
  /// **'How many players can join?'**
  String get arenaHowManyPlayersCanJoin;

  /// No description provided for @arenaHowManyPlayersCanJoinAnswerDefault.
  ///
  /// In en, this message translates to:
  /// **'By default, a tournament of this format can be joined by {param} players.'**
  String arenaHowManyPlayersCanJoinAnswerDefault(String param);

  /// No description provided for @arenaHowManyPlayersCanJoinAnswer.
  ///
  /// In en, this message translates to:
  /// **'This tournament can be joined by {param} players.'**
  String arenaHowManyPlayersCanJoinAnswer(String param);

  /// No description provided for @arenaHowManyPlayersCanJoinDenied.
  ///
  /// In en, this message translates to:
  /// **'After the tournament starts, players who are kicked out still count toward the total player limit.'**
  String get arenaHowManyPlayersCanJoinDenied;

  /// No description provided for @arenaDefender.
  ///
  /// In en, this message translates to:
  /// **'Defender'**
  String get arenaDefender;

  /// No description provided for @arenaBerserkHelp.
  ///
  /// In en, this message translates to:
  /// **'Let players halve their clock time to gain an extra point'**
  String get arenaBerserkHelp;

  /// No description provided for @arenaStreaks.
  ///
  /// In en, this message translates to:
  /// **'Streaks'**
  String get arenaStreaks;

  /// No description provided for @arenaStreaksHelp.
  ///
  /// In en, this message translates to:
  /// **'After 2 wins, consecutive wins grant 4 points instead of 2.'**
  String get arenaStreaksHelp;

  /// No description provided for @arenaBerserked.
  ///
  /// In en, this message translates to:
  /// **'Berserk'**
  String get arenaBerserked;

  /// No description provided for @arenaGoBerserk.
  ///
  /// In en, this message translates to:
  /// **'GO BERSERK!'**
  String get arenaGoBerserk;

  /// No description provided for @arenaHalfTheTime.
  ///
  /// In en, this message translates to:
  /// **'Half the time'**
  String get arenaHalfTheTime;

  /// No description provided for @arenaFullMainTime.
  ///
  /// In en, this message translates to:
  /// **'Full main time'**
  String get arenaFullMainTime;

  /// No description provided for @arenaNoIncrement.
  ///
  /// In en, this message translates to:
  /// **'no increment'**
  String get arenaNoIncrement;

  /// No description provided for @arenaNoByoyomi.
  ///
  /// In en, this message translates to:
  /// **'no byoyomi'**
  String get arenaNoByoyomi;

  /// No description provided for @arenaBonusPoint.
  ///
  /// In en, this message translates to:
  /// **'bonus point'**
  String get arenaBonusPoint;

  /// No description provided for @arenaDrawingWithinNbMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Drawing the game within the first {count} move will earn neither player any points.} other{Drawing the game within the first {count} moves will earn neither player any points.}}'**
  String arenaDrawingWithinNbMoves(int count);

  /// No description provided for @arenaViewAllXTeams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{View the team} other{View all {count} teams}}'**
  String arenaViewAllXTeams(int count);

  /// No description provided for @coachAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get coachAlphabetical;

  /// No description provided for @contactContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactContact;

  /// No description provided for @contactContactLishogi.
  ///
  /// In en, this message translates to:
  /// **'Contact Lishogi'**
  String get contactContactLishogi;

  /// No description provided for @coordinatesCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinatesCoordinates;

  /// No description provided for @coordinatesCoordinateTraining.
  ///
  /// In en, this message translates to:
  /// **'Coordinate training'**
  String get coordinatesCoordinateTraining;

  /// No description provided for @coordinatesAverageScoreAsXY.
  ///
  /// In en, this message translates to:
  /// **'Average score as {param1}: {param2}'**
  String coordinatesAverageScoreAsXY(String param1, String param2);

  /// No description provided for @coordinatesKnowingTheShogiBoard.
  ///
  /// In en, this message translates to:
  /// **'Knowing the shogiboard coordinates is a very important shogi skill:'**
  String get coordinatesKnowingTheShogiBoard;

  /// No description provided for @coordinatesMostShogiCourses.
  ///
  /// In en, this message translates to:
  /// **'All shogi courses and exercises use some kind of a shogi notation. You can pick between the Japanese one and the western one.'**
  String get coordinatesMostShogiCourses;

  /// No description provided for @coordinatesTalkToYourShogiFriends.
  ///
  /// In en, this message translates to:
  /// **'It makes it easier to talk to your shogi friends, since you both understand the \'language of shogi\'.'**
  String get coordinatesTalkToYourShogiFriends;

  /// No description provided for @coordinatesYouCanAnalyseAGameMoreEffectively.
  ///
  /// In en, this message translates to:
  /// **'You can analyse a game more effectively if you can quickly recognise coordinates.'**
  String get coordinatesYouCanAnalyseAGameMoreEffectively;

  /// No description provided for @coordinatesASquareNameAppears.
  ///
  /// In en, this message translates to:
  /// **'A coordinate appears on the board and you must click on the corresponding square. You have 30 seconds to correctly map as many squares as possible!'**
  String get coordinatesASquareNameAppears;

  /// No description provided for @coordinatesStartTraining.
  ///
  /// In en, this message translates to:
  /// **'Start training'**
  String get coordinatesStartTraining;

  /// No description provided for @learnLearnShogi.
  ///
  /// In en, this message translates to:
  /// **'Learn shogi'**
  String get learnLearnShogi;

  /// No description provided for @learnByPlaying.
  ///
  /// In en, this message translates to:
  /// **'by playing!'**
  String get learnByPlaying;

  /// No description provided for @learnProgressX.
  ///
  /// In en, this message translates to:
  /// **'Progress: {param}'**
  String learnProgressX(String param);

  /// No description provided for @learnResetMyProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset my progress'**
  String get learnResetMyProgress;

  /// No description provided for @learnYouWillLoseAllYourProgress.
  ///
  /// In en, this message translates to:
  /// **'You will lose all your progress!'**
  String get learnYouWillLoseAllYourProgress;

  /// No description provided for @learnPlay.
  ///
  /// In en, this message translates to:
  /// **'play!'**
  String get learnPlay;

  /// No description provided for @learnShogiPieces.
  ///
  /// In en, this message translates to:
  /// **'Shogi pieces'**
  String get learnShogiPieces;

  /// No description provided for @learnTheIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get learnTheIntroduction;

  /// No description provided for @learnIntroBasics.
  ///
  /// In en, this message translates to:
  /// **'Let\'s learn some basics.'**
  String get learnIntroBasics;

  /// No description provided for @learnIntroIntro.
  ///
  /// In en, this message translates to:
  /// **'Your journey begins here.'**
  String get learnIntroIntro;

  /// No description provided for @learnClickHereAfterYouveChosen.
  ///
  /// In en, this message translates to:
  /// **'Click here or make a move after you\'ve chosen the piece design you like.'**
  String get learnClickHereAfterYouveChosen;

  /// No description provided for @learnChoosePieceDesign.
  ///
  /// In en, this message translates to:
  /// **'It\'s important that you can tell your pieces apart, so make sure you choose the right piece set.\nTo do that click on the cog wheel or your username (top right corner) and then click on \'piece set\'.'**
  String get learnChoosePieceDesign;

  /// No description provided for @learnPromotionZone.
  ///
  /// In en, this message translates to:
  /// **'When some of your pieces reach or leave the first three ranks in your opponent\'s territory you can choose to promote your piece and make it stronger.'**
  String get learnPromotionZone;

  /// No description provided for @learnSenteGoesFirst.
  ///
  /// In en, this message translates to:
  /// **'In shogi the player who goes first is called sente and the player who goes second is called gote. Sente is sometimes represented by black color and gote by white. Make any move as sente to continue.'**
  String get learnSenteGoesFirst;

  /// No description provided for @learnIntroCompleteTwo.
  ///
  /// In en, this message translates to:
  /// **'You now know some basics! Now learn how individual pieces move.'**
  String get learnIntroCompleteTwo;

  /// No description provided for @learnTheRook.
  ///
  /// In en, this message translates to:
  /// **'The rook'**
  String get learnTheRook;

  /// No description provided for @learnItMovesInStraightLines.
  ///
  /// In en, this message translates to:
  /// **'It moves in straight lines'**
  String get learnItMovesInStraightLines;

  /// No description provided for @learnRookIntro.
  ///
  /// In en, this message translates to:
  /// **'The rook is a powerful piece. Are you ready to command it?'**
  String get learnRookIntro;

  /// No description provided for @learnRookGoal.
  ///
  /// In en, this message translates to:
  /// **'Click on the rook to bring it to the star!'**
  String get learnRookGoal;

  /// No description provided for @learnGrabAllTheStarsRemember.
  ///
  /// In en, this message translates to:
  /// **'Grab all the stars! Remember, look outside of the board.'**
  String get learnGrabAllTheStarsRemember;

  /// No description provided for @learnRookPromotion.
  ///
  /// In en, this message translates to:
  /// **'The rook promotes to the powerful dragon. Don\'t forget that you can also promote your piece when you leave the promotion zone.'**
  String get learnRookPromotion;

  /// No description provided for @learnRookSummary.
  ///
  /// In en, this message translates to:
  /// **'The rook can go up, down, left or right as much as it wants.'**
  String get learnRookSummary;

  /// No description provided for @learnDragonSummaryTwo.
  ///
  /// In en, this message translates to:
  /// **'The dragon can move just like the unpromoted rook, but also one square in any diagonal direction, making it much stronger.'**
  String get learnDragonSummaryTwo;

  /// No description provided for @learnGrabAllTheStars.
  ///
  /// In en, this message translates to:
  /// **'Grab all the stars!'**
  String get learnGrabAllTheStars;

  /// No description provided for @learnTheFewerMoves.
  ///
  /// In en, this message translates to:
  /// **'The fewer moves you make, the more points you win!'**
  String get learnTheFewerMoves;

  /// No description provided for @learnRookComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You have successfully mastered the rook.'**
  String get learnRookComplete;

  /// No description provided for @learnTheBishop.
  ///
  /// In en, this message translates to:
  /// **'The bishop'**
  String get learnTheBishop;

  /// No description provided for @learnItMovesDiagonally.
  ///
  /// In en, this message translates to:
  /// **'It moves diagonally'**
  String get learnItMovesDiagonally;

  /// No description provided for @learnBishopIntro.
  ///
  /// In en, this message translates to:
  /// **'Next we will learn how to manoeuvre a bishop!'**
  String get learnBishopIntro;

  /// No description provided for @learnEhThereIsNoPiece.
  ///
  /// In en, this message translates to:
  /// **'Eh? There is no piece on the board. But look outside the board, a bishop! This area is where the pieces you captured go. You can place the piece back on the board. As usual, grab all the stars.'**
  String get learnEhThereIsNoPiece;

  /// No description provided for @learnBishopPromotion.
  ///
  /// In en, this message translates to:
  /// **'Promoting your bishop will make it stronger, it will turn into a piece called \"the horse\".'**
  String get learnBishopPromotion;

  /// No description provided for @learnBishopSummary.
  ///
  /// In en, this message translates to:
  /// **'The bishop moves in any diagonal direction.'**
  String get learnBishopSummary;

  /// No description provided for @learnHorseSummary.
  ///
  /// In en, this message translates to:
  /// **'The promoted bishop moves also diagonally, but it can also go one square up, down, left or right as well.'**
  String get learnHorseSummary;

  /// No description provided for @learnBishopComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You can command a bishop.'**
  String get learnBishopComplete;

  /// No description provided for @learnTheKing.
  ///
  /// In en, this message translates to:
  /// **'The king'**
  String get learnTheKing;

  /// No description provided for @learnTheMostImportantPiece.
  ///
  /// In en, this message translates to:
  /// **'The most important piece'**
  String get learnTheMostImportantPiece;

  /// No description provided for @learnKingIntro.
  ///
  /// In en, this message translates to:
  /// **'You are the king. If you fall in battle, the game is lost.'**
  String get learnKingIntro;

  /// No description provided for @learnTheKingIsSlow.
  ///
  /// In en, this message translates to:
  /// **'The king is rather slow.'**
  String get learnTheKingIsSlow;

  /// No description provided for @learnKingSummary.
  ///
  /// In en, this message translates to:
  /// **'King can move in any direction, but only by one sqaure.'**
  String get learnKingSummary;

  /// No description provided for @learnKingComplete.
  ///
  /// In en, this message translates to:
  /// **'You can now command the commander!'**
  String get learnKingComplete;

  /// No description provided for @learnTheKnight.
  ///
  /// In en, this message translates to:
  /// **'The knight'**
  String get learnTheKnight;

  /// No description provided for @learnItMovesInAnLShape.
  ///
  /// In en, this message translates to:
  /// **'It moves in an L shape, but only FORWARD!'**
  String get learnItMovesInAnLShape;

  /// No description provided for @learnKnightIntro.
  ///
  /// In en, this message translates to:
  /// **'Here\'s another challenge for you. The knight is... a tricky piece.'**
  String get learnKnightIntro;

  /// No description provided for @learnKnightsHaveAFancyWay.
  ///
  /// In en, this message translates to:
  /// **'Knights have a fancy way of jumping around!'**
  String get learnKnightsHaveAFancyWay;

  /// No description provided for @learnKnightSummary.
  ///
  /// In en, this message translates to:
  /// **'The knight can jump in an L shape forward, but only by two squares forward and one square sideways. Its movement also isn\'t restricted by other pieces - it will just jump over them.'**
  String get learnKnightSummary;

  /// No description provided for @learnPknightSummary.
  ///
  /// In en, this message translates to:
  /// **'Promoted knight moves are completely different from the unpromoted knight, but you can notice it moves the same as the gold general, so make sure to study that one thoroughly.'**
  String get learnPknightSummary;

  /// No description provided for @learnKnightPromotion.
  ///
  /// In en, this message translates to:
  /// **'The knight can also be promoted. His movements change a lot after that, so pay attention.'**
  String get learnKnightPromotion;

  /// No description provided for @learnKnightComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You have mastered the knight.'**
  String get learnKnightComplete;

  /// No description provided for @learnThePawn.
  ///
  /// In en, this message translates to:
  /// **'The pawn'**
  String get learnThePawn;

  /// No description provided for @learnItMovesForwardOnly.
  ///
  /// In en, this message translates to:
  /// **'March forward!'**
  String get learnItMovesForwardOnly;

  /// No description provided for @learnPawnIntro.
  ///
  /// In en, this message translates to:
  /// **'Pawns are weak, but they pack a lot of potential.'**
  String get learnPawnIntro;

  /// No description provided for @learnPawnsMoveOneSquareOnly.
  ///
  /// In en, this message translates to:
  /// **'Pawns can move to the square directly in front of them, they capture the same way.'**
  String get learnPawnsMoveOneSquareOnly;

  /// No description provided for @learnPawnPromotion.
  ///
  /// In en, this message translates to:
  /// **'The pawn can also be promoted, the moves are once again the same as the gold general.'**
  String get learnPawnPromotion;

  /// No description provided for @learnPawnComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Pawns have no secrets for you.'**
  String get learnPawnComplete;

  /// No description provided for @learnPawnSummary.
  ///
  /// In en, this message translates to:
  /// **'The pawn is a rather straightforward piece to understand.'**
  String get learnPawnSummary;

  /// No description provided for @learnTokinSummary.
  ///
  /// In en, this message translates to:
  /// **'You should already be familiar with this pattern by now.'**
  String get learnTokinSummary;

  /// No description provided for @learnTheLance.
  ///
  /// In en, this message translates to:
  /// **'The lance'**
  String get learnTheLance;

  /// No description provided for @learnItMovesStraightForward.
  ///
  /// In en, this message translates to:
  /// **'It can go only forward.'**
  String get learnItMovesStraightForward;

  /// No description provided for @learnLanceIntro.
  ///
  /// In en, this message translates to:
  /// **'Use it wisely.'**
  String get learnLanceIntro;

  /// No description provided for @learnLancesAreStraighforward.
  ///
  /// In en, this message translates to:
  /// **'Just move forward as much as you can, this should be easy for you.'**
  String get learnLancesAreStraighforward;

  /// No description provided for @learnLancePromotion.
  ///
  /// In en, this message translates to:
  /// **'After the lance is promoted, it moves differently, but you\'ve already seen this somewhere - same as the gold general.'**
  String get learnLancePromotion;

  /// No description provided for @learnLanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Moves forward, this is really easy.'**
  String get learnLanceSummary;

  /// No description provided for @learnPlanceSummaryTwo.
  ///
  /// In en, this message translates to:
  /// **'The promoted lance moves the same as the gold general.'**
  String get learnPlanceSummaryTwo;

  /// No description provided for @learnLanceComplete.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get learnLanceComplete;

  /// No description provided for @learnTheGold.
  ///
  /// In en, this message translates to:
  /// **'The gold general'**
  String get learnTheGold;

  /// No description provided for @learnItMovesInAnyDirectionExceptDiagonallyBack.
  ///
  /// In en, this message translates to:
  /// **'The gold general moves in any direction EXCEPT diagonally back.'**
  String get learnItMovesInAnyDirectionExceptDiagonallyBack;

  /// No description provided for @learnGoldIntro.
  ///
  /// In en, this message translates to:
  /// **'The gold general movements might be a bit harder to remember at first, but you can surely do it.'**
  String get learnGoldIntro;

  /// No description provided for @learnGoldDoesntPromote.
  ///
  /// In en, this message translates to:
  /// **'The gold general together with the king is the only piece you CAN\'T promote.'**
  String get learnGoldDoesntPromote;

  /// No description provided for @learnGoldSummary.
  ///
  /// In en, this message translates to:
  /// **'Try to remember these moves, many pieces move the same after they are promoted.'**
  String get learnGoldSummary;

  /// No description provided for @learnGoldComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You got this.'**
  String get learnGoldComplete;

  /// No description provided for @learnTheSilver.
  ///
  /// In en, this message translates to:
  /// **'The silver general'**
  String get learnTheSilver;

  /// No description provided for @learnItMovesEitherForwardOrDiagonallyBack.
  ///
  /// In en, this message translates to:
  /// **'The silver general moves either forward or diagonally back.'**
  String get learnItMovesEitherForwardOrDiagonallyBack;

  /// No description provided for @learnSilverIntro.
  ///
  /// In en, this message translates to:
  /// **'Another piece with unusual movements, but this is the last one. Promise!'**
  String get learnSilverIntro;

  /// No description provided for @learnSilverPromotion.
  ///
  /// In en, this message translates to:
  /// **'When you promote the silver general his movements are the same as the gold general.'**
  String get learnSilverPromotion;

  /// No description provided for @learnSilverSummary.
  ///
  /// In en, this message translates to:
  /// **'You will surely remember these moves with some practice.'**
  String get learnSilverSummary;

  /// No description provided for @learnPsilverSummary.
  ///
  /// In en, this message translates to:
  /// **'Same as the gold general, you will see this a lot.'**
  String get learnPsilverSummary;

  /// No description provided for @learnSilverComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You are on a roll.'**
  String get learnSilverComplete;

  /// No description provided for @learnFundamentals.
  ///
  /// In en, this message translates to:
  /// **'Fundamentals'**
  String get learnFundamentals;

  /// No description provided for @learnCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get learnCapture;

  /// No description provided for @learnTakeTheEnemyPieces.
  ///
  /// In en, this message translates to:
  /// **'Take the enemy pieces'**
  String get learnTakeTheEnemyPieces;

  /// No description provided for @learnCaptureIntro.
  ///
  /// In en, this message translates to:
  /// **'Identify the opponent\'s undefended pieces, and capture them!'**
  String get learnCaptureIntro;

  /// No description provided for @learnTakeTheEnemyPiecesAndDontLoseYours.
  ///
  /// In en, this message translates to:
  /// **'Take the enemy pieces!\nAnd don\'t lose yours.'**
  String get learnTakeTheEnemyPiecesAndDontLoseYours;

  /// No description provided for @learnCaptureComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You know how to fight with shogi pieces!'**
  String get learnCaptureComplete;

  /// No description provided for @learnPieceDrops.
  ///
  /// In en, this message translates to:
  /// **'Piece drops'**
  String get learnPieceDrops;

  /// No description provided for @learnReuseCapturedPieces.
  ///
  /// In en, this message translates to:
  /// **'Reuse captured pieces!'**
  String get learnReuseCapturedPieces;

  /// No description provided for @learnDropIntro.
  ///
  /// In en, this message translates to:
  /// **'Once again, capture all the opponent\'s pieces, without losing yours!'**
  String get learnDropIntro;

  /// No description provided for @learnCapturedPiecesCanBeDropped.
  ///
  /// In en, this message translates to:
  /// **'Captured pieces can be dropped back on the board on your turn!'**
  String get learnCapturedPiecesCanBeDropped;

  /// No description provided for @learnDropLimitations.
  ///
  /// In en, this message translates to:
  /// **'You cannot drop a piece on another piece or drop it where it cannot have any legal moves. Dropping a piece in promotion zone doesn\'t result in promotion.\nTake the enemy pieces!'**
  String get learnDropLimitations;

  /// No description provided for @learnYouCannotHaveTwoUnpromotedPawns.
  ///
  /// In en, this message translates to:
  /// **'You cannot have two unpromoted pawns in the same file.'**
  String get learnYouCannotHaveTwoUnpromotedPawns;

  /// No description provided for @learnProtection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get learnProtection;

  /// No description provided for @learnKeepYourPiecesSafe.
  ///
  /// In en, this message translates to:
  /// **'Keep your pieces safe'**
  String get learnKeepYourPiecesSafe;

  /// No description provided for @learnProtectionIntro.
  ///
  /// In en, this message translates to:
  /// **'Identify the pieces your opponent attacks, and defend them!'**
  String get learnProtectionIntro;

  /// No description provided for @learnProtectionComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! A piece you don\'t lose is a piece you win!'**
  String get learnProtectionComplete;

  /// No description provided for @learnEscape.
  ///
  /// In en, this message translates to:
  /// **'You\'re under attack!\nEscape the threat!'**
  String get learnEscape;

  /// No description provided for @learnNoEscape.
  ///
  /// In en, this message translates to:
  /// **'There is no escape,\nbut you can defend!'**
  String get learnNoEscape;

  /// No description provided for @learnMakeSureAllSafe.
  ///
  /// In en, this message translates to:
  /// **'Make sure all your pieces are safe!'**
  String get learnMakeSureAllSafe;

  /// No description provided for @learnDontForgetYouCanDropToDefend.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget you can drop pieces to defend!'**
  String get learnDontForgetYouCanDropToDefend;

  /// No description provided for @learnDontLetThemTakeAnyUndefendedPiece.
  ///
  /// In en, this message translates to:
  /// **'Don\'t let them take\nany undefended piece!'**
  String get learnDontLetThemTakeAnyUndefendedPiece;

  /// No description provided for @learnCheckInOne.
  ///
  /// In en, this message translates to:
  /// **'Check in one'**
  String get learnCheckInOne;

  /// No description provided for @learnAttackTheOpponentsKing.
  ///
  /// In en, this message translates to:
  /// **'Attack the opponent\'s king'**
  String get learnAttackTheOpponentsKing;

  /// No description provided for @learnCheckInOneIntro.
  ///
  /// In en, this message translates to:
  /// **'To check your opponent, attack their king. They must defend it!'**
  String get learnCheckInOneIntro;

  /// No description provided for @learnCheckInOneGoal.
  ///
  /// In en, this message translates to:
  /// **'Aim at the opponent\'s king\nin one move!'**
  String get learnCheckInOneGoal;

  /// No description provided for @learnCheckInOneComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You checked your opponent, forcing them to defend their king!'**
  String get learnCheckInOneComplete;

  /// No description provided for @learnOutOfCheck.
  ///
  /// In en, this message translates to:
  /// **'Out of check'**
  String get learnOutOfCheck;

  /// No description provided for @learnDefendYourKing.
  ///
  /// In en, this message translates to:
  /// **'Defend your king'**
  String get learnDefendYourKing;

  /// No description provided for @learnOutOfCheckIntro.
  ///
  /// In en, this message translates to:
  /// **'You are in check! You must escape or block the attack.'**
  String get learnOutOfCheckIntro;

  /// No description provided for @learnIfYourKingIsAttacked.
  ///
  /// In en, this message translates to:
  /// **'If your king is attacked, you must deal with the attack.'**
  String get learnIfYourKingIsAttacked;

  /// No description provided for @learnEscapeWithTheKing.
  ///
  /// In en, this message translates to:
  /// **'Escape with the king!'**
  String get learnEscapeWithTheKing;

  /// No description provided for @learnTheKingCannotEscapeButBlock.
  ///
  /// In en, this message translates to:
  /// **'The king cannot escape,\nbut you can block the attack!'**
  String get learnTheKingCannotEscapeButBlock;

  /// No description provided for @learnYouCanGetOutOfCheckByTaking.
  ///
  /// In en, this message translates to:
  /// **'You can get out of check\nby taking the attacking piece.'**
  String get learnYouCanGetOutOfCheckByTaking;

  /// No description provided for @learnGetOutOfCheck.
  ///
  /// In en, this message translates to:
  /// **'Get out of check!'**
  String get learnGetOutOfCheck;

  /// No description provided for @learnWatchOutForYourOpponentsReply.
  ///
  /// In en, this message translates to:
  /// **'Watch out for your opponent\'s reply!'**
  String get learnWatchOutForYourOpponentsReply;

  /// No description provided for @learnOutOfCheckComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Your king can never be taken, make sure you can defend against a check!'**
  String get learnOutOfCheckComplete;

  /// No description provided for @learnMateInOne.
  ///
  /// In en, this message translates to:
  /// **'Mate in one'**
  String get learnMateInOne;

  /// No description provided for @learnDefeatTheOpponentsKing.
  ///
  /// In en, this message translates to:
  /// **'Defeat the opponent\'s king'**
  String get learnDefeatTheOpponentsKing;

  /// No description provided for @learnMateInOneIntro.
  ///
  /// In en, this message translates to:
  /// **'You win when your opponent cannot defend against a check.'**
  String get learnMateInOneIntro;

  /// No description provided for @learnToWinInShogi.
  ///
  /// In en, this message translates to:
  /// **'To win in shogi, check your opponent\'s king such that they cannot defend. This is mate, or tsume.'**
  String get learnToWinInShogi;

  /// No description provided for @learnDropsCommonDeliverMate.
  ///
  /// In en, this message translates to:
  /// **'Drops are a very common way to deliver mate.'**
  String get learnDropsCommonDeliverMate;

  /// No description provided for @learnAttackYourOpponentsKing.
  ///
  /// In en, this message translates to:
  /// **'Attack your opponent\'s king\nin a way that cannot be defended!'**
  String get learnAttackYourOpponentsKing;

  /// No description provided for @learnChooseYourPieceCarefully.
  ///
  /// In en, this message translates to:
  /// **'Choose your piece carefully!'**
  String get learnChooseYourPieceCarefully;

  /// No description provided for @learnMateWithADroppedPawnIs.
  ///
  /// In en, this message translates to:
  /// **'Mate with a dropped pawn is illegal - in a real game you would be forfeited!'**
  String get learnMateWithADroppedPawnIs;

  /// No description provided for @learnMateWithAPushedPawnIs.
  ///
  /// In en, this message translates to:
  /// **'Mate with a pushed pawn is fine.'**
  String get learnMateWithAPushedPawnIs;

  /// No description provided for @learnMateInOneComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! That is how you win shogi games!'**
  String get learnMateInOneComplete;

  /// No description provided for @learnIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get learnIntermediate;

  /// No description provided for @learnBoardSetup.
  ///
  /// In en, this message translates to:
  /// **'Board setup'**
  String get learnBoardSetup;

  /// No description provided for @learnHowTheGameStarts.
  ///
  /// In en, this message translates to:
  /// **'How the game starts'**
  String get learnHowTheGameStarts;

  /// No description provided for @learnBoardSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'The two armies face each other, ready for the battle.'**
  String get learnBoardSetupIntro;

  /// No description provided for @learnThisIsTheInitialPosition.
  ///
  /// In en, this message translates to:
  /// **'This is the initial position\nof every game of shogi!\nMake any move to continue.'**
  String get learnThisIsTheInitialPosition;

  /// No description provided for @learnFirstPlaceTheKing.
  ///
  /// In en, this message translates to:
  /// **'There are two traditional ways of setting up pieces before a game. We will be teaching the Oohashi (大橋) style, most commonly used by professionals. The king goes first. Move the king to the back rank\'s center square.\n'**
  String get learnFirstPlaceTheKing;

  /// No description provided for @learnDropAGold.
  ///
  /// In en, this message translates to:
  /// **'Drop a gold on the left side of the king, then place another gold on the right.'**
  String get learnDropAGold;

  /// No description provided for @learnThenPlaceASilver.
  ///
  /// In en, this message translates to:
  /// **'Then place the silver next to the left-side gold, and a silver beside the right gold.'**
  String get learnThenPlaceASilver;

  /// No description provided for @learnDropTheKnights.
  ///
  /// In en, this message translates to:
  /// **'Drop the knights the same way you placed the silvers. Your opponent will be doing the Itou (伊藤) style.'**
  String get learnDropTheKnights;

  /// No description provided for @learnDropTheLances.
  ///
  /// In en, this message translates to:
  /// **'Drop the lances. Your opponent will start placing pawns left-to-right before the lances. This is the Itou style.'**
  String get learnDropTheLances;

  /// No description provided for @learnPlaceTheBishopThenRook.
  ///
  /// In en, this message translates to:
  /// **'Place the bishop above the left knight, then the rook above the right knight. Of course, in real games there is no need to be in sync with your opponent during setup.'**
  String get learnPlaceTheBishopThenRook;

  /// No description provided for @learnPlaceThePawns.
  ///
  /// In en, this message translates to:
  /// **'Finally, on the 3rd rank, drop pawns the same way you placed the back rank pieces. The circle will be your guide.'**
  String get learnPlaceThePawns;

  /// No description provided for @learnPushingThe3rdPawn.
  ///
  /// In en, this message translates to:
  /// **'Pushing the 3rd pawn to open the bishop\'s diagonal is the most common first move. Make this move to continue.'**
  String get learnPushingThe3rdPawn;

  /// No description provided for @learnBoardSetupComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You know how to set up the shogi board.'**
  String get learnBoardSetupComplete;

  /// No description provided for @learnRepetition.
  ///
  /// In en, this message translates to:
  /// **'Repetition'**
  String get learnRepetition;

  /// No description provided for @learnFourfoldRepetitionIsADrawExcept.
  ///
  /// In en, this message translates to:
  /// **'Fourfold repetition is a draw, EXCEPT...'**
  String get learnFourfoldRepetitionIsADrawExcept;

  /// No description provided for @learnRepetitionIntro.
  ///
  /// In en, this message translates to:
  /// **'Fourfold repetition is a draw Perpetual check is a loss.'**
  String get learnRepetitionIntro;

  /// No description provided for @learnIfTheSamePositionOccurs.
  ///
  /// In en, this message translates to:
  /// **'If the same position occurs 4 times in Shogi, it is an automatic draw. This situation is called sennichite (千日手). Make the only legal move.'**
  String get learnIfTheSamePositionOccurs;

  /// No description provided for @learnPerpetualCheckIsALoss.
  ///
  /// In en, this message translates to:
  /// **'But, perpetually checking the opponent\'s king is a loss for the checking side. Unfortunately for your opponent, they don\'t know! Make the only legal move.'**
  String get learnPerpetualCheckIsALoss;

  /// No description provided for @learnBoardFlippedFindBestMove.
  ///
  /// In en, this message translates to:
  /// **'The board was just flipped. What is the best move here?'**
  String get learnBoardFlippedFindBestMove;

  /// No description provided for @learnRepetitionComplete.
  ///
  /// In en, this message translates to:
  /// **'The idea behind perpetual check being a loss is to prevent anyone from forcing a draw.'**
  String get learnRepetitionComplete;

  /// No description provided for @learnAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get learnAdvanced;

  /// No description provided for @learnPieceValue.
  ///
  /// In en, this message translates to:
  /// **'Piece value'**
  String get learnPieceValue;

  /// No description provided for @learnEvaluatePieceStrength.
  ///
  /// In en, this message translates to:
  /// **'Evaluate piece strength'**
  String get learnEvaluatePieceStrength;

  /// No description provided for @learnPieceValueIntroNew.
  ///
  /// In en, this message translates to:
  /// **'Pieces with high mobility have a higher value.\nThe king is priceless! Losing it means losing the game.'**
  String get learnPieceValueIntroNew;

  /// No description provided for @learnPawnsAreTheLeastValuable.
  ///
  /// In en, this message translates to:
  /// **'Pawns are the least valuable piece, followed by lances. Knights are slightly more valuable than lances.\nTake the most valuable piece.'**
  String get learnPawnsAreTheLeastValuable;

  /// No description provided for @learnKnightSilverGold.
  ///
  /// In en, this message translates to:
  /// **'Knight < Silver < Gold\nTake the most valuable piece without losing your own.'**
  String get learnKnightSilverGold;

  /// No description provided for @learnGoldBishopRook.
  ///
  /// In en, this message translates to:
  /// **'Gold < Bishop < Rook\nTake the most valuable piece.'**
  String get learnGoldBishopRook;

  /// No description provided for @learnTakeAllThePiecesStartingFromTheMost.
  ///
  /// In en, this message translates to:
  /// **'Take all the pieces in order, starting from the most valuable until the least valuable!'**
  String get learnTakeAllThePiecesStartingFromTheMost;

  /// No description provided for @learnAnExchangeIs.
  ///
  /// In en, this message translates to:
  /// **'An exchange is when you capture a piece, and lose another. Which is a better exchange? Silver-for-rook, or gold-for-knight?'**
  String get learnAnExchangeIs;

  /// No description provided for @learnTheOpponentJustGaveAway.
  ///
  /// In en, this message translates to:
  /// **'The opponent just gave away his valuable rook for free! Do you take it?'**
  String get learnTheOpponentJustGaveAway;

  /// No description provided for @learnYourKingsValueIsInfinite.
  ///
  /// In en, this message translates to:
  /// **'The king\'s value is infinite, compared to a rook. What is the best move here?'**
  String get learnYourKingsValueIsInfinite;

  /// No description provided for @learnTwoGeneralsAreBetter.
  ///
  /// In en, this message translates to:
  /// **'Two generals can be worth more than one major piece. A knight and lance can be better than a general. Find a way to sacrifice the bishop and win two generals.'**
  String get learnTwoGeneralsAreBetter;

  /// No description provided for @learnRememberWhichPieceIsTheMostValuable.
  ///
  /// In en, this message translates to:
  /// **'Do you remember which piece is the most valuable?'**
  String get learnRememberWhichPieceIsTheMostValuable;

  /// No description provided for @learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined.
  ///
  /// In en, this message translates to:
  /// **'The king is more valuable than every other piece combined. It may be OK to sacrifice pieces to attack the opponent\'s king. Just don\'t forget your own king\'s safety as well!'**
  String get learnRememberTheKingIsMoreValuableThanEveryOtherPieceCombined;

  /// No description provided for @learnWhatNext.
  ///
  /// In en, this message translates to:
  /// **'What next?'**
  String get learnWhatNext;

  /// No description provided for @learnYouKnowHowToPlayShogi.
  ///
  /// In en, this message translates to:
  /// **'You know how to play shogi, congratulations! Do you want to become a stronger player?'**
  String get learnYouKnowHowToPlayShogi;

  /// No description provided for @learnRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get learnRegister;

  /// No description provided for @learnGetAFreeLishogiAccount.
  ///
  /// In en, this message translates to:
  /// **'Get a free Lishogi account'**
  String get learnGetAFreeLishogiAccount;

  /// No description provided for @learnExerciseYourTacticalSkills.
  ///
  /// In en, this message translates to:
  /// **'Exercise your tactical skills'**
  String get learnExerciseYourTacticalSkills;

  /// No description provided for @learnShogiResources.
  ///
  /// In en, this message translates to:
  /// **'Shogi resources'**
  String get learnShogiResources;

  /// No description provided for @learnCuratedShogiResources.
  ///
  /// In en, this message translates to:
  /// **'See our curated list of shogi resources'**
  String get learnCuratedShogiResources;

  /// No description provided for @learnPlayPeople.
  ///
  /// In en, this message translates to:
  /// **'Play people'**
  String get learnPlayPeople;

  /// No description provided for @learnOpponentsFromAroundTheWorld.
  ///
  /// In en, this message translates to:
  /// **'Opponents from around the world'**
  String get learnOpponentsFromAroundTheWorld;

  /// No description provided for @learnPlayMachine.
  ///
  /// In en, this message translates to:
  /// **'Play machine'**
  String get learnPlayMachine;

  /// No description provided for @learnTestYourSkillsWithTheComputer.
  ///
  /// In en, this message translates to:
  /// **'Test your skills with the computer'**
  String get learnTestYourSkillsWithTheComputer;

  /// No description provided for @learnLetsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get learnLetsGo;

  /// No description provided for @learnStageX.
  ///
  /// In en, this message translates to:
  /// **'Stage {param}'**
  String learnStageX(String param);

  /// No description provided for @learnAwesome.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get learnAwesome;

  /// No description provided for @learnExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent!'**
  String get learnExcellent;

  /// No description provided for @learnGreatJob.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get learnGreatJob;

  /// No description provided for @learnPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect!'**
  String get learnPerfect;

  /// No description provided for @learnOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding!'**
  String get learnOutstanding;

  /// No description provided for @learnWayToGo.
  ///
  /// In en, this message translates to:
  /// **'Way to go!'**
  String get learnWayToGo;

  /// No description provided for @learnYesYesYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, yes, yes!'**
  String get learnYesYesYes;

  /// No description provided for @learnYoureGoodAtThis.
  ///
  /// In en, this message translates to:
  /// **'You\'re good at this!'**
  String get learnYoureGoodAtThis;

  /// No description provided for @learnNailedIt.
  ///
  /// In en, this message translates to:
  /// **'Nailed it.'**
  String get learnNailedIt;

  /// No description provided for @learnRightOn.
  ///
  /// In en, this message translates to:
  /// **'Right on!'**
  String get learnRightOn;

  /// No description provided for @learnStageXComplete.
  ///
  /// In en, this message translates to:
  /// **'Stage {param} complete'**
  String learnStageXComplete(String param);

  /// No description provided for @learnNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get learnNext;

  /// No description provided for @learnBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get learnBackToMenu;

  /// No description provided for @learnPuzzleFailed.
  ///
  /// In en, this message translates to:
  /// **'Puzzle failed!'**
  String get learnPuzzleFailed;

  /// No description provided for @learnRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get learnRetry;

  /// No description provided for @learnFailedToSaveScore.
  ///
  /// In en, this message translates to:
  /// **'Failed to save your score'**
  String get learnFailedToSaveScore;

  /// No description provided for @learnFailedToResetProgress.
  ///
  /// In en, this message translates to:
  /// **'Failed to reset your progress'**
  String get learnFailedToResetProgress;

  /// No description provided for @patronDonate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get patronDonate;

  /// No description provided for @patronLishogiPatron.
  ///
  /// In en, this message translates to:
  /// **'Lishogi Patron'**
  String get patronLishogiPatron;

  /// No description provided for @patronBecomePatron.
  ///
  /// In en, this message translates to:
  /// **'Become a Lishogi Patron'**
  String get patronBecomePatron;

  /// No description provided for @perfStatPerfStats.
  ///
  /// In en, this message translates to:
  /// **'{param} stats'**
  String perfStatPerfStats(String param);

  /// No description provided for @perfStatViewTheGames.
  ///
  /// In en, this message translates to:
  /// **'View the games'**
  String get perfStatViewTheGames;

  /// No description provided for @perfStatProvisional.
  ///
  /// In en, this message translates to:
  /// **'provisional'**
  String get perfStatProvisional;

  /// No description provided for @perfStatNotEnoughRatedGames.
  ///
  /// In en, this message translates to:
  /// **'Not enough rated games have been played to establish a reliable rating.'**
  String get perfStatNotEnoughRatedGames;

  /// No description provided for @perfStatProgressOverLastXGames.
  ///
  /// In en, this message translates to:
  /// **'Progression over the last {param} games:'**
  String perfStatProgressOverLastXGames(String param);

  /// No description provided for @perfStatRatingDeviation.
  ///
  /// In en, this message translates to:
  /// **'Rating deviation: {param}.'**
  String perfStatRatingDeviation(String param);

  /// No description provided for @perfStatRatingDeviationHelp.
  ///
  /// In en, this message translates to:
  /// **'Lower value means the rating is more stable. Above {param}, the rating is considered provisional.'**
  String perfStatRatingDeviationHelp(String param);

  /// No description provided for @perfStatTotalGames.
  ///
  /// In en, this message translates to:
  /// **'Total games'**
  String get perfStatTotalGames;

  /// No description provided for @perfStatRatedGames.
  ///
  /// In en, this message translates to:
  /// **'Rated games'**
  String get perfStatRatedGames;

  /// No description provided for @perfStatTournamentGames.
  ///
  /// In en, this message translates to:
  /// **'Tournament games'**
  String get perfStatTournamentGames;

  /// No description provided for @perfStatBerserkedGames.
  ///
  /// In en, this message translates to:
  /// **'Berserked games'**
  String get perfStatBerserkedGames;

  /// No description provided for @perfStatTimeSpentPlaying.
  ///
  /// In en, this message translates to:
  /// **'Time spent playing'**
  String get perfStatTimeSpentPlaying;

  /// No description provided for @perfStatAverageOpponent.
  ///
  /// In en, this message translates to:
  /// **'Average opponent'**
  String get perfStatAverageOpponent;

  /// No description provided for @perfStatVictories.
  ///
  /// In en, this message translates to:
  /// **'Victories'**
  String get perfStatVictories;

  /// No description provided for @perfStatDefeats.
  ///
  /// In en, this message translates to:
  /// **'Defeats'**
  String get perfStatDefeats;

  /// No description provided for @perfStatDisconnections.
  ///
  /// In en, this message translates to:
  /// **'Disconnections'**
  String get perfStatDisconnections;

  /// No description provided for @perfStatNotEnoughGames.
  ///
  /// In en, this message translates to:
  /// **'Not enough games played'**
  String get perfStatNotEnoughGames;

  /// No description provided for @perfStatHighestRating.
  ///
  /// In en, this message translates to:
  /// **'Highest rating: {param}'**
  String perfStatHighestRating(String param);

  /// No description provided for @perfStatLowestRating.
  ///
  /// In en, this message translates to:
  /// **'Lowest rating: {param}'**
  String perfStatLowestRating(String param);

  /// No description provided for @perfStatFromXToY.
  ///
  /// In en, this message translates to:
  /// **'from {param1} to {param2}'**
  String perfStatFromXToY(String param1, String param2);

  /// No description provided for @perfStatWinningStreak.
  ///
  /// In en, this message translates to:
  /// **'Winning streak'**
  String get perfStatWinningStreak;

  /// No description provided for @perfStatLosingStreak.
  ///
  /// In en, this message translates to:
  /// **'Losing streak'**
  String get perfStatLosingStreak;

  /// No description provided for @perfStatLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {param}'**
  String perfStatLongestStreak(String param);

  /// No description provided for @perfStatCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak: {param}'**
  String perfStatCurrentStreak(String param);

  /// No description provided for @perfStatBestRated.
  ///
  /// In en, this message translates to:
  /// **'Best rated victories'**
  String get perfStatBestRated;

  /// No description provided for @perfStatWorstRated.
  ///
  /// In en, this message translates to:
  /// **'Worst rated defeats'**
  String get perfStatWorstRated;

  /// No description provided for @perfStatGamesInARow.
  ///
  /// In en, this message translates to:
  /// **'Games played in a row'**
  String get perfStatGamesInARow;

  /// No description provided for @perfStatLessThanOneHour.
  ///
  /// In en, this message translates to:
  /// **'Less than one hour between games'**
  String get perfStatLessThanOneHour;

  /// No description provided for @perfStatMaxTimePlaying.
  ///
  /// In en, this message translates to:
  /// **'Max time spent playing'**
  String get perfStatMaxTimePlaying;

  /// No description provided for @perfStatNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get perfStatNow;

  /// No description provided for @piecesPawn.
  ///
  /// In en, this message translates to:
  /// **'Pawn'**
  String get piecesPawn;

  /// No description provided for @piecesLance.
  ///
  /// In en, this message translates to:
  /// **'Lance'**
  String get piecesLance;

  /// No description provided for @piecesKnight.
  ///
  /// In en, this message translates to:
  /// **'Knight'**
  String get piecesKnight;

  /// No description provided for @piecesSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get piecesSilver;

  /// No description provided for @piecesGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get piecesGold;

  /// No description provided for @piecesBishop.
  ///
  /// In en, this message translates to:
  /// **'Bishop'**
  String get piecesBishop;

  /// No description provided for @piecesRook.
  ///
  /// In en, this message translates to:
  /// **'Rook'**
  String get piecesRook;

  /// No description provided for @piecesKing.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get piecesKing;

  /// No description provided for @piecesTokin.
  ///
  /// In en, this message translates to:
  /// **'Tokin'**
  String get piecesTokin;

  /// No description provided for @piecesPromotedlance.
  ///
  /// In en, this message translates to:
  /// **'Promoted lance'**
  String get piecesPromotedlance;

  /// No description provided for @piecesPromotedknight.
  ///
  /// In en, this message translates to:
  /// **'Promoted knight'**
  String get piecesPromotedknight;

  /// No description provided for @piecesPromotedsilver.
  ///
  /// In en, this message translates to:
  /// **'Promoted silver'**
  String get piecesPromotedsilver;

  /// No description provided for @piecesHorse.
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get piecesHorse;

  /// No description provided for @piecesDragon.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get piecesDragon;

  /// No description provided for @preferencesPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesPreferences;

  /// No description provided for @preferencesGameDisplay.
  ///
  /// In en, this message translates to:
  /// **'Game display'**
  String get preferencesGameDisplay;

  /// No description provided for @preferencesBoardLayout.
  ///
  /// In en, this message translates to:
  /// **'Game board layout'**
  String get preferencesBoardLayout;

  /// No description provided for @preferencesDefaultBoardLayout.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get preferencesDefaultBoardLayout;

  /// No description provided for @preferencesClearHands.
  ///
  /// In en, this message translates to:
  /// **'Hide ghosts of pieces in hand'**
  String get preferencesClearHands;

  /// No description provided for @preferencesHandsBackground.
  ///
  /// In en, this message translates to:
  /// **'Show background behind pieces in hand'**
  String get preferencesHandsBackground;

  /// No description provided for @preferencesPieceAnimation.
  ///
  /// In en, this message translates to:
  /// **'Piece animation'**
  String get preferencesPieceAnimation;

  /// No description provided for @preferencesBoardHighlightsLastDests.
  ///
  /// In en, this message translates to:
  /// **'Board highlights - last move/drop'**
  String get preferencesBoardHighlightsLastDests;

  /// No description provided for @preferencesBoardHighlightsCheck.
  ///
  /// In en, this message translates to:
  /// **'Board highlights - check'**
  String get preferencesBoardHighlightsCheck;

  /// No description provided for @preferencesPieceDestinations.
  ///
  /// In en, this message translates to:
  /// **'Piece destinations (valid moves and premoves)'**
  String get preferencesPieceDestinations;

  /// No description provided for @preferencesDropDestinations.
  ///
  /// In en, this message translates to:
  /// **'Drop destinations (valid drops and predrops)'**
  String get preferencesDropDestinations;

  /// No description provided for @preferencesBoardCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Board coordinates'**
  String get preferencesBoardCoordinates;

  /// No description provided for @preferencesMoveListWhilePlaying.
  ///
  /// In en, this message translates to:
  /// **'Move list while playing'**
  String get preferencesMoveListWhilePlaying;

  /// No description provided for @preferencesColorName.
  ///
  /// In en, this message translates to:
  /// **'Name used for individual players'**
  String get preferencesColorName;

  /// No description provided for @preferencesDisplayTouchSquareOverlay.
  ///
  /// In en, this message translates to:
  /// **'Square highlight overlay on touch devices'**
  String get preferencesDisplayTouchSquareOverlay;

  /// No description provided for @preferencesZenMode.
  ///
  /// In en, this message translates to:
  /// **'Zen mode'**
  String get preferencesZenMode;

  /// No description provided for @preferencesDisplayBoardResizeHandle.
  ///
  /// In en, this message translates to:
  /// **'Show board resize handle'**
  String get preferencesDisplayBoardResizeHandle;

  /// No description provided for @preferencesOnlyOnInitialPosition.
  ///
  /// In en, this message translates to:
  /// **'Only on initial position'**
  String get preferencesOnlyOnInitialPosition;

  /// No description provided for @preferencesShogiClock.
  ///
  /// In en, this message translates to:
  /// **'Shogi clock'**
  String get preferencesShogiClock;

  /// No description provided for @preferencesTenthsOfSeconds.
  ///
  /// In en, this message translates to:
  /// **'Tenths of seconds'**
  String get preferencesTenthsOfSeconds;

  /// No description provided for @preferencesWhenTimeRemainingLessThanTenSeconds.
  ///
  /// In en, this message translates to:
  /// **'When time remaining < 10 seconds'**
  String get preferencesWhenTimeRemainingLessThanTenSeconds;

  /// No description provided for @preferencesSoundWhenTimeGetsCritical.
  ///
  /// In en, this message translates to:
  /// **'Sound when time gets critical'**
  String get preferencesSoundWhenTimeGetsCritical;

  /// No description provided for @preferencesGiveMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Give more time'**
  String get preferencesGiveMoreTime;

  /// No description provided for @preferencesGameBehavior.
  ///
  /// In en, this message translates to:
  /// **'Game behaviour'**
  String get preferencesGameBehavior;

  /// No description provided for @preferencesHowDoYouMovePieces.
  ///
  /// In en, this message translates to:
  /// **'How do you move pieces?'**
  String get preferencesHowDoYouMovePieces;

  /// No description provided for @preferencesClickTwoSquares.
  ///
  /// In en, this message translates to:
  /// **'Click two squares'**
  String get preferencesClickTwoSquares;

  /// No description provided for @preferencesDragPiece.
  ///
  /// In en, this message translates to:
  /// **'Drag a piece'**
  String get preferencesDragPiece;

  /// No description provided for @preferencesBothClicksAndDrag.
  ///
  /// In en, this message translates to:
  /// **'Either'**
  String get preferencesBothClicksAndDrag;

  /// No description provided for @preferencesPremovesPlayingDuringOpponentTurn.
  ///
  /// In en, this message translates to:
  /// **'Premoves (playing during opponent turn)'**
  String get preferencesPremovesPlayingDuringOpponentTurn;

  /// No description provided for @preferencesTakebacksWithOpponentApproval.
  ///
  /// In en, this message translates to:
  /// **'Takebacks (with opponent approval)'**
  String get preferencesTakebacksWithOpponentApproval;

  /// No description provided for @preferencesInCasualGamesOnly.
  ///
  /// In en, this message translates to:
  /// **'In casual games only'**
  String get preferencesInCasualGamesOnly;

  /// No description provided for @preferencesMoveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Move confirmation'**
  String get preferencesMoveConfirmation;

  /// No description provided for @preferencesInCorrespondenceGames.
  ///
  /// In en, this message translates to:
  /// **'Correspondence games'**
  String get preferencesInCorrespondenceGames;

  /// No description provided for @preferencesCorrespondenceAndUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Correspondence and unlimited'**
  String get preferencesCorrespondenceAndUnlimited;

  /// No description provided for @preferencesConfirmResignationAndDrawOffers.
  ///
  /// In en, this message translates to:
  /// **'Confirm resignation and draw offers'**
  String get preferencesConfirmResignationAndDrawOffers;

  /// No description provided for @preferencesInputMovesWithTheKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Input moves with the keyboard'**
  String get preferencesInputMovesWithTheKeyboard;

  /// No description provided for @preferencesScrollOnTheBoardToReplayMoves.
  ///
  /// In en, this message translates to:
  /// **'Scroll on the board to replay moves'**
  String get preferencesScrollOnTheBoardToReplayMoves;

  /// No description provided for @preferencesWesternNotation.
  ///
  /// In en, this message translates to:
  /// **'Western notation'**
  String get preferencesWesternNotation;

  /// No description provided for @preferencesJapaneseNotation.
  ///
  /// In en, this message translates to:
  /// **'Japanese notatation'**
  String get preferencesJapaneseNotation;

  /// No description provided for @preferencesKitaoKawasakiNotation.
  ///
  /// In en, this message translates to:
  /// **'Kitao-Kawasaki notation'**
  String get preferencesKitaoKawasakiNotation;

  /// No description provided for @preferencesKifNotation.
  ///
  /// In en, this message translates to:
  /// **'Kif notation'**
  String get preferencesKifNotation;

  /// No description provided for @preferencesYorozuyaNotation.
  ///
  /// In en, this message translates to:
  /// **'Yorozuya notation'**
  String get preferencesYorozuyaNotation;

  /// No description provided for @preferencesYourPreferencesHaveBeenSaved.
  ///
  /// In en, this message translates to:
  /// **'Your preferences have been saved.'**
  String get preferencesYourPreferencesHaveBeenSaved;

  /// No description provided for @preferencesSmallMoves.
  ///
  /// In en, this message translates to:
  /// **'Small moves'**
  String get preferencesSmallMoves;

  /// No description provided for @preferencesTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get preferencesTraditional;

  /// No description provided for @preferencesAudibleClocks.
  ///
  /// In en, this message translates to:
  /// **'Clocks allowed to make sounds'**
  String get preferencesAudibleClocks;

  /// No description provided for @preferencesSystemSound.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get preferencesSystemSound;

  /// No description provided for @preferencesMyClock.
  ///
  /// In en, this message translates to:
  /// **'My clock'**
  String get preferencesMyClock;

  /// No description provided for @preferencesMyAndOpponentClock.
  ///
  /// In en, this message translates to:
  /// **'My and my opponent\'s clock'**
  String get preferencesMyAndOpponentClock;

  /// No description provided for @preferencesAllClocks.
  ///
  /// In en, this message translates to:
  /// **'All clocks'**
  String get preferencesAllClocks;

  /// No description provided for @preferencesNoFlags.
  ///
  /// In en, this message translates to:
  /// **'Hide all flags'**
  String get preferencesNoFlags;

  /// No description provided for @preferencesNoRanks.
  ///
  /// In en, this message translates to:
  /// **'Hide all ranks'**
  String get preferencesNoRanks;

  /// No description provided for @puzzlePuzzleThemes.
  ///
  /// In en, this message translates to:
  /// **'Puzzle themes'**
  String get puzzlePuzzleThemes;

  /// No description provided for @puzzleRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get puzzleRecommended;

  /// No description provided for @puzzlePhases.
  ///
  /// In en, this message translates to:
  /// **'Phases'**
  String get puzzlePhases;

  /// No description provided for @puzzleMotifs.
  ///
  /// In en, this message translates to:
  /// **'Motifs'**
  String get puzzleMotifs;

  /// No description provided for @puzzleLengths.
  ///
  /// In en, this message translates to:
  /// **'Lengths'**
  String get puzzleLengths;

  /// No description provided for @puzzleMates.
  ///
  /// In en, this message translates to:
  /// **'Mates'**
  String get puzzleMates;

  /// No description provided for @puzzleGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get puzzleGoals;

  /// No description provided for @puzzleOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get puzzleOrigin;

  /// No description provided for @puzzleDidYouLikeThisPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Did you like this puzzle?'**
  String get puzzleDidYouLikeThisPuzzle;

  /// No description provided for @puzzleVoteToLoadNextOne.
  ///
  /// In en, this message translates to:
  /// **'Vote to load the next one!'**
  String get puzzleVoteToLoadNextOne;

  /// No description provided for @puzzleYourPuzzleRatingX.
  ///
  /// In en, this message translates to:
  /// **'Your puzzle rating: {param}'**
  String puzzleYourPuzzleRatingX(String param);

  /// No description provided for @puzzleFindTheBestMoveForX.
  ///
  /// In en, this message translates to:
  /// **'Find the best move for {param}.'**
  String puzzleFindTheBestMoveForX(String param);

  /// No description provided for @puzzleToGetPersonalizedPuzzles.
  ///
  /// In en, this message translates to:
  /// **'To get personalized puzzles:'**
  String get puzzleToGetPersonalizedPuzzles;

  /// No description provided for @puzzlePuzzleId.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {param}'**
  String puzzlePuzzleId(String param);

  /// No description provided for @puzzlePuzzleOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Puzzle of the day'**
  String get puzzlePuzzleOfTheDay;

  /// No description provided for @puzzleClickToSolve.
  ///
  /// In en, this message translates to:
  /// **'Click to solve'**
  String get puzzleClickToSolve;

  /// No description provided for @puzzleBestMove.
  ///
  /// In en, this message translates to:
  /// **'Best move!'**
  String get puzzleBestMove;

  /// No description provided for @puzzleKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going…'**
  String get puzzleKeepGoing;

  /// No description provided for @puzzlePuzzleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get puzzlePuzzleSuccess;

  /// No description provided for @puzzlePuzzleComplete.
  ///
  /// In en, this message translates to:
  /// **'Puzzle complete!'**
  String get puzzlePuzzleComplete;

  /// No description provided for @puzzleNotTheMove.
  ///
  /// In en, this message translates to:
  /// **'That\'s not the move!'**
  String get puzzleNotTheMove;

  /// No description provided for @puzzleTrySomethingElse.
  ///
  /// In en, this message translates to:
  /// **'Try something else.'**
  String get puzzleTrySomethingElse;

  /// No description provided for @puzzleRatingX.
  ///
  /// In en, this message translates to:
  /// **'Rating: {param}'**
  String puzzleRatingX(String param);

  /// No description provided for @puzzleHidden.
  ///
  /// In en, this message translates to:
  /// **'hidden'**
  String get puzzleHidden;

  /// No description provided for @puzzlePuzzleSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {param}'**
  String puzzlePuzzleSource(String param);

  /// No description provided for @puzzleContinueTraining.
  ///
  /// In en, this message translates to:
  /// **'Continue training'**
  String get puzzleContinueTraining;

  /// No description provided for @puzzleDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty level'**
  String get puzzleDifficultyLevel;

  /// No description provided for @puzzleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get puzzleNormal;

  /// No description provided for @puzzleEasier.
  ///
  /// In en, this message translates to:
  /// **'Easier'**
  String get puzzleEasier;

  /// No description provided for @puzzleEasiest.
  ///
  /// In en, this message translates to:
  /// **'Easiest'**
  String get puzzleEasiest;

  /// No description provided for @puzzleHarder.
  ///
  /// In en, this message translates to:
  /// **'Harder'**
  String get puzzleHarder;

  /// No description provided for @puzzleHardest.
  ///
  /// In en, this message translates to:
  /// **'Hardest'**
  String get puzzleHardest;

  /// No description provided for @puzzleAddAnotherTheme.
  ///
  /// In en, this message translates to:
  /// **'Add another theme'**
  String get puzzleAddAnotherTheme;

  /// No description provided for @puzzleJumpToNextPuzzleImmediately.
  ///
  /// In en, this message translates to:
  /// **'Jump to next puzzle immediately'**
  String get puzzleJumpToNextPuzzleImmediately;

  /// No description provided for @puzzlePuzzleDashboard.
  ///
  /// In en, this message translates to:
  /// **'Puzzle dashboard'**
  String get puzzlePuzzleDashboard;

  /// No description provided for @puzzlePuzzleDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Train, analyse, improve'**
  String get puzzlePuzzleDashboardSubtitle;

  /// No description provided for @puzzleImprovementAreas.
  ///
  /// In en, this message translates to:
  /// **'Improvement areas'**
  String get puzzleImprovementAreas;

  /// No description provided for @puzzleImprovementAreasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Train these to optimize your progress!'**
  String get puzzleImprovementAreasSubtitle;

  /// No description provided for @puzzleStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get puzzleStrengths;

  /// No description provided for @puzzleStrengthsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You perform the best in these themes'**
  String get puzzleStrengthsSubtitle;

  /// No description provided for @puzzleHistory.
  ///
  /// In en, this message translates to:
  /// **'Puzzle history'**
  String get puzzleHistory;

  /// No description provided for @puzzleSolved.
  ///
  /// In en, this message translates to:
  /// **'solved'**
  String get puzzleSolved;

  /// No description provided for @puzzleFailed.
  ///
  /// In en, this message translates to:
  /// **'failed'**
  String get puzzleFailed;

  /// No description provided for @puzzleFromMyGames.
  ///
  /// In en, this message translates to:
  /// **'From my games'**
  String get puzzleFromMyGames;

  /// No description provided for @puzzleLookupOfPlayer.
  ///
  /// In en, this message translates to:
  /// **'Lookup puzzles from a player\'s games'**
  String get puzzleLookupOfPlayer;

  /// No description provided for @puzzleFromXGames.
  ///
  /// In en, this message translates to:
  /// **'Puzzles from {param}\' games'**
  String puzzleFromXGames(String param);

  /// No description provided for @puzzleSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Puzzle submissions'**
  String get puzzleSubmissions;

  /// No description provided for @puzzleSearchPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Search puzzles'**
  String get puzzleSearchPuzzles;

  /// No description provided for @puzzleFromXGamesFound.
  ///
  /// In en, this message translates to:
  /// **'{param1} puzzles found in {param2} games'**
  String puzzleFromXGamesFound(String param1, String param2);

  /// No description provided for @puzzleMarkedForDeletion.
  ///
  /// In en, this message translates to:
  /// **'This puzzle is marked for deletion'**
  String get puzzleMarkedForDeletion;

  /// No description provided for @puzzleNothingToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show.'**
  String get puzzleNothingToShow;

  /// No description provided for @puzzlePlayMorePuzzles.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show, go play some more puzzles!'**
  String get puzzlePlayMorePuzzles;

  /// No description provided for @puzzlePlayPuzzlesFirst.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show, go play some puzzles first!'**
  String get puzzlePlayPuzzlesFirst;

  /// No description provided for @puzzleMetricPlayed.
  ///
  /// In en, this message translates to:
  /// **'played'**
  String get puzzleMetricPlayed;

  /// No description provided for @puzzleMetricPerformance.
  ///
  /// In en, this message translates to:
  /// **'performance'**
  String get puzzleMetricPerformance;

  /// No description provided for @puzzleMetricSolved.
  ///
  /// In en, this message translates to:
  /// **'solved'**
  String get puzzleMetricSolved;

  /// No description provided for @puzzleMetricToReplay.
  ///
  /// In en, this message translates to:
  /// **'to replay'**
  String get puzzleMetricToReplay;

  /// No description provided for @puzzleSubmitNewPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Submit new puzzles'**
  String get puzzleSubmitNewPuzzles;

  /// No description provided for @puzzleSubmitIntro.
  ///
  /// In en, this message translates to:
  /// **'If you found an interesting position and want to share the problem with others, you can submit it here.'**
  String get puzzleSubmitIntro;

  /// No description provided for @puzzleSubmitOneSolution.
  ///
  /// In en, this message translates to:
  /// **'A puzzle should have only one possible solution. You can check this on the analysis board with the engine set to output multiple pvs.'**
  String get puzzleSubmitOneSolution;

  /// No description provided for @puzzleSubmitQueue.
  ///
  /// In en, this message translates to:
  /// **'Puzzle will be verified by Lishogi together with generating solution and themes. Submitted puzzles are put into a queue and it might take days before they appear publicly.'**
  String get puzzleSubmitQueue;

  /// No description provided for @puzzleSubmitRejection.
  ///
  /// In en, this message translates to:
  /// **'Lishogi usually has to go through thousands of positions before a puzzle is found, so the puzzles you submit might be rejected.'**
  String get puzzleSubmitRejection;

  /// No description provided for @puzzleSubmitAuthorship.
  ///
  /// In en, this message translates to:
  /// **'Submit only puzzles you have authored, have the consent of the author or puzzles that are in public domain.'**
  String get puzzleSubmitAuthorship;

  /// No description provided for @puzzlePuzzlesInSfen.
  ///
  /// In en, this message translates to:
  /// **'Puzzles in SFEN format'**
  String get puzzlePuzzlesInSfen;

  /// No description provided for @puzzleOneSfenPerLineX.
  ///
  /// In en, this message translates to:
  /// **'One SFEN per line (max {param})'**
  String puzzleOneSfenPerLineX(String param);

  /// No description provided for @puzzleSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get puzzleSource;

  /// No description provided for @puzzleSourceHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional - will be shown next to the puzzle'**
  String get puzzleSourceHelp;

  /// No description provided for @puzzleTooManySubmittedX.
  ///
  /// In en, this message translates to:
  /// **'You can submit at most {param} positions per day. Try again later.'**
  String puzzleTooManySubmittedX(String param);

  /// No description provided for @puzzleNoPuzzlesFromGames.
  ///
  /// In en, this message translates to:
  /// **'You have no puzzles in the database, but Lishogi still loves you very much.'**
  String get puzzleNoPuzzlesFromGames;

  /// No description provided for @puzzleNoSubmissions.
  ///
  /// In en, this message translates to:
  /// **'You have not submitted any puzzles, but you can always change that.'**
  String get puzzleNoSubmissions;

  /// No description provided for @puzzlePlayerGames.
  ///
  /// In en, this message translates to:
  /// **'Player games'**
  String get puzzlePlayerGames;

  /// No description provided for @puzzlePlayerGamesDescription.
  ///
  /// In en, this message translates to:
  /// **'Lookup puzzles generated from your games, or from another player\'s games.'**
  String get puzzlePlayerGamesDescription;

  /// No description provided for @puzzleNoMorePuzzles.
  ///
  /// In en, this message translates to:
  /// **'No more puzzles available! Try another theme.'**
  String get puzzleNoMorePuzzles;

  /// No description provided for @puzzleUnknownAuthor.
  ///
  /// In en, this message translates to:
  /// **'Unknown author'**
  String get puzzleUnknownAuthor;

  /// No description provided for @puzzleReplayingXPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Replaying {param} puzzles'**
  String puzzleReplayingXPuzzles(String param);

  /// No description provided for @puzzlePlayedXTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played {count} time} other{Played {count} times}}'**
  String puzzlePlayedXTimes(int count);

  /// No description provided for @puzzleSubmissionsBeingVerified.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Puzzles you have submitted are being verified ({count} puzzle in queue). Thank you!} other{Puzzles you have submitted are being verified ({count} puzzles in queue). Thank you!}}'**
  String puzzleSubmissionsBeingVerified(int count);

  /// No description provided for @puzzleNbSubmittedByX.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} puzzle submitted by {param2}} other{{count} puzzles submitted by {param2}}}'**
  String puzzleNbSubmittedByX(int count, String param2);

  /// No description provided for @puzzleNbInQueue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} puzzle in queue} other{{count} puzzles in queue}}'**
  String puzzleNbInQueue(int count);

  /// No description provided for @puzzleThemeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get puzzleThemeAdvantage;

  /// No description provided for @puzzleThemeAdvantageDescription.
  ///
  /// In en, this message translates to:
  /// **'Seize your chance to get a decisive advantage.'**
  String get puzzleThemeAdvantageDescription;

  /// No description provided for @puzzleThemeCrushing.
  ///
  /// In en, this message translates to:
  /// **'Crushing'**
  String get puzzleThemeCrushing;

  /// No description provided for @puzzleThemeCrushingDescription.
  ///
  /// In en, this message translates to:
  /// **'Spot the opponent blunder to obtain a crushing advantage.'**
  String get puzzleThemeCrushingDescription;

  /// No description provided for @puzzleThemeEquality.
  ///
  /// In en, this message translates to:
  /// **'Equality'**
  String get puzzleThemeEquality;

  /// No description provided for @puzzleThemeEqualityDescription.
  ///
  /// In en, this message translates to:
  /// **'Come back from a losing position, and secure a draw or a balanced position.'**
  String get puzzleThemeEqualityDescription;

  /// No description provided for @puzzleThemeEndgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get puzzleThemeEndgame;

  /// No description provided for @puzzleThemeEndgameDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic during the last phase of the game.'**
  String get puzzleThemeEndgameDescription;

  /// No description provided for @puzzleThemeFork.
  ///
  /// In en, this message translates to:
  /// **'Fork'**
  String get puzzleThemeFork;

  /// No description provided for @puzzleThemeForkDescription.
  ///
  /// In en, this message translates to:
  /// **'A move where the moved piece attacks two opponent pieces at once.'**
  String get puzzleThemeForkDescription;

  /// No description provided for @puzzleThemeLong.
  ///
  /// In en, this message translates to:
  /// **'Long puzzle'**
  String get puzzleThemeLong;

  /// No description provided for @puzzleThemeLongDescription.
  ///
  /// In en, this message translates to:
  /// **'Five moves to win.'**
  String get puzzleThemeLongDescription;

  /// No description provided for @puzzleThemeMate.
  ///
  /// In en, this message translates to:
  /// **'Mate'**
  String get puzzleThemeMate;

  /// No description provided for @puzzleThemeMateDescription.
  ///
  /// In en, this message translates to:
  /// **'Win the game with style.'**
  String get puzzleThemeMateDescription;

  /// No description provided for @puzzleThemeMateIn1.
  ///
  /// In en, this message translates to:
  /// **'Mate in 1'**
  String get puzzleThemeMateIn1;

  /// No description provided for @puzzleThemeMateIn1Description.
  ///
  /// In en, this message translates to:
  /// **'Deliver checkmate in one move.'**
  String get puzzleThemeMateIn1Description;

  /// No description provided for @puzzleThemeMateIn3.
  ///
  /// In en, this message translates to:
  /// **'Mate in 3'**
  String get puzzleThemeMateIn3;

  /// No description provided for @puzzleThemeMateIn3Description.
  ///
  /// In en, this message translates to:
  /// **'Deliver checkmate in three moves.'**
  String get puzzleThemeMateIn3Description;

  /// No description provided for @puzzleThemeMateIn5.
  ///
  /// In en, this message translates to:
  /// **'Mate in 5'**
  String get puzzleThemeMateIn5;

  /// No description provided for @puzzleThemeMateIn5Description.
  ///
  /// In en, this message translates to:
  /// **'Deliver checkmate in five moves.'**
  String get puzzleThemeMateIn5Description;

  /// No description provided for @puzzleThemeMateIn7.
  ///
  /// In en, this message translates to:
  /// **'Mate in 7'**
  String get puzzleThemeMateIn7;

  /// No description provided for @puzzleThemeMateIn7Description.
  ///
  /// In en, this message translates to:
  /// **'Deliver checkmate in seven moves.'**
  String get puzzleThemeMateIn7Description;

  /// No description provided for @puzzleThemeMateIn9.
  ///
  /// In en, this message translates to:
  /// **'Mate in 9 or more'**
  String get puzzleThemeMateIn9;

  /// No description provided for @puzzleThemeMateIn9Description.
  ///
  /// In en, this message translates to:
  /// **'Figure out a long mating sequence.'**
  String get puzzleThemeMateIn9Description;

  /// No description provided for @puzzleThemeMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get puzzleThemeMiddlegame;

  /// No description provided for @puzzleThemeMiddlegameDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic during the second phase of the game.'**
  String get puzzleThemeMiddlegameDescription;

  /// No description provided for @puzzleThemeOneMove.
  ///
  /// In en, this message translates to:
  /// **'One-move puzzle'**
  String get puzzleThemeOneMove;

  /// No description provided for @puzzleThemeOneMoveDescription.
  ///
  /// In en, this message translates to:
  /// **'A puzzle that is only one move long.'**
  String get puzzleThemeOneMoveDescription;

  /// No description provided for @puzzleThemeOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get puzzleThemeOpening;

  /// No description provided for @puzzleThemeOpeningDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic during the first phase of the game.'**
  String get puzzleThemeOpeningDescription;

  /// No description provided for @puzzleThemePin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get puzzleThemePin;

  /// No description provided for @puzzleThemePinDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic involving pins, where a piece is unable to move without revealing an attack on a higher value piece.'**
  String get puzzleThemePinDescription;

  /// No description provided for @puzzleThemeSacrifice.
  ///
  /// In en, this message translates to:
  /// **'Sacrifice'**
  String get puzzleThemeSacrifice;

  /// No description provided for @puzzleThemeSacrificeDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic involving giving up material in the short-term, to gain an advantage again after a forced sequence of moves.'**
  String get puzzleThemeSacrificeDescription;

  /// No description provided for @puzzleThemeShort.
  ///
  /// In en, this message translates to:
  /// **'Short puzzle'**
  String get puzzleThemeShort;

  /// No description provided for @puzzleThemeShortDescription.
  ///
  /// In en, this message translates to:
  /// **'Three moves to win.'**
  String get puzzleThemeShortDescription;

  /// No description provided for @puzzleThemeHealthyMix.
  ///
  /// In en, this message translates to:
  /// **'Healthy mix'**
  String get puzzleThemeHealthyMix;

  /// No description provided for @puzzleThemeHealthyMixDescription.
  ///
  /// In en, this message translates to:
  /// **'A bit of everything. You don\'t know what to expect, so you remain ready for anything! Just like in real games.'**
  String get puzzleThemeHealthyMixDescription;

  /// No description provided for @puzzleThemeTsume.
  ///
  /// In en, this message translates to:
  /// **'Tsume'**
  String get puzzleThemeTsume;

  /// No description provided for @puzzleThemeTsumeDescription.
  ///
  /// In en, this message translates to:
  /// **'Your goal is to checkmate your opponent. Every move you make has to be a check.'**
  String get puzzleThemeTsumeDescription;

  /// No description provided for @puzzleThemeStrikingPawn.
  ///
  /// In en, this message translates to:
  /// **'Striking pawn'**
  String get puzzleThemeStrikingPawn;

  /// No description provided for @puzzleThemeStrikingPawnDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactitc involving dropping a pawn in front of opponent\'s piece and attacking it.'**
  String get puzzleThemeStrikingPawnDescription;

  /// No description provided for @puzzleThemeJoiningPawn.
  ///
  /// In en, this message translates to:
  /// **'Joining pawn'**
  String get puzzleThemeJoiningPawn;

  /// No description provided for @puzzleThemeJoiningPawnDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic in which a pawn is sacrificially dropped in front of opponent\'s piece.'**
  String get puzzleThemeJoiningPawnDescription;

  /// No description provided for @puzzleThemeEdgeAttack.
  ///
  /// In en, this message translates to:
  /// **'Edge attack'**
  String get puzzleThemeEdgeAttack;

  /// No description provided for @puzzleThemeEdgeAttackDescription.
  ///
  /// In en, this message translates to:
  /// **'A tactic involving attacking opponent\'s first or ninth file.'**
  String get puzzleThemeEdgeAttackDescription;

  /// No description provided for @puzzleThemeVeryLong.
  ///
  /// In en, this message translates to:
  /// **'Very long puzzle'**
  String get puzzleThemeVeryLong;

  /// No description provided for @puzzleThemeVeryLongDescription.
  ///
  /// In en, this message translates to:
  /// **'Seven moves or more to win.'**
  String get puzzleThemeVeryLongDescription;

  /// No description provided for @puzzleThemeLishogiGames.
  ///
  /// In en, this message translates to:
  /// **'From Lishogi games'**
  String get puzzleThemeLishogiGames;

  /// No description provided for @puzzleThemeLishogiGamesDescription.
  ///
  /// In en, this message translates to:
  /// **'Puzzles generated from games played on Lishogi.'**
  String get puzzleThemeLishogiGamesDescription;

  /// No description provided for @puzzleThemeOtherSources.
  ///
  /// In en, this message translates to:
  /// **'From other sources'**
  String get puzzleThemeOtherSources;

  /// No description provided for @puzzleThemeOtherSourcesDescription.
  ///
  /// In en, this message translates to:
  /// **'Many thanks to everyone who submitted or allowed Lishogi to use these puzzles!'**
  String get puzzleThemeOtherSourcesDescription;

  /// No description provided for @searchSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchSearch;

  /// No description provided for @settingsSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsSettings;

  /// No description provided for @settingsCloseAccount.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get settingsCloseAccount;

  /// No description provided for @settingsClosingIsDefinitive.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close your account?'**
  String get settingsClosingIsDefinitive;

  /// No description provided for @settingsCantOpenSimilarAccount.
  ///
  /// In en, this message translates to:
  /// **'You will not be allowed to open a new account with the same name, even if the case is different.'**
  String get settingsCantOpenSimilarAccount;

  /// No description provided for @settingsChangedMindDoNotCloseAccount.
  ///
  /// In en, this message translates to:
  /// **'I changed my mind, don\'t close my account'**
  String get settingsChangedMindDoNotCloseAccount;

  /// No description provided for @settingsCloseAccountExplanation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close your account? You will no longer be able to log in. If you change your mind later, you can reopen it with its email address, unless the account was restricted or another account uses that address by then.'**
  String get settingsCloseAccountExplanation;

  /// No description provided for @settingsThisAccountIsClosed.
  ///
  /// In en, this message translates to:
  /// **'This account is closed.'**
  String get settingsThisAccountIsClosed;

  /// No description provided for @shogi.
  ///
  /// In en, this message translates to:
  /// **'Shogi'**
  String get shogi;

  /// No description provided for @playWithAFriend.
  ///
  /// In en, this message translates to:
  /// **'Play with a friend'**
  String get playWithAFriend;

  /// No description provided for @playWithTheMachine.
  ///
  /// In en, this message translates to:
  /// **'Play with the computer'**
  String get playWithTheMachine;

  /// No description provided for @playOtherPlayers.
  ///
  /// In en, this message translates to:
  /// **'Play other players'**
  String get playOtherPlayers;

  /// No description provided for @toInviteSomeoneToPlayGiveThisUrl.
  ///
  /// In en, this message translates to:
  /// **'To invite someone to play, give this URL'**
  String get toInviteSomeoneToPlayGiveThisUrl;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// No description provided for @waitingForOpponent.
  ///
  /// In en, this message translates to:
  /// **'Waiting for opponent'**
  String get waitingForOpponent;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @defeatedAiNameAiLevel.
  ///
  /// In en, this message translates to:
  /// **'Defeated {param1} level {param2}'**
  String defeatedAiNameAiLevel(String param1, String param2);

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @levelX.
  ///
  /// In en, this message translates to:
  /// **'Level {param}'**
  String levelX(String param);

  /// No description provided for @toggleTheChat.
  ///
  /// In en, this message translates to:
  /// **'Toggle the chat'**
  String get toggleTheChat;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @resign.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get resign;

  /// No description provided for @checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate'**
  String get checkmate;

  /// No description provided for @stalemate.
  ///
  /// In en, this message translates to:
  /// **'Stalemate'**
  String get stalemate;

  /// No description provided for @resignation.
  ///
  /// In en, this message translates to:
  /// **'Resignation'**
  String get resignation;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @impasse.
  ///
  /// In en, this message translates to:
  /// **'Impasse'**
  String get impasse;

  /// No description provided for @repetition.
  ///
  /// In en, this message translates to:
  /// **'Repetition'**
  String get repetition;

  /// No description provided for @perpetualCheck.
  ///
  /// In en, this message translates to:
  /// **'Perpetual check'**
  String get perpetualCheck;

  /// No description provided for @royalsLost.
  ///
  /// In en, this message translates to:
  /// **'All royal pieces lost'**
  String get royalsLost;

  /// No description provided for @bareKing.
  ///
  /// In en, this message translates to:
  /// **'Bare king'**
  String get bareKing;

  /// No description provided for @lionCaptured.
  ///
  /// In en, this message translates to:
  /// **'The lion was captured'**
  String get lionCaptured;

  /// No description provided for @tryRule.
  ///
  /// In en, this message translates to:
  /// **'Try rule'**
  String get tryRule;

  /// No description provided for @illegalMove.
  ///
  /// In en, this message translates to:
  /// **'Illegal move'**
  String get illegalMove;

  /// No description provided for @xPlayedY.
  ///
  /// In en, this message translates to:
  /// **'{param1} played {param2}'**
  String xPlayedY(String param1, String param2);

  /// No description provided for @xIsPlayingY.
  ///
  /// In en, this message translates to:
  /// **'{param1} is playing {param2}'**
  String xIsPlayingY(String param1, String param2);

  /// No description provided for @xWon.
  ///
  /// In en, this message translates to:
  /// **'{param} won!'**
  String xWon(String param);

  /// No description provided for @xLost.
  ///
  /// In en, this message translates to:
  /// **'{param} lost!'**
  String xLost(String param);

  /// No description provided for @gameWasDraw.
  ///
  /// In en, this message translates to:
  /// **'Game was a draw!'**
  String get gameWasDraw;

  /// No description provided for @winnerIsNotYetDecided.
  ///
  /// In en, this message translates to:
  /// **'Winner is not yet decided.'**
  String get winnerIsNotYetDecided;

  /// No description provided for @gote.
  ///
  /// In en, this message translates to:
  /// **'Gote'**
  String get gote;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @sente.
  ///
  /// In en, this message translates to:
  /// **'Sente'**
  String get sente;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @shitate.
  ///
  /// In en, this message translates to:
  /// **'Shitate'**
  String get shitate;

  /// No description provided for @uwate.
  ///
  /// In en, this message translates to:
  /// **'Uwate'**
  String get uwate;

  /// No description provided for @randomColor.
  ///
  /// In en, this message translates to:
  /// **'Random side'**
  String get randomColor;

  /// No description provided for @createAGame.
  ///
  /// In en, this message translates to:
  /// **'Create a game'**
  String get createAGame;

  /// No description provided for @xIsVictorious.
  ///
  /// In en, this message translates to:
  /// **'{param} is victorious'**
  String xIsVictorious(String param);

  /// No description provided for @youPlayAsX.
  ///
  /// In en, this message translates to:
  /// **'You play as {param}'**
  String youPlayAsX(String param);

  /// No description provided for @itsYourTurn.
  ///
  /// In en, this message translates to:
  /// **'It\'s your turn!'**
  String get itsYourTurn;

  /// No description provided for @cheatDetected.
  ///
  /// In en, this message translates to:
  /// **'Cheat Detected'**
  String get cheatDetected;

  /// No description provided for @newOpponent.
  ///
  /// In en, this message translates to:
  /// **'New opponent'**
  String get newOpponent;

  /// No description provided for @yourOpponentWantsToPlayANewGameWithYou.
  ///
  /// In en, this message translates to:
  /// **'Your opponent wants to play a new game with you'**
  String get yourOpponentWantsToPlayANewGameWithYou;

  /// No description provided for @joinTheGame.
  ///
  /// In en, this message translates to:
  /// **'Join the game'**
  String get joinTheGame;

  /// No description provided for @registeredJoinTheGame.
  ///
  /// In en, this message translates to:
  /// **'Only registered users can join games from other registered users'**
  String get registeredJoinTheGame;

  /// No description provided for @outsideYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating is outside the allowed range for this game'**
  String get outsideYourRating;

  /// No description provided for @gameWasNotCreated.
  ///
  /// In en, this message translates to:
  /// **'Game was not created'**
  String get gameWasNotCreated;

  /// No description provided for @gamesOutsideYourRatingRange.
  ///
  /// In en, this message translates to:
  /// **'Show games outside your rating range'**
  String get gamesOutsideYourRatingRange;

  /// No description provided for @xPlays.
  ///
  /// In en, this message translates to:
  /// **'{param} to play'**
  String xPlays(String param);

  /// No description provided for @opponentLeftChoices.
  ///
  /// In en, this message translates to:
  /// **'Your opponent left the game. You can claim victory, call the game a draw, or wait.'**
  String get opponentLeftChoices;

  /// No description provided for @forceResignation.
  ///
  /// In en, this message translates to:
  /// **'Claim victory'**
  String get forceResignation;

  /// No description provided for @forceDraw.
  ///
  /// In en, this message translates to:
  /// **'Call draw'**
  String get forceDraw;

  /// No description provided for @talkInChat.
  ///
  /// In en, this message translates to:
  /// **'Please be nice in the chat!'**
  String get talkInChat;

  /// No description provided for @playersCannotSeeMessagesDuringGame.
  ///
  /// In en, this message translates to:
  /// **'Players cannot see your messages during the game!'**
  String get playersCannotSeeMessagesDuringGame;

  /// No description provided for @noTeamAdsInChat.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t advertise teams in the chat.'**
  String get noTeamAdsInChat;

  /// No description provided for @voiceChat.
  ///
  /// In en, this message translates to:
  /// **'Voice chat'**
  String get voiceChat;

  /// No description provided for @theFirstPersonToComeOnThisUrlWillPlayWithYou.
  ///
  /// In en, this message translates to:
  /// **'The first person to come to this URL will play with you.'**
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou;

  /// No description provided for @xResigned.
  ///
  /// In en, this message translates to:
  /// **'{param} resigned'**
  String xResigned(String param);

  /// No description provided for @xLeftTheGame.
  ///
  /// In en, this message translates to:
  /// **'{param} left the game'**
  String xLeftTheGame(String param);

  /// No description provided for @xDidntMove.
  ///
  /// In en, this message translates to:
  /// **'{param} didn\'t move'**
  String xDidntMove(String param);

  /// No description provided for @xPlayedIllegalMove.
  ///
  /// In en, this message translates to:
  /// **'{param} played an illegal move'**
  String xPlayedIllegalMove(String param);

  /// No description provided for @playbanWarningAbort.
  ///
  /// In en, this message translates to:
  /// **'Warning, {param}. Aborting too many games will result in a temporary ban.'**
  String playbanWarningAbort(String param);

  /// No description provided for @playbanWarningNoStart.
  ///
  /// In en, this message translates to:
  /// **'Warning, {param}. Failing to start games will result in a temporary ban.'**
  String playbanWarningNoStart(String param);

  /// No description provided for @playbanWarningRageQuit.
  ///
  /// In en, this message translates to:
  /// **'Warning, {param}. Leaving games without resigning will result in a temporary ban.'**
  String playbanWarningRageQuit(String param);

  /// No description provided for @playbanWarningSitting.
  ///
  /// In en, this message translates to:
  /// **'Warning, {param}. Letting time run out instead of resigning will result in a temporary ban.'**
  String playbanWarningSitting(String param);

  /// No description provided for @playbanWarningSandbag.
  ///
  /// In en, this message translates to:
  /// **'Warning, {param}. Losing games on purpose will result in a ban.'**
  String playbanWarningSandbag(String param);

  /// No description provided for @requestAComputerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Request a computer analysis'**
  String get requestAComputerAnalysis;

  /// No description provided for @computerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Computer analysis'**
  String get computerAnalysis;

  /// No description provided for @computerAnalysisAvailable.
  ///
  /// In en, this message translates to:
  /// **'Computer analysis available'**
  String get computerAnalysisAvailable;

  /// No description provided for @analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis board'**
  String get analysis;

  /// No description provided for @analysisDescription.
  ///
  /// In en, this message translates to:
  /// **'Analyse shogi positions and variations on an interactive shogi board'**
  String get analysisDescription;

  /// No description provided for @depthX.
  ///
  /// In en, this message translates to:
  /// **'Depth {param}'**
  String depthX(String param);

  /// No description provided for @serverAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Server analysis'**
  String get serverAnalysis;

  /// No description provided for @usingServerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Using server analysis'**
  String get usingServerAnalysis;

  /// No description provided for @loadingEngine.
  ///
  /// In en, this message translates to:
  /// **'Loading engine ...'**
  String get loadingEngine;

  /// No description provided for @engineFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Engine failed to load'**
  String get engineFailedToLoad;

  /// No description provided for @cloudAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Cloud analysis'**
  String get cloudAnalysis;

  /// No description provided for @localAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Local analysis'**
  String get localAnalysis;

  /// No description provided for @goDeeper.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get goDeeper;

  /// No description provided for @showThreat.
  ///
  /// In en, this message translates to:
  /// **'Show threat'**
  String get showThreat;

  /// No description provided for @inLocalBrowser.
  ///
  /// In en, this message translates to:
  /// **'in local browser'**
  String get inLocalBrowser;

  /// No description provided for @toggleLocalEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Toggle local evaluation'**
  String get toggleLocalEvaluation;

  /// No description provided for @promoteVariation.
  ///
  /// In en, this message translates to:
  /// **'Promote variation'**
  String get promoteVariation;

  /// No description provided for @makeMainLine.
  ///
  /// In en, this message translates to:
  /// **'Make mainline'**
  String get makeMainLine;

  /// No description provided for @deleteFromHere.
  ///
  /// In en, this message translates to:
  /// **'Delete from here'**
  String get deleteFromHere;

  /// No description provided for @forceVariation.
  ///
  /// In en, this message translates to:
  /// **'Force variation'**
  String get forceVariation;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @averageRatingX.
  ///
  /// In en, this message translates to:
  /// **'Average rating: {param}'**
  String averageRatingX(String param);

  /// No description provided for @noGameFound.
  ///
  /// In en, this message translates to:
  /// **'No game found'**
  String get noGameFound;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @returnToHomepage.
  ///
  /// In en, this message translates to:
  /// **'Return to homepage'**
  String get returnToHomepage;

  /// No description provided for @kif.
  ///
  /// In en, this message translates to:
  /// **'KIF'**
  String get kif;

  /// No description provided for @csa.
  ///
  /// In en, this message translates to:
  /// **'CSA'**
  String get csa;

  /// No description provided for @importKif.
  ///
  /// In en, this message translates to:
  /// **'Import KIF'**
  String get importKif;

  /// No description provided for @importCsa.
  ///
  /// In en, this message translates to:
  /// **'Import CSA'**
  String get importCsa;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteThisImportedGame.
  ///
  /// In en, this message translates to:
  /// **'Delete this imported game?'**
  String get deleteThisImportedGame;

  /// No description provided for @replayMode.
  ///
  /// In en, this message translates to:
  /// **'Replay mode'**
  String get replayMode;

  /// No description provided for @realtimeReplay.
  ///
  /// In en, this message translates to:
  /// **'Realtime'**
  String get realtimeReplay;

  /// No description provided for @byCPL.
  ///
  /// In en, this message translates to:
  /// **'By CPL'**
  String get byCPL;

  /// No description provided for @bestMoveArrow.
  ///
  /// In en, this message translates to:
  /// **'Best move arrow'**
  String get bestMoveArrow;

  /// No description provided for @evaluationGauge.
  ///
  /// In en, this message translates to:
  /// **'Evaluation gauge'**
  String get evaluationGauge;

  /// No description provided for @multipleLines.
  ///
  /// In en, this message translates to:
  /// **'Multiple lines'**
  String get multipleLines;

  /// No description provided for @cpus.
  ///
  /// In en, this message translates to:
  /// **'CPUs'**
  String get cpus;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @infiniteAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Infinite analysis'**
  String get infiniteAnalysis;

  /// No description provided for @removesTheDepthLimit.
  ///
  /// In en, this message translates to:
  /// **'Removes the depth limit, and keeps your computer warm'**
  String get removesTheDepthLimit;

  /// No description provided for @blunder.
  ///
  /// In en, this message translates to:
  /// **'Blunder'**
  String get blunder;

  /// No description provided for @blunders.
  ///
  /// In en, this message translates to:
  /// **'Blunders'**
  String get blunders;

  /// No description provided for @mistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get mistake;

  /// No description provided for @mistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get mistakes;

  /// No description provided for @inaccuracy.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracy'**
  String get inaccuracy;

  /// No description provided for @inaccuracies.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracies'**
  String get inaccuracies;

  /// No description provided for @moveTimes.
  ///
  /// In en, this message translates to:
  /// **'Move times'**
  String get moveTimes;

  /// No description provided for @flipBoard.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get flipBoard;

  /// No description provided for @offerDraw.
  ///
  /// In en, this message translates to:
  /// **'Offer draw'**
  String get offerDraw;

  /// No description provided for @offerAdjournment.
  ///
  /// In en, this message translates to:
  /// **'Offer adjournment'**
  String get offerAdjournment;

  /// No description provided for @offerResumption.
  ///
  /// In en, this message translates to:
  /// **'Offer resumption'**
  String get offerResumption;

  /// No description provided for @acceptResumption.
  ///
  /// In en, this message translates to:
  /// **'Accept resumption'**
  String get acceptResumption;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get draw;

  /// No description provided for @gameAdjourned.
  ///
  /// In en, this message translates to:
  /// **'Game was adjourned'**
  String get gameAdjourned;

  /// No description provided for @gameResumed.
  ///
  /// In en, this message translates to:
  /// **'Game was resumed'**
  String get gameResumed;

  /// No description provided for @currentGames.
  ///
  /// In en, this message translates to:
  /// **'Current games'**
  String get currentGames;

  /// No description provided for @viewInFullSize.
  ///
  /// In en, this message translates to:
  /// **'View in full size'**
  String get viewInFullSize;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logOut;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @youNeedAnAccountToDoThat.
  ///
  /// In en, this message translates to:
  /// **'You need an account to do that'**
  String get youNeedAnAccountToDoThat;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get signUp;

  /// No description provided for @computersAreNotAllowedToPlay.
  ///
  /// In en, this message translates to:
  /// **'Computers and computer-assisted players are not allowed to play. Please do not get assistance from engines, databases, or from other players while playing. Also note that making multiple accounts is strongly discouraged and excessive multi-accounting will lead to being banned.'**
  String get computersAreNotAllowedToPlay;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @forum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get forum;

  /// No description provided for @forumDescription.
  ///
  /// In en, this message translates to:
  /// **'Shogi discussions and feedback about Lishogi development'**
  String get forumDescription;

  /// No description provided for @xPostedInForumY.
  ///
  /// In en, this message translates to:
  /// **'{param1} posted in topic {param2}'**
  String xPostedInForumY(String param1, String param2);

  /// No description provided for @latestForumPosts.
  ///
  /// In en, this message translates to:
  /// **'Latest forum posts'**
  String get latestForumPosts;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @discussions.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get discussions;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @minutesPerSide.
  ///
  /// In en, this message translates to:
  /// **'Minutes per side'**
  String get minutesPerSide;

  /// No description provided for @variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// No description provided for @variants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variants;

  /// No description provided for @timeControl.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get timeControl;

  /// No description provided for @realTime.
  ///
  /// In en, this message translates to:
  /// **'Real time'**
  String get realTime;

  /// No description provided for @correspondence.
  ///
  /// In en, this message translates to:
  /// **'Correspondence'**
  String get correspondence;

  /// No description provided for @daysPerTurn.
  ///
  /// In en, this message translates to:
  /// **'Days per turn'**
  String get daysPerTurn;

  /// No description provided for @oneDay.
  ///
  /// In en, this message translates to:
  /// **'One day'**
  String get oneDay;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @ratingStats.
  ///
  /// In en, this message translates to:
  /// **'Rating stats'**
  String get ratingStats;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get username;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'User name or email'**
  String get usernameOrEmail;

  /// No description provided for @changeUsername.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get changeUsername;

  /// No description provided for @changeUsernameNotSame.
  ///
  /// In en, this message translates to:
  /// **'Only the case of the letters can change. For example \"johndoe\" to \"JohnDoe\".'**
  String get changeUsernameNotSame;

  /// No description provided for @changeUsernameDescription.
  ///
  /// In en, this message translates to:
  /// **'Change your username. This can only be done once and you are only allowed to change the case of the letters in your username.'**
  String get changeUsernameDescription;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @passwordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get passwordReset;

  /// No description provided for @loginByEmail.
  ///
  /// In en, this message translates to:
  /// **'Log in by email'**
  String get loginByEmail;

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @rankGrade.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rankGrade;

  /// No description provided for @rankX.
  ///
  /// In en, this message translates to:
  /// **'Rank: {param}'**
  String rankX(String param);

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get gamesPlayed;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @timeOut.
  ///
  /// In en, this message translates to:
  /// **'Time out'**
  String get timeOut;

  /// No description provided for @drawOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Draw offer sent'**
  String get drawOfferSent;

  /// No description provided for @drawOfferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Draw offer accepted'**
  String get drawOfferAccepted;

  /// No description provided for @drawOfferCanceled.
  ///
  /// In en, this message translates to:
  /// **'Draw offer cancelled'**
  String get drawOfferCanceled;

  /// No description provided for @adjournmentOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Adjournment offer sent'**
  String get adjournmentOfferSent;

  /// No description provided for @adjournmentOfferCanceled.
  ///
  /// In en, this message translates to:
  /// **'Adjournment offer cancelled'**
  String get adjournmentOfferCanceled;

  /// No description provided for @adjournmentOfferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Adjournment offer accepted'**
  String get adjournmentOfferAccepted;

  /// No description provided for @resumptionOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Resumption offer sent'**
  String get resumptionOfferSent;

  /// No description provided for @resumptionOfferCanceled.
  ///
  /// In en, this message translates to:
  /// **'Resumption offer cancelled'**
  String get resumptionOfferCanceled;

  /// No description provided for @xOffersDraw.
  ///
  /// In en, this message translates to:
  /// **'{param} offers draw'**
  String xOffersDraw(String param);

  /// No description provided for @xDeclinesDraw.
  ///
  /// In en, this message translates to:
  /// **'{param} declines draw'**
  String xDeclinesDraw(String param);

  /// No description provided for @yourOpponentOffersADraw.
  ///
  /// In en, this message translates to:
  /// **'Your opponent offers a draw'**
  String get yourOpponentOffersADraw;

  /// No description provided for @xOffersAdjournment.
  ///
  /// In en, this message translates to:
  /// **'{param} offers adjournment'**
  String xOffersAdjournment(String param);

  /// No description provided for @xDeclinesAdjournment.
  ///
  /// In en, this message translates to:
  /// **'{param} declines adjournment'**
  String xDeclinesAdjournment(String param);

  /// No description provided for @yourOpponentOffersAnAdjournment.
  ///
  /// In en, this message translates to:
  /// **'Your opponent offers an adjournment'**
  String get yourOpponentOffersAnAdjournment;

  /// No description provided for @xOffersResumption.
  ///
  /// In en, this message translates to:
  /// **'{param} proposes resumption'**
  String xOffersResumption(String param);

  /// No description provided for @xDeclinesResumption.
  ///
  /// In en, this message translates to:
  /// **'{param} declines resumption'**
  String xDeclinesResumption(String param);

  /// No description provided for @yourOpponentProposesResumption.
  ///
  /// In en, this message translates to:
  /// **'Your opponent proposes resumption'**
  String get yourOpponentProposesResumption;

  /// No description provided for @xGetsMoreTime.
  ///
  /// In en, this message translates to:
  /// **'{param} gets more time'**
  String xGetsMoreTime(String param);

  /// No description provided for @lishogiHasBeenUpdated.
  ///
  /// In en, this message translates to:
  /// **'Lishogi has been updated! Sorry for the inconvenience.'**
  String get lishogiHasBeenUpdated;

  /// No description provided for @makeASealedMove.
  ///
  /// In en, this message translates to:
  /// **'Make a move, that will be played after the game is resumed'**
  String get makeASealedMove;

  /// No description provided for @waitingForASealedMove.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the opponent to make a sealed move'**
  String get waitingForASealedMove;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @playingRightNow.
  ///
  /// In en, this message translates to:
  /// **'Playing right now'**
  String get playingRightNow;

  /// No description provided for @eventInProgress.
  ///
  /// In en, this message translates to:
  /// **'Playing right now'**
  String get eventInProgress;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @finishesX.
  ///
  /// In en, this message translates to:
  /// **'finishes {param}'**
  String finishesX(String param);

  /// No description provided for @abortGame.
  ///
  /// In en, this message translates to:
  /// **'Abort game'**
  String get abortGame;

  /// No description provided for @gameAborted.
  ///
  /// In en, this message translates to:
  /// **'Game aborted'**
  String get gameAborted;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @minishogi.
  ///
  /// In en, this message translates to:
  /// **'Minishogi'**
  String get minishogi;

  /// No description provided for @chushogi.
  ///
  /// In en, this message translates to:
  /// **'Chushogi'**
  String get chushogi;

  /// No description provided for @annanshogi.
  ///
  /// In en, this message translates to:
  /// **'Annanshogi'**
  String get annanshogi;

  /// No description provided for @kyotoshogi.
  ///
  /// In en, this message translates to:
  /// **'Kyotoshogi'**
  String get kyotoshogi;

  /// No description provided for @checkshogi.
  ///
  /// In en, this message translates to:
  /// **'Checkshogi'**
  String get checkshogi;

  /// No description provided for @dobutsu.
  ///
  /// In en, this message translates to:
  /// **'Dobutsu'**
  String get dobutsu;

  /// No description provided for @standardDescription.
  ///
  /// In en, this message translates to:
  /// **'Standard rules of shogi'**
  String get standardDescription;

  /// No description provided for @minishogiDescription.
  ///
  /// In en, this message translates to:
  /// **'Same rules as standard shogi, but played on a smaller 5x5 board'**
  String get minishogiDescription;

  /// No description provided for @chushogiDescription.
  ///
  /// In en, this message translates to:
  /// **'The most popular historical variant of shogi played on a 12x12 board'**
  String get chushogiDescription;

  /// No description provided for @kyotoshogiDescription.
  ///
  /// In en, this message translates to:
  /// **'Modern variant of shogi with alternating unique promotions on a 5x5 board'**
  String get kyotoshogiDescription;

  /// No description provided for @annanshogiDescription.
  ///
  /// In en, this message translates to:
  /// **'Variant similar to standard shogi, where pieces move like friendly pieces behind them'**
  String get annanshogiDescription;

  /// No description provided for @checkshogiDescription.
  ///
  /// In en, this message translates to:
  /// **'Just like standard shogi, but first to check opponent\'s king wins'**
  String get checkshogiDescription;

  /// No description provided for @dobutsuDescription.
  ///
  /// In en, this message translates to:
  /// **'A beginner-friendly shogi variant on a very small board'**
  String get dobutsuDescription;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @casual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get casual;

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get rated;

  /// No description provided for @casualTournament.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get casualTournament;

  /// No description provided for @ratedTournament.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get ratedTournament;

  /// No description provided for @rematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get rematch;

  /// No description provided for @rematchOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Rematch offer sent'**
  String get rematchOfferSent;

  /// No description provided for @rematchOfferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Rematch offer accepted'**
  String get rematchOfferAccepted;

  /// No description provided for @rematchOfferCanceled.
  ///
  /// In en, this message translates to:
  /// **'Rematch offer cancelled'**
  String get rematchOfferCanceled;

  /// No description provided for @rematchOfferDeclined.
  ///
  /// In en, this message translates to:
  /// **'Rematch offer declined'**
  String get rematchOfferDeclined;

  /// No description provided for @viewRematch.
  ///
  /// In en, this message translates to:
  /// **'View rematch'**
  String get viewRematch;

  /// No description provided for @confirmMove.
  ///
  /// In en, this message translates to:
  /// **'Confirm move'**
  String get confirmMove;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @streamerManager.
  ///
  /// In en, this message translates to:
  /// **'Streamer manager'**
  String get streamerManager;

  /// No description provided for @coachManager.
  ///
  /// In en, this message translates to:
  /// **'Coach manager'**
  String get coachManager;

  /// No description provided for @chatRoom.
  ///
  /// In en, this message translates to:
  /// **'Chat room'**
  String get chatRoom;

  /// No description provided for @loginToChat.
  ///
  /// In en, this message translates to:
  /// **'Sign in to chat'**
  String get loginToChat;

  /// No description provided for @youHaveBeenTimedOut.
  ///
  /// In en, this message translates to:
  /// **'You have been timed out.'**
  String get youHaveBeenTimedOut;

  /// No description provided for @composeMessage.
  ///
  /// In en, this message translates to:
  /// **'Compose message'**
  String get composeMessage;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @incrementInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Increment in seconds'**
  String get incrementInSeconds;

  /// No description provided for @byoyomiInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Byoyomi in seconds'**
  String get byoyomiInSeconds;

  /// No description provided for @numberOfPeriods.
  ///
  /// In en, this message translates to:
  /// **'Number of periods'**
  String get numberOfPeriods;

  /// No description provided for @freeOnlineShogi.
  ///
  /// In en, this message translates to:
  /// **'Free Online Shogi'**
  String get freeOnlineShogi;

  /// No description provided for @exportGames.
  ///
  /// In en, this message translates to:
  /// **'Export games'**
  String get exportGames;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @ratingRange.
  ///
  /// In en, this message translates to:
  /// **'Rating range'**
  String get ratingRange;

  /// No description provided for @thisAccountViolatedTos.
  ///
  /// In en, this message translates to:
  /// **'This account violated the Lishogi Terms of Service'**
  String get thisAccountViolatedTos;

  /// No description provided for @proposeATakeback.
  ///
  /// In en, this message translates to:
  /// **'Propose a takeback'**
  String get proposeATakeback;

  /// No description provided for @takebackPropositionSent.
  ///
  /// In en, this message translates to:
  /// **'Takeback sent'**
  String get takebackPropositionSent;

  /// No description provided for @takebackPropositionDeclined.
  ///
  /// In en, this message translates to:
  /// **'Takeback declined'**
  String get takebackPropositionDeclined;

  /// No description provided for @takebackPropositionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Takeback accepted'**
  String get takebackPropositionAccepted;

  /// No description provided for @takebackPropositionCanceled.
  ///
  /// In en, this message translates to:
  /// **'Takeback cancelled'**
  String get takebackPropositionCanceled;

  /// No description provided for @yourOpponentProposesATakeback.
  ///
  /// In en, this message translates to:
  /// **'Your opponent proposes a takeback'**
  String get yourOpponentProposesATakeback;

  /// No description provided for @bookmarkThisGame.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this game'**
  String get bookmarkThisGame;

  /// No description provided for @tournament.
  ///
  /// In en, this message translates to:
  /// **'Tournament'**
  String get tournament;

  /// No description provided for @tournamentLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Tournament leaderboard'**
  String get tournamentLeaderboard;

  /// No description provided for @tournaments.
  ///
  /// In en, this message translates to:
  /// **'Tournaments'**
  String get tournaments;

  /// No description provided for @myTournaments.
  ///
  /// In en, this message translates to:
  /// **'My tournaments'**
  String get myTournaments;

  /// No description provided for @tournamentPoints.
  ///
  /// In en, this message translates to:
  /// **'Tournament points'**
  String get tournamentPoints;

  /// No description provided for @viewTournament.
  ///
  /// In en, this message translates to:
  /// **'View tournament'**
  String get viewTournament;

  /// No description provided for @backToTournament.
  ///
  /// In en, this message translates to:
  /// **'Back to tournament'**
  String get backToTournament;

  /// No description provided for @thematic.
  ///
  /// In en, this message translates to:
  /// **'Thematic'**
  String get thematic;

  /// No description provided for @yourPerfRatingIsProvisional.
  ///
  /// In en, this message translates to:
  /// **'Your {param} rating is provisional'**
  String yourPerfRatingIsProvisional(String param);

  /// No description provided for @yourPerfRatingIsTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Your {param1} rating ({param2}) is too high'**
  String yourPerfRatingIsTooHigh(String param1, String param2);

  /// No description provided for @yourTopWeeklyPerfRatingIsTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Your top weekly {param1} rating ({param2}) is too high'**
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2);

  /// No description provided for @yourPerfRatingIsTooLow.
  ///
  /// In en, this message translates to:
  /// **'Your {param1} rating ({param2}) is too low'**
  String yourPerfRatingIsTooLow(String param1, String param2);

  /// No description provided for @ratedMoreThanInPerf.
  ///
  /// In en, this message translates to:
  /// **'Rated ≥ {param1} in {param2}'**
  String ratedMoreThanInPerf(String param1, String param2);

  /// No description provided for @ratedLessThanInPerf.
  ///
  /// In en, this message translates to:
  /// **'Rated ≤ {param1} in {param2} this week'**
  String ratedLessThanInPerf(String param1, String param2);

  /// No description provided for @mustBeInTeam.
  ///
  /// In en, this message translates to:
  /// **'Must be in team {param}'**
  String mustBeInTeam(String param);

  /// No description provided for @youAreNotInTeam.
  ///
  /// In en, this message translates to:
  /// **'You are not in the team {param}'**
  String youAreNotInTeam(String param);

  /// No description provided for @backToGame.
  ///
  /// In en, this message translates to:
  /// **'Back to game'**
  String get backToGame;

  /// No description provided for @siteDescription.
  ///
  /// In en, this message translates to:
  /// **'Free online shogi server. Play shogi in a clean interface. No registration, no ads, no plugin required. Play shogi with the computer, friends or random opponents.'**
  String get siteDescription;

  /// No description provided for @shogiDescription.
  ///
  /// In en, this message translates to:
  /// **'Shogi, also known as \"将棋\" in Japanese, is a two-player strategy board game that has been played in Japan for centuries. It is often referred to as \"Japanese chess\" due to its similarities to the Western game of chess, but has unique features that make it a distinct game in its own right.'**
  String get shogiDescription;

  /// No description provided for @learnShogiHereX.
  ///
  /// In en, this message translates to:
  /// **'If you are not familiar with the rules of shogi, check out - {param}.'**
  String learnShogiHereX(String param);

  /// No description provided for @xJoinedTeamY.
  ///
  /// In en, this message translates to:
  /// **'{param1} joined team {param2}'**
  String xJoinedTeamY(String param1, String param2);

  /// No description provided for @xCreatedTeamY.
  ///
  /// In en, this message translates to:
  /// **'{param1} created team {param2}'**
  String xCreatedTeamY(String param1, String param2);

  /// No description provided for @xStartedStreaming.
  ///
  /// In en, this message translates to:
  /// **'{param} started streaming'**
  String xStartedStreaming(String param);

  /// No description provided for @averageElo.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get averageElo;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @filterGames.
  ///
  /// In en, this message translates to:
  /// **'Filter games'**
  String get filterGames;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @leaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get leaderboards;

  /// No description provided for @bestPlayersInVariousCategories.
  ///
  /// In en, this message translates to:
  /// **'Best players in various categories'**
  String get bestPlayersInVariousCategories;

  /// No description provided for @topXPlayersInY.
  ///
  /// In en, this message translates to:
  /// **'Top {param1} best players in {param2}, sorted by rating'**
  String topXPlayersInY(String param1, String param2);

  /// No description provided for @pasteTheKifCsaStringHere.
  ///
  /// In en, this message translates to:
  /// **'Paste the KIF or CSA text here'**
  String get pasteTheKifCsaStringHere;

  /// No description provided for @orUploadKifCsaFile.
  ///
  /// In en, this message translates to:
  /// **'Or upload a KIF/CSA file'**
  String get orUploadKifCsaFile;

  /// No description provided for @fromPosition.
  ///
  /// In en, this message translates to:
  /// **'From position'**
  String get fromPosition;

  /// No description provided for @continueFromHere.
  ///
  /// In en, this message translates to:
  /// **'Continue from here'**
  String get continueFromHere;

  /// No description provided for @toStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get toStudy;

  /// No description provided for @importGame.
  ///
  /// In en, this message translates to:
  /// **'Import game'**
  String get importGame;

  /// No description provided for @importCategory.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importCategory;

  /// No description provided for @importedGame.
  ///
  /// In en, this message translates to:
  /// **'Game was imported.'**
  String get importedGame;

  /// No description provided for @importedByX.
  ///
  /// In en, this message translates to:
  /// **'Imported by {param}'**
  String importedByX(String param);

  /// No description provided for @importGameKifCsaExplanation.
  ///
  /// In en, this message translates to:
  /// **'Paste a game KIF or CSA to get a browsable replay, computer analysis, game chat and shareable URL.'**
  String get importGameKifCsaExplanation;

  /// No description provided for @thisIsAShogiCaptcha.
  ///
  /// In en, this message translates to:
  /// **'This is a shogi CAPTCHA.'**
  String get thisIsAShogiCaptcha;

  /// No description provided for @clickOnTheBoardToMakeYourMove.
  ///
  /// In en, this message translates to:
  /// **'Click on the board to make your move, and prove you are human.'**
  String get clickOnTheBoardToMakeYourMove;

  /// No description provided for @captcha_fail.
  ///
  /// In en, this message translates to:
  /// **'Please solve the shogi captcha.'**
  String get captcha_fail;

  /// No description provided for @notACheckmate.
  ///
  /// In en, this message translates to:
  /// **'Not a checkmate'**
  String get notACheckmate;

  /// No description provided for @xCheckmatesInOneMove.
  ///
  /// In en, this message translates to:
  /// **'{param} to checkmate in one move'**
  String xCheckmatesInOneMove(String param);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get reconnecting;

  /// No description provided for @noFriendsOnline.
  ///
  /// In en, this message translates to:
  /// **'No friends online'**
  String get noFriendsOnline;

  /// No description provided for @favoriteOpponents.
  ///
  /// In en, this message translates to:
  /// **'Favourite opponents'**
  String get favoriteOpponents;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @followingList.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingList;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @allYouFollow.
  ///
  /// In en, this message translates to:
  /// **'All players you follow'**
  String get allYouFollow;

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @thanksForReport.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the report'**
  String get thanksForReport;

  /// No description provided for @reportedSomeoneBanned.
  ///
  /// In en, this message translates to:
  /// **'Someone you reported was banned'**
  String get reportedSomeoneBanned;

  /// No description provided for @moderatorsReportReview.
  ///
  /// In en, this message translates to:
  /// **'The moderators will review it very soon, and take appropriate action.'**
  String get moderatorsReportReview;

  /// No description provided for @blockSuggestions.
  ///
  /// In en, this message translates to:
  /// **'In the meantime, you can block this user:'**
  String get blockSuggestions;

  /// No description provided for @xStartedFollowingY.
  ///
  /// In en, this message translates to:
  /// **'{param1} started following {param2}'**
  String xStartedFollowingY(String param1, String param2);

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @lastSeenActive.
  ///
  /// In en, this message translates to:
  /// **'Active {param}'**
  String lastSeenActive(String param);

  /// No description provided for @challengeToPlay.
  ///
  /// In en, this message translates to:
  /// **'Challenge to a game'**
  String get challengeToPlay;

  /// No description provided for @viewChallenge.
  ///
  /// In en, this message translates to:
  /// **'View challenge'**
  String get viewChallenge;

  /// No description provided for @noChallenges.
  ///
  /// In en, this message translates to:
  /// **'No challenges'**
  String get noChallenges;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @graph.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get graph;

  /// No description provided for @openTournaments.
  ///
  /// In en, this message translates to:
  /// **'Open tournaments'**
  String get openTournaments;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @winner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winner;

  /// No description provided for @standing.
  ///
  /// In en, this message translates to:
  /// **'Standing'**
  String get standing;

  /// No description provided for @createANewTournament.
  ///
  /// In en, this message translates to:
  /// **'Create a new tournament'**
  String get createANewTournament;

  /// No description provided for @tournamentCalendar.
  ///
  /// In en, this message translates to:
  /// **'Tournament calendar'**
  String get tournamentCalendar;

  /// No description provided for @conditionOfEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry requirements:'**
  String get conditionOfEntry;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get advancedSettings;

  /// No description provided for @safeTournamentName.
  ///
  /// In en, this message translates to:
  /// **'Pick a very safe name for the tournament.'**
  String get safeTournamentName;

  /// No description provided for @inappropriateNameWarning.
  ///
  /// In en, this message translates to:
  /// **'Anything even slightly inappropriate could get your account closed.'**
  String get inappropriateNameWarning;

  /// No description provided for @emptyTournamentAnimalName.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to name the tournament after a random animal.'**
  String get emptyTournamentAnimalName;

  /// No description provided for @makePrivateTournament.
  ///
  /// In en, this message translates to:
  /// **'Make the tournament private, and restrict access with a password'**
  String get makePrivateTournament;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @askToJoin.
  ///
  /// In en, this message translates to:
  /// **'Ask to join'**
  String get askToJoin;

  /// No description provided for @waitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingForApproval;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @denied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get denied;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @losses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get losses;

  /// No description provided for @tournamentPairingsAreNowClosed.
  ///
  /// In en, this message translates to:
  /// **'The tournament pairings are now closed.'**
  String get tournamentPairingsAreNowClosed;

  /// No description provided for @standByX.
  ///
  /// In en, this message translates to:
  /// **'Stand by {param}, pairing players, get ready!'**
  String standByX(String param);

  /// No description provided for @waitingForPlayersToPair.
  ///
  /// In en, this message translates to:
  /// **'Waiting for more players to start pairing...'**
  String get waitingForPlayersToPair;

  /// No description provided for @youArePlaying.
  ///
  /// In en, this message translates to:
  /// **'You are playing!'**
  String get youArePlaying;

  /// No description provided for @winRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get winRate;

  /// No description provided for @berserkRate.
  ///
  /// In en, this message translates to:
  /// **'Berserk rate'**
  String get berserkRate;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @tournamentComplete.
  ///
  /// In en, this message translates to:
  /// **'Tournament complete'**
  String get tournamentComplete;

  /// No description provided for @movesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Moves played'**
  String get movesPlayed;

  /// No description provided for @xWins.
  ///
  /// In en, this message translates to:
  /// **'{param} wins'**
  String xWins(String param);

  /// No description provided for @draws.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get draws;

  /// No description provided for @averageOpponent.
  ///
  /// In en, this message translates to:
  /// **'Average opponent'**
  String get averageOpponent;

  /// No description provided for @boardEditor.
  ///
  /// In en, this message translates to:
  /// **'Board editor'**
  String get boardEditor;

  /// No description provided for @editorDescription.
  ///
  /// In en, this message translates to:
  /// **'Load shogi positions or create your own shogi position on a shogi board editor'**
  String get editorDescription;

  /// No description provided for @handicaps.
  ///
  /// In en, this message translates to:
  /// **'Handicaps'**
  String get handicaps;

  /// No description provided for @handicap.
  ///
  /// In en, this message translates to:
  /// **'Handicap'**
  String get handicap;

  /// No description provided for @startPosition.
  ///
  /// In en, this message translates to:
  /// **'Starting position'**
  String get startPosition;

  /// No description provided for @clearBoard.
  ///
  /// In en, this message translates to:
  /// **'Clear board'**
  String get clearBoard;

  /// No description provided for @fillXHand.
  ///
  /// In en, this message translates to:
  /// **'Fill hand of {param}'**
  String fillXHand(String param);

  /// No description provided for @isPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get isPrivate;

  /// No description provided for @reportXToModerators.
  ///
  /// In en, this message translates to:
  /// **'Report {param} to moderators'**
  String reportXToModerators(String param);

  /// No description provided for @gameCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Game completion rate: {param}'**
  String gameCompletionRate(String param);

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'Given name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Surname'**
  String get lastName;

  /// No description provided for @biography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biography;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @socialMediaLinks.
  ///
  /// In en, this message translates to:
  /// **'Social media links'**
  String get socialMediaLinks;

  /// No description provided for @watchLishogiTV.
  ///
  /// In en, this message translates to:
  /// **'Watch Lishogi TV'**
  String get watchLishogiTV;

  /// No description provided for @watchLishogiTVDescription.
  ///
  /// In en, this message translates to:
  /// **'Sit back, relax, and watch the best Lishogi players compete on Lishogi TV'**
  String get watchLishogiTVDescription;

  /// No description provided for @previouslyOnLishogiTV.
  ///
  /// In en, this message translates to:
  /// **'Previously on Lishogi TV'**
  String get previouslyOnLishogiTV;

  /// No description provided for @onlinePlayers.
  ///
  /// In en, this message translates to:
  /// **'Online players'**
  String get onlinePlayers;

  /// No description provided for @onlineBots.
  ///
  /// In en, this message translates to:
  /// **'Online bots'**
  String get onlineBots;

  /// No description provided for @activePlayers.
  ///
  /// In en, this message translates to:
  /// **'Active players'**
  String get activePlayers;

  /// No description provided for @bewareTheGameIsRatedButHasNoClock.
  ///
  /// In en, this message translates to:
  /// **'Beware, the game is rated but has no clock!'**
  String get bewareTheGameIsRatedButHasNoClock;

  /// No description provided for @goodMove.
  ///
  /// In en, this message translates to:
  /// **'Good move'**
  String get goodMove;

  /// No description provided for @brilliantMove.
  ///
  /// In en, this message translates to:
  /// **'Brilliant move'**
  String get brilliantMove;

  /// No description provided for @bestMove.
  ///
  /// In en, this message translates to:
  /// **'Best move!'**
  String get bestMove;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thankYou;

  /// No description provided for @fromGameLink.
  ///
  /// In en, this message translates to:
  /// **'From game {param}'**
  String fromGameLink(String param);

  /// No description provided for @automaticallyProceedToNextGameAfterMoving.
  ///
  /// In en, this message translates to:
  /// **'Automatically proceed to next game after moving'**
  String get automaticallyProceedToNextGameAfterMoving;

  /// No description provided for @autoSwitch.
  ///
  /// In en, this message translates to:
  /// **'Auto switch'**
  String get autoSwitch;

  /// No description provided for @puzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzles'**
  String get puzzles;

  /// No description provided for @reportPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Report puzzle'**
  String get reportPuzzle;

  /// No description provided for @reportPuzzleReason.
  ///
  /// In en, this message translates to:
  /// **'Why should the puzzle be removed?'**
  String get reportPuzzleReason;

  /// No description provided for @tournamentWinners.
  ///
  /// In en, this message translates to:
  /// **'Tournament winners'**
  String get tournamentWinners;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help:'**
  String get help;

  /// No description provided for @createANewTopic.
  ///
  /// In en, this message translates to:
  /// **'Create a new topic'**
  String get createANewTopic;

  /// No description provided for @yourTeamBoards.
  ///
  /// In en, this message translates to:
  /// **'Your team boards'**
  String get yourTeamBoards;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @lastPost.
  ///
  /// In en, this message translates to:
  /// **'Last post'**
  String get lastPost;

  /// No description provided for @replies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get replies;

  /// No description provided for @replyToThisTopic.
  ///
  /// In en, this message translates to:
  /// **'Reply to this topic'**
  String get replyToThisTopic;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @xIsTyping.
  ///
  /// In en, this message translates to:
  /// **'{param} is typing...'**
  String xIsTyping(String param);

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @thisConversationIsBlocked.
  ///
  /// In en, this message translates to:
  /// **'This conversation is blocked.'**
  String get thisConversationIsBlocked;

  /// No description provided for @xDoesNotAcceptNewMessages.
  ///
  /// In en, this message translates to:
  /// **'{param} doesn\'t accept new messages.'**
  String xDoesNotAcceptNewMessages(String param);

  /// No description provided for @messageTooLong.
  ///
  /// In en, this message translates to:
  /// **'The message is too long.'**
  String get messageTooLong;

  /// No description provided for @messageNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your message was not sent.'**
  String get messageNotSent;

  /// No description provided for @tooManyMessagesNotSent.
  ///
  /// In en, this message translates to:
  /// **'You are sending too many messages. Your message was not sent.'**
  String get tooManyMessagesNotSent;

  /// No description provided for @createTheTopic.
  ///
  /// In en, this message translates to:
  /// **'Create the topic'**
  String get createTheTopic;

  /// No description provided for @reportAUser.
  ///
  /// In en, this message translates to:
  /// **'Report a user'**
  String get reportAUser;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @whatIsIheMatter.
  ///
  /// In en, this message translates to:
  /// **'What\'s the matter?'**
  String get whatIsIheMatter;

  /// No description provided for @cheat.
  ///
  /// In en, this message translates to:
  /// **'Cheat'**
  String get cheat;

  /// No description provided for @insult.
  ///
  /// In en, this message translates to:
  /// **'Insult'**
  String get insult;

  /// No description provided for @troll.
  ///
  /// In en, this message translates to:
  /// **'Troll'**
  String get troll;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @reportDescriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste the link to the game(s) and explain what is wrong about this user\'s behaviour. Don\'t just say \"they cheat\", but tell us how you came to this conclusion. Your report will be processed faster if written in English.'**
  String get reportDescriptionHelp;

  /// No description provided for @error_provideOneCheatedGameLink.
  ///
  /// In en, this message translates to:
  /// **'Please provide at least one link to a cheated game.'**
  String get error_provideOneCheatedGameLink;

  /// No description provided for @by.
  ///
  /// In en, this message translates to:
  /// **'by {param}'**
  String by(String param);

  /// No description provided for @thisTopicIsNowClosed.
  ///
  /// In en, this message translates to:
  /// **'This topic is now closed.'**
  String get thisTopicIsNowClosed;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @typePrivateNotesHere.
  ///
  /// In en, this message translates to:
  /// **'Type private notes here'**
  String get typePrivateNotesHere;

  /// No description provided for @writeAPrivateNoteAboutThisUser.
  ///
  /// In en, this message translates to:
  /// **'Write a private note about this user'**
  String get writeAPrivateNoteAboutThisUser;

  /// No description provided for @noNoteYet.
  ///
  /// In en, this message translates to:
  /// **'No note yet'**
  String get noNoteYet;

  /// No description provided for @invalidUsernameOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password'**
  String get invalidUsernameOrPassword;

  /// No description provided for @incorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get incorrectPassword;

  /// No description provided for @invalidAuthenticationCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid authentication code'**
  String get invalidAuthenticationCode;

  /// No description provided for @emailMeALink.
  ///
  /// In en, this message translates to:
  /// **'Email me a link'**
  String get emailMeALink;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'New password (again)'**
  String get newPasswordAgain;

  /// No description provided for @clockInitialTime.
  ///
  /// In en, this message translates to:
  /// **'Clock initial time'**
  String get clockInitialTime;

  /// No description provided for @clockIncrement.
  ///
  /// In en, this message translates to:
  /// **'Clock increment'**
  String get clockIncrement;

  /// No description provided for @clockByoyomi.
  ///
  /// In en, this message translates to:
  /// **'Clock byoyomi'**
  String get clockByoyomi;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @letOtherPlayersFollowYou.
  ///
  /// In en, this message translates to:
  /// **'Let other players follow you'**
  String get letOtherPlayersFollowYou;

  /// No description provided for @letOtherPlayersChallengeYou.
  ///
  /// In en, this message translates to:
  /// **'Let other players challenge you'**
  String get letOtherPlayersChallengeYou;

  /// No description provided for @letOtherPlayersInviteYouToStudy.
  ///
  /// In en, this message translates to:
  /// **'Let other players invite you to study'**
  String get letOtherPlayersInviteYouToStudy;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @fast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get fast;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @slow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get slow;

  /// No description provided for @compact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get compact;

  /// No description provided for @insideTheBoard.
  ///
  /// In en, this message translates to:
  /// **'Inside the board'**
  String get insideTheBoard;

  /// No description provided for @outsideTheBoard.
  ///
  /// In en, this message translates to:
  /// **'Outside the board'**
  String get outsideTheBoard;

  /// No description provided for @edgeOfTheBoard.
  ///
  /// In en, this message translates to:
  /// **'Edge of the board'**
  String get edgeOfTheBoard;

  /// No description provided for @onSlowGames.
  ///
  /// In en, this message translates to:
  /// **'On slow games'**
  String get onSlowGames;

  /// No description provided for @always.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get always;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @xCompetesInY.
  ///
  /// In en, this message translates to:
  /// **'{param1} competes in {param2}'**
  String xCompetesInY(String param1, String param2);

  /// No description provided for @victory.
  ///
  /// In en, this message translates to:
  /// **'Victory'**
  String get victory;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You won'**
  String get youWon;

  /// No description provided for @defeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get defeat;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get youLost;

  /// No description provided for @xVsY.
  ///
  /// In en, this message translates to:
  /// **'{param1} vs {param2}'**
  String xVsY(String param1, String param2);

  /// No description provided for @victoryVsYInZ.
  ///
  /// In en, this message translates to:
  /// **'{param1} vs {param2} in {param3}'**
  String victoryVsYInZ(String param1, String param2, String param3);

  /// No description provided for @defeatVsYInZ.
  ///
  /// In en, this message translates to:
  /// **'{param1} vs {param2} in {param3}'**
  String defeatVsYInZ(String param1, String param2, String param3);

  /// No description provided for @drawVsYInZ.
  ///
  /// In en, this message translates to:
  /// **'{param1} vs {param2} in {param3}'**
  String drawVsYInZ(String param1, String param2, String param3);

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting:'**
  String get starting;

  /// No description provided for @ending.
  ///
  /// In en, this message translates to:
  /// **'Ending:'**
  String get ending;

  /// No description provided for @allInformationIsPublicAndOptional.
  ///
  /// In en, this message translates to:
  /// **'All information is public and optional.'**
  String get allInformationIsPublicAndOptional;

  /// No description provided for @biographyDescription.
  ///
  /// In en, this message translates to:
  /// **'Talk about yourself, your interests, what you like in shogi, your favourite openings, players, ...'**
  String get biographyDescription;

  /// No description provided for @listBlockedPlayers.
  ///
  /// In en, this message translates to:
  /// **'List players you have blocked'**
  String get listBlockedPlayers;

  /// No description provided for @human.
  ///
  /// In en, this message translates to:
  /// **'Human'**
  String get human;

  /// No description provided for @bots.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get bots;

  /// No description provided for @computer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computer;

  /// No description provided for @side.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get side;

  /// No description provided for @clock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get clock;

  /// No description provided for @opponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get opponent;

  /// No description provided for @learnMenu.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learnMenu;

  /// No description provided for @studyMenu.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get studyMenu;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @increment.
  ///
  /// In en, this message translates to:
  /// **'Increment'**
  String get increment;

  /// No description provided for @byoyomi.
  ///
  /// In en, this message translates to:
  /// **'Byoyomi'**
  String get byoyomi;

  /// No description provided for @periods.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get periods;

  /// No description provided for @error_required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get error_required;

  /// No description provided for @error_email.
  ///
  /// In en, this message translates to:
  /// **'This email address is invalid'**
  String get error_email;

  /// No description provided for @error_email_acceptable.
  ///
  /// In en, this message translates to:
  /// **'This email address is not acceptable. Please double-check it, and try again.'**
  String get error_email_acceptable;

  /// No description provided for @error_email_unique.
  ///
  /// In en, this message translates to:
  /// **'This email address is already taken'**
  String get error_email_unique;

  /// No description provided for @error_email_different.
  ///
  /// In en, this message translates to:
  /// **'This is already your email address'**
  String get error_email_different;

  /// No description provided for @ifRatingIsPlusMinusX.
  ///
  /// In en, this message translates to:
  /// **'If rating is ± {param}'**
  String ifRatingIsPlusMinusX(String param);

  /// No description provided for @onlyFriends.
  ///
  /// In en, this message translates to:
  /// **'Only friends'**
  String get onlyFriends;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @tpTimeSpentPlaying.
  ///
  /// In en, this message translates to:
  /// **'Time spent playing: {param}'**
  String tpTimeSpentPlaying(String param);

  /// No description provided for @watchGames.
  ///
  /// In en, this message translates to:
  /// **'Watch games'**
  String get watchGames;

  /// No description provided for @tpTimeSpentOnTV.
  ///
  /// In en, this message translates to:
  /// **'Time on TV: {param}'**
  String tpTimeSpentOnTV(String param);

  /// No description provided for @watch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watch;

  /// No description provided for @streamersMenu.
  ///
  /// In en, this message translates to:
  /// **'Streamers'**
  String get streamersMenu;

  /// No description provided for @webmasters.
  ///
  /// In en, this message translates to:
  /// **'Webmasters'**
  String get webmasters;

  /// No description provided for @aboutX.
  ///
  /// In en, this message translates to:
  /// **'About {param}'**
  String aboutX(String param);

  /// No description provided for @xIsAFreeYLibreOpenSourceShogiServer.
  ///
  /// In en, this message translates to:
  /// **'{param1} is a free ({param2}), libre, no-ads, open source shogi server.'**
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2);

  /// No description provided for @really.
  ///
  /// In en, this message translates to:
  /// **'really'**
  String get really;

  /// No description provided for @contribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get contribute;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get sourceCode;

  /// No description provided for @simultaneousExhibitions.
  ///
  /// In en, this message translates to:
  /// **'Simultaneous exhibitions'**
  String get simultaneousExhibitions;

  /// No description provided for @xSimul.
  ///
  /// In en, this message translates to:
  /// **'{param} simul'**
  String xSimul(String param);

  /// No description provided for @simulComplete.
  ///
  /// In en, this message translates to:
  /// **'Simul complete'**
  String get simulComplete;

  /// No description provided for @backToSimul.
  ///
  /// In en, this message translates to:
  /// **'Back to simul'**
  String get backToSimul;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @hostColorX.
  ///
  /// In en, this message translates to:
  /// **'Host colour: {param}'**
  String hostColorX(String param);

  /// No description provided for @createdSimuls.
  ///
  /// In en, this message translates to:
  /// **'Newly created simuls'**
  String get createdSimuls;

  /// No description provided for @hostANewSimul.
  ///
  /// In en, this message translates to:
  /// **'Host a new simul'**
  String get hostANewSimul;

  /// No description provided for @yourPendingSimuls.
  ///
  /// In en, this message translates to:
  /// **'Your pending simuls'**
  String get yourPendingSimuls;

  /// No description provided for @noSimulFound.
  ///
  /// In en, this message translates to:
  /// **'Simul not found'**
  String get noSimulFound;

  /// No description provided for @noSimulExplanation.
  ///
  /// In en, this message translates to:
  /// **'This simultaneous exhibition does not exist.'**
  String get noSimulExplanation;

  /// No description provided for @returnToSimulHomepage.
  ///
  /// In en, this message translates to:
  /// **'Return to simul homepage'**
  String get returnToSimulHomepage;

  /// No description provided for @aboutSimul.
  ///
  /// In en, this message translates to:
  /// **'Simuls involve a single player facing several players at once.'**
  String get aboutSimul;

  /// No description provided for @aboutSimulImage.
  ///
  /// In en, this message translates to:
  /// **'Out of 50 opponents, Fischer won 47 games, drew 2 and lost 1.'**
  String get aboutSimulImage;

  /// No description provided for @aboutSimulRealLife.
  ///
  /// In en, this message translates to:
  /// **'The concept is taken from real world events. In real life, this involves the simul host moving from table to table to play a single move.'**
  String get aboutSimulRealLife;

  /// No description provided for @aboutSimulRules.
  ///
  /// In en, this message translates to:
  /// **'When the simul starts, every player starts a game with the host, who starts as sente. The simul ends when all games are complete.'**
  String get aboutSimulRules;

  /// No description provided for @aboutSimulSettings.
  ///
  /// In en, this message translates to:
  /// **'Simuls are always casual. Rematches, takebacks and adding time are disabled.'**
  String get aboutSimulSettings;

  /// No description provided for @whenCreateSimul.
  ///
  /// In en, this message translates to:
  /// **'When you create a Simul, you get to play several players at once.'**
  String get whenCreateSimul;

  /// No description provided for @simulVariantsHint.
  ///
  /// In en, this message translates to:
  /// **'If you select several variants, each player gets to choose which one to play.'**
  String get simulVariantsHint;

  /// No description provided for @simulClockHint.
  ///
  /// In en, this message translates to:
  /// **'The more players you take on, the more time you may need.'**
  String get simulClockHint;

  /// No description provided for @simulAddExtraTime.
  ///
  /// In en, this message translates to:
  /// **'You may add extra time to your clock to help you cope with the simul.'**
  String get simulAddExtraTime;

  /// No description provided for @simulHostExtraTime.
  ///
  /// In en, this message translates to:
  /// **'Host extra clock time'**
  String get simulHostExtraTime;

  /// No description provided for @numberOfByoyomiPeriods.
  ///
  /// In en, this message translates to:
  /// **'Number of byoyomi periods'**
  String get numberOfByoyomiPeriods;

  /// No description provided for @hostColorForEachGame.
  ///
  /// In en, this message translates to:
  /// **'Host colour for each game'**
  String get hostColorForEachGame;

  /// No description provided for @onlyMembersOfTeam.
  ///
  /// In en, this message translates to:
  /// **'Only members of team'**
  String get onlyMembersOfTeam;

  /// No description provided for @noRestriction.
  ///
  /// In en, this message translates to:
  /// **'No Restriction'**
  String get noRestriction;

  /// No description provided for @estimatedStart.
  ///
  /// In en, this message translates to:
  /// **'Estimated start time'**
  String get estimatedStart;

  /// No description provided for @simulDescription.
  ///
  /// In en, this message translates to:
  /// **'Simul description'**
  String get simulDescription;

  /// No description provided for @anythingTellParticipants.
  ///
  /// In en, this message translates to:
  /// **'Anything you want to tell the participants?'**
  String get anythingTellParticipants;

  /// No description provided for @lishogiTournaments.
  ///
  /// In en, this message translates to:
  /// **'Lishogi tournaments'**
  String get lishogiTournaments;

  /// No description provided for @tournamentShields.
  ///
  /// In en, this message translates to:
  /// **'Tournament shields'**
  String get tournamentShields;

  /// No description provided for @averageCentipawnLoss.
  ///
  /// In en, this message translates to:
  /// **'Average centipawn loss'**
  String get averageCentipawnLoss;

  /// No description provided for @keyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keyboardShortcuts;

  /// No description provided for @keyMoveBackwardOrForward.
  ///
  /// In en, this message translates to:
  /// **'move backward/forward'**
  String get keyMoveBackwardOrForward;

  /// No description provided for @keyGoToStartOrEnd.
  ///
  /// In en, this message translates to:
  /// **'go to start/end'**
  String get keyGoToStartOrEnd;

  /// No description provided for @keyShowOrHideComments.
  ///
  /// In en, this message translates to:
  /// **'show/hide comments'**
  String get keyShowOrHideComments;

  /// No description provided for @keyEnterOrExitVariation.
  ///
  /// In en, this message translates to:
  /// **'enter/exit variation'**
  String get keyEnterOrExitVariation;

  /// No description provided for @newTournament.
  ///
  /// In en, this message translates to:
  /// **'New tournament'**
  String get newTournament;

  /// No description provided for @tournamentHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shogi tournaments featuring various time controls and variants'**
  String get tournamentHomeTitle;

  /// No description provided for @tournamentHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Play fast-paced shogi tournaments! Join an official scheduled tournament, or create your own. Bullet, Blitz, Classical and more options available for endless shogi fun.'**
  String get tournamentHomeDescription;

  /// No description provided for @tournamentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Tournament not found'**
  String get tournamentNotFound;

  /// No description provided for @tournamentDoesNotExist.
  ///
  /// In en, this message translates to:
  /// **'This tournament does not exist.'**
  String get tournamentDoesNotExist;

  /// No description provided for @tournamentMayHaveBeenCanceled.
  ///
  /// In en, this message translates to:
  /// **'The tournament may have been cancelled if all players left before it started.'**
  String get tournamentMayHaveBeenCanceled;

  /// No description provided for @returnToTournamentsHomepage.
  ///
  /// In en, this message translates to:
  /// **'Return to tournaments homepage'**
  String get returnToTournamentsHomepage;

  /// No description provided for @monthlyPerfTypeRatingDistribution.
  ///
  /// In en, this message translates to:
  /// **'Monthly {param} rating distribution'**
  String monthlyPerfTypeRatingDistribution(String param);

  /// No description provided for @yourPerfTypeRatingIsRating.
  ///
  /// In en, this message translates to:
  /// **'Your {param1} rating is {param2}.'**
  String yourPerfTypeRatingIsRating(String param1, String param2);

  /// No description provided for @youAreBetterThanPercentOfPerfTypePlayers.
  ///
  /// In en, this message translates to:
  /// **'You are better than {param1} of {param2} players.'**
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2);

  /// No description provided for @userIsBetterThanPercentOfPerfTypePlayers.
  ///
  /// In en, this message translates to:
  /// **'{param1} is better than {param2} of {param3} players.'**
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3);

  /// No description provided for @youDoNotHaveAnEstablishedPerfTypeRating.
  ///
  /// In en, this message translates to:
  /// **'You do not have an established {param} rating.'**
  String youDoNotHaveAnEstablishedPerfTypeRating(String param);

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @cumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get cumulative;

  /// No description provided for @glicko2Rating.
  ///
  /// In en, this message translates to:
  /// **'Glicko-2 rating'**
  String get glicko2Rating;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your Email'**
  String get checkYourEmail;

  /// No description provided for @weHaveSentYouAnEmailClickTheLink.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent you an email. Click the link in the email to activate your account.'**
  String get weHaveSentYouAnEmailClickTheLink;

  /// No description provided for @ifYourEmailMatchesWeHaveSentYouALink.
  ///
  /// In en, this message translates to:
  /// **'If your email address matches an eligible account, we\'ve sent you an email with a link.'**
  String get ifYourEmailMatchesWeHaveSentYouALink;

  /// No description provided for @ifYouDoNotSeeTheEmailCheckOtherPlaces.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t see the email, check other places it might be, like your junk, spam, social, or other folders.'**
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces;

  /// No description provided for @byRegisteringYouAgreeToBeBoundByOur.
  ///
  /// In en, this message translates to:
  /// **'By registering, you agree to be bound by our {param}.'**
  String byRegisteringYouAgreeToBeBoundByOur(String param);

  /// No description provided for @networkLagBetweenYouAndLishogi.
  ///
  /// In en, this message translates to:
  /// **'Network lag between you and Lishogi'**
  String get networkLagBetweenYouAndLishogi;

  /// No description provided for @timeToProcessAMoveOnLishogiServer.
  ///
  /// In en, this message translates to:
  /// **'Time to process a move on Lishogi\'s server'**
  String get timeToProcessAMoveOnLishogiServer;

  /// No description provided for @downloadImported.
  ///
  /// In en, this message translates to:
  /// **'Download imported'**
  String get downloadImported;

  /// No description provided for @youCanAlsoScrollOverTheBoardToMoveInTheGame.
  ///
  /// In en, this message translates to:
  /// **'You can also scroll over the board to move in the game.'**
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame;

  /// No description provided for @analysisShapesHowTo.
  ///
  /// In en, this message translates to:
  /// **'Press shift+click or right-click to draw circles and arrows on the board.'**
  String get analysisShapesHowTo;

  /// No description provided for @letOtherPlayersMessageYou.
  ///
  /// In en, this message translates to:
  /// **'Let other players message you'**
  String get letOtherPlayersMessageYou;

  /// No description provided for @shareYourInsightsData.
  ///
  /// In en, this message translates to:
  /// **'Share your shogi insights data'**
  String get shareYourInsightsData;

  /// No description provided for @kidMode.
  ///
  /// In en, this message translates to:
  /// **'Kid mode'**
  String get kidMode;

  /// No description provided for @kidModeExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is about safety. In kid mode, all site communications are disabled. Enable this for your children and school students, to protect them from other internet users.'**
  String get kidModeExplanation;

  /// No description provided for @inKidModeTheLishogiLogoGetsIconX.
  ///
  /// In en, this message translates to:
  /// **'In kid mode, the Lishogi logo gets a {param} icon, so you know your kids are safe.'**
  String inKidModeTheLishogiLogoGetsIconX(String param);

  /// No description provided for @enableKidMode.
  ///
  /// In en, this message translates to:
  /// **'Enable Kid mode'**
  String get enableKidMode;

  /// No description provided for @disableKidMode.
  ///
  /// In en, this message translates to:
  /// **'Disable Kid mode'**
  String get disableKidMode;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @alternativelyYouCanX.
  ///
  /// In en, this message translates to:
  /// **'Alternatively you can {param}.'**
  String alternativelyYouCanX(String param);

  /// No description provided for @revokeAllSessions.
  ///
  /// In en, this message translates to:
  /// **'revoke all sessions except the current one'**
  String get revokeAllSessions;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @builtForTheLoveOfShogiNotMoney.
  ///
  /// In en, this message translates to:
  /// **'Built for the love of shogi, not money'**
  String get builtForTheLoveOfShogiNotMoney;

  /// No description provided for @everybodyGetsAllFeaturesForFree.
  ///
  /// In en, this message translates to:
  /// **'Everybody gets all features for free'**
  String get everybodyGetsAllFeaturesForFree;

  /// No description provided for @correspondenceShogi.
  ///
  /// In en, this message translates to:
  /// **'Correspondence shogi'**
  String get correspondenceShogi;

  /// No description provided for @viewTheSolution.
  ///
  /// In en, this message translates to:
  /// **'View the solution'**
  String get viewTheSolution;

  /// No description provided for @xHostsY.
  ///
  /// In en, this message translates to:
  /// **'{param1} hosts {param2}'**
  String xHostsY(String param1, String param2);

  /// No description provided for @xJoinsY.
  ///
  /// In en, this message translates to:
  /// **'{param1} joins {param2}'**
  String xJoinsY(String param1, String param2);

  /// No description provided for @xLikesY.
  ///
  /// In en, this message translates to:
  /// **'{param1} likes {param2}'**
  String xLikesY(String param1, String param2);

  /// No description provided for @xCreatesStudyY.
  ///
  /// In en, this message translates to:
  /// **'{param1} creates study {param2}'**
  String xCreatesStudyY(String param1, String param2);

  /// No description provided for @lobby.
  ///
  /// In en, this message translates to:
  /// **'Lobby'**
  String get lobby;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// No description provided for @anonymousUser.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymousUser;

  /// No description provided for @yourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score: {param}'**
  String yourScore(String param);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @systemBackground.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemBackground;

  /// No description provided for @transparent.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get transparent;

  /// No description provided for @customTheme.
  ///
  /// In en, this message translates to:
  /// **'Custom theme'**
  String get customTheme;

  /// No description provided for @backgroundImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Background image URL:'**
  String get backgroundImageUrl;

  /// No description provided for @backgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background colour:'**
  String get backgroundColor;

  /// No description provided for @gridColor.
  ///
  /// In en, this message translates to:
  /// **'Grid colour:'**
  String get gridColor;

  /// No description provided for @gridWidth.
  ///
  /// In en, this message translates to:
  /// **'Grid width:'**
  String get gridWidth;

  /// No description provided for @board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get board;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @gridSlim.
  ///
  /// In en, this message translates to:
  /// **'Slim'**
  String get gridSlim;

  /// No description provided for @gridThick.
  ///
  /// In en, this message translates to:
  /// **'Thick'**
  String get gridThick;

  /// No description provided for @gridVeryThick.
  ///
  /// In en, this message translates to:
  /// **'Very thick'**
  String get gridVeryThick;

  /// No description provided for @hands.
  ///
  /// In en, this message translates to:
  /// **'Hands'**
  String get hands;

  /// No description provided for @boardTheme.
  ///
  /// In en, this message translates to:
  /// **'Board theme'**
  String get boardTheme;

  /// No description provided for @pieceSet.
  ///
  /// In en, this message translates to:
  /// **'Piece set'**
  String get pieceSet;

  /// No description provided for @embedInYourWebsite.
  ///
  /// In en, this message translates to:
  /// **'Embed in your website'**
  String get embedInYourWebsite;

  /// No description provided for @usernameAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This username is already in use, please try another one.'**
  String get usernameAlreadyUsed;

  /// No description provided for @usernamePrefixInvalid.
  ///
  /// In en, this message translates to:
  /// **'The username must start with a letter.'**
  String get usernamePrefixInvalid;

  /// No description provided for @usernameSuffixInvalid.
  ///
  /// In en, this message translates to:
  /// **'The username must end with a letter or a number.'**
  String get usernameSuffixInvalid;

  /// No description provided for @usernameCharsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The username must only contain letters, numbers, underscores, and hyphens.'**
  String get usernameCharsInvalid;

  /// No description provided for @usernameUnacceptable.
  ///
  /// In en, this message translates to:
  /// **'This username is not acceptable.'**
  String get usernameUnacceptable;

  /// No description provided for @directlySupportLishogi.
  ///
  /// In en, this message translates to:
  /// **'Directly support Lishogi'**
  String get directlySupportLishogi;

  /// No description provided for @shogiBasics.
  ///
  /// In en, this message translates to:
  /// **'Shogi basics'**
  String get shogiBasics;

  /// No description provided for @coaches.
  ///
  /// In en, this message translates to:
  /// **'Coaches'**
  String get coaches;

  /// No description provided for @invalidNotation.
  ///
  /// In en, this message translates to:
  /// **'Invalid notation'**
  String get invalidNotation;

  /// No description provided for @invalidSfen.
  ///
  /// In en, this message translates to:
  /// **'Invalid SFEN'**
  String get invalidSfen;

  /// No description provided for @error_minLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum length is {param}'**
  String error_minLength(String param);

  /// No description provided for @error_maxLength.
  ///
  /// In en, this message translates to:
  /// **'Maximum length is {param}'**
  String error_maxLength(String param);

  /// No description provided for @error_min.
  ///
  /// In en, this message translates to:
  /// **'Must be greater or equal to {param}'**
  String error_min(String param);

  /// No description provided for @error_max.
  ///
  /// In en, this message translates to:
  /// **'Must be less or equal to {param}'**
  String error_max(String param);

  /// No description provided for @error_unknown.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error_unknown;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @challenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challenges;

  /// No description provided for @perfRatingX.
  ///
  /// In en, this message translates to:
  /// **'Rating: {param}'**
  String perfRatingX(String param);

  /// No description provided for @practiceWithComputer.
  ///
  /// In en, this message translates to:
  /// **'Practice with computer'**
  String get practiceWithComputer;

  /// No description provided for @anotherWasX.
  ///
  /// In en, this message translates to:
  /// **'Another was {param}'**
  String anotherWasX(String param);

  /// No description provided for @bestWasX.
  ///
  /// In en, this message translates to:
  /// **'Best was {param}'**
  String bestWasX(String param);

  /// No description provided for @youBrowsedAway.
  ///
  /// In en, this message translates to:
  /// **'You browsed away'**
  String get youBrowsedAway;

  /// No description provided for @resumePractice.
  ///
  /// In en, this message translates to:
  /// **'Resume practice'**
  String get resumePractice;

  /// No description provided for @theGameIsADraw.
  ///
  /// In en, this message translates to:
  /// **'The game is a draw.'**
  String get theGameIsADraw;

  /// No description provided for @computerThinking.
  ///
  /// In en, this message translates to:
  /// **'Computer thinking ...'**
  String get computerThinking;

  /// No description provided for @seeBestMove.
  ///
  /// In en, this message translates to:
  /// **'See best move'**
  String get seeBestMove;

  /// No description provided for @hideBestMove.
  ///
  /// In en, this message translates to:
  /// **'Hide best move'**
  String get hideBestMove;

  /// No description provided for @getAHint.
  ///
  /// In en, this message translates to:
  /// **'Get a hint'**
  String get getAHint;

  /// No description provided for @evaluatingYourMove.
  ///
  /// In en, this message translates to:
  /// **'Evaluating your move ...'**
  String get evaluatingYourMove;

  /// No description provided for @xWinsGame.
  ///
  /// In en, this message translates to:
  /// **'{param} wins'**
  String xWinsGame(String param);

  /// No description provided for @learnFromYourMistakes.
  ///
  /// In en, this message translates to:
  /// **'Learn from your mistakes'**
  String get learnFromYourMistakes;

  /// No description provided for @learnFromThisMistake.
  ///
  /// In en, this message translates to:
  /// **'Learn from this mistake'**
  String get learnFromThisMistake;

  /// No description provided for @skipThisMove.
  ///
  /// In en, this message translates to:
  /// **'Skip this move'**
  String get skipThisMove;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @prev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get prev;

  /// No description provided for @xWasPlayed.
  ///
  /// In en, this message translates to:
  /// **'{param} was played'**
  String xWasPlayed(String param);

  /// No description provided for @findBetterMoveForX.
  ///
  /// In en, this message translates to:
  /// **'Find a better move for {param}'**
  String findBetterMoveForX(String param);

  /// No description provided for @resumeLearning.
  ///
  /// In en, this message translates to:
  /// **'Resume learning'**
  String get resumeLearning;

  /// No description provided for @youCanDoBetter.
  ///
  /// In en, this message translates to:
  /// **'You can do better'**
  String get youCanDoBetter;

  /// No description provided for @tryAnotherMoveForX.
  ///
  /// In en, this message translates to:
  /// **'Try another move for {param}'**
  String tryAnotherMoveForX(String param);

  /// No description provided for @solution.
  ///
  /// In en, this message translates to:
  /// **'Solution'**
  String get solution;

  /// No description provided for @waitingForAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Waiting for analysis'**
  String get waitingForAnalysis;

  /// No description provided for @noMistakesFoundForX.
  ///
  /// In en, this message translates to:
  /// **'No mistakes found for {param}'**
  String noMistakesFoundForX(String param);

  /// No description provided for @doneReviewingXMistakes.
  ///
  /// In en, this message translates to:
  /// **'Done reviewing {param} mistakes'**
  String doneReviewingXMistakes(String param);

  /// No description provided for @doItAgain.
  ///
  /// In en, this message translates to:
  /// **'Do it again'**
  String get doItAgain;

  /// No description provided for @reviewXMistakes.
  ///
  /// In en, this message translates to:
  /// **'Review {param} mistakes'**
  String reviewXMistakes(String param);

  /// No description provided for @advantage.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get advantage;

  /// No description provided for @registerToSendChallenges.
  ///
  /// In en, this message translates to:
  /// **'Please register to send challenges.'**
  String get registerToSendChallenges;

  /// No description provided for @youCannotChallengeX.
  ///
  /// In en, this message translates to:
  /// **'You cannot challenge {param}.'**
  String youCannotChallengeX(String param);

  /// No description provided for @xDoesNotAcceptChallenges.
  ///
  /// In en, this message translates to:
  /// **'{param} does not accept challenges.'**
  String xDoesNotAcceptChallenges(String param);

  /// No description provided for @yourXRatingIsTooFarFromY.
  ///
  /// In en, this message translates to:
  /// **'Your {param1} rating is too far from {param2}.'**
  String yourXRatingIsTooFarFromY(String param1, String param2);

  /// No description provided for @cannotChallengeDueToProvisionalXRating.
  ///
  /// In en, this message translates to:
  /// **'Cannot challenge due to provisional {param} rating.'**
  String cannotChallengeDueToProvisionalXRating(String param);

  /// No description provided for @xOnlyAcceptsChallengesFromFriends.
  ///
  /// In en, this message translates to:
  /// **'{param} only accepts challenges from friends.'**
  String xOnlyAcceptsChallengesFromFriends(String param);

  /// No description provided for @conditionalPremoves.
  ///
  /// In en, this message translates to:
  /// **'Conditional premoves'**
  String get conditionalPremoves;

  /// No description provided for @addCurrentVariation.
  ///
  /// In en, this message translates to:
  /// **'Add current variation'**
  String get addCurrentVariation;

  /// No description provided for @playVariationToCreateConditionalPremoves.
  ///
  /// In en, this message translates to:
  /// **'Play a variation to create conditional premoves'**
  String get playVariationToCreateConditionalPremoves;

  /// No description provided for @noConditionalPremoves.
  ///
  /// In en, this message translates to:
  /// **'No conditional premoves'**
  String get noConditionalPremoves;

  /// No description provided for @playX.
  ///
  /// In en, this message translates to:
  /// **'Play {param}'**
  String playX(String param);

  /// No description provided for @sorry.
  ///
  /// In en, this message translates to:
  /// **'Sorry :('**
  String get sorry;

  /// No description provided for @weHadToTimeYouOutForAWhile.
  ///
  /// In en, this message translates to:
  /// **'We had to time you out for a while.'**
  String get weHadToTimeYouOutForAWhile;

  /// No description provided for @timeoutExpires.
  ///
  /// In en, this message translates to:
  /// **'The timeout expires {param}.'**
  String timeoutExpires(String param);

  /// No description provided for @why.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get why;

  /// No description provided for @pleasantShogiExperience.
  ///
  /// In en, this message translates to:
  /// **'We aim to provide a pleasant shogi experience for everyone.'**
  String get pleasantShogiExperience;

  /// No description provided for @goodPractice.
  ///
  /// In en, this message translates to:
  /// **'To that effect, we must ensure that all players follow good practice.'**
  String get goodPractice;

  /// No description provided for @potentialProblem.
  ///
  /// In en, this message translates to:
  /// **'When a potential problem is detected, we display this message.'**
  String get potentialProblem;

  /// No description provided for @howToAvoidThis.
  ///
  /// In en, this message translates to:
  /// **'How to avoid this?'**
  String get howToAvoidThis;

  /// No description provided for @playEveryGame.
  ///
  /// In en, this message translates to:
  /// **'Play every game you start.'**
  String get playEveryGame;

  /// No description provided for @tryToWin.
  ///
  /// In en, this message translates to:
  /// **'Try to win (or at least draw) every game you play.'**
  String get tryToWin;

  /// No description provided for @resignLostGames.
  ///
  /// In en, this message translates to:
  /// **'Resign lost games (don\'t let the clock run down).'**
  String get resignLostGames;

  /// No description provided for @temporaryInconvenience.
  ///
  /// In en, this message translates to:
  /// **'We apologise for the temporary inconvenience,'**
  String get temporaryInconvenience;

  /// No description provided for @wishYouGreatGames.
  ///
  /// In en, this message translates to:
  /// **'and wish you great games on lishogi.org.'**
  String get wishYouGreatGames;

  /// No description provided for @thankYouForReading.
  ///
  /// In en, this message translates to:
  /// **'Thank you for reading!'**
  String get thankYouForReading;

  /// No description provided for @lifetimeScore.
  ///
  /// In en, this message translates to:
  /// **'Lifetime score'**
  String get lifetimeScore;

  /// No description provided for @currentMatchScore.
  ///
  /// In en, this message translates to:
  /// **'Current match score'**
  String get currentMatchScore;

  /// No description provided for @agreementAssistance.
  ///
  /// In en, this message translates to:
  /// **'I agree that I will at no time receive assistance during my games (from a shogi computer, book, database or another person).'**
  String get agreementAssistance;

  /// No description provided for @agreementNice.
  ///
  /// In en, this message translates to:
  /// **'I agree that I will always be respectful to other players.'**
  String get agreementNice;

  /// No description provided for @agreementAccount.
  ///
  /// In en, this message translates to:
  /// **'I agree that I will not create multiple accounts.'**
  String get agreementAccount;

  /// No description provided for @agreementPolicy.
  ///
  /// In en, this message translates to:
  /// **'I agree that I will follow all Lishogi policies.'**
  String get agreementPolicy;

  /// No description provided for @agreeWithX.
  ///
  /// In en, this message translates to:
  /// **'I agree with: {param}'**
  String agreeWithX(String param);

  /// No description provided for @searchOrStartNewDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Search or start new conversation'**
  String get searchOrStartNewDiscussion;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @veryFastShogi.
  ///
  /// In en, this message translates to:
  /// **'Very fast shogi'**
  String get veryFastShogi;

  /// No description provided for @fastShogi.
  ///
  /// In en, this message translates to:
  /// **'Fast shogi'**
  String get fastShogi;

  /// No description provided for @puzzleDesc.
  ///
  /// In en, this message translates to:
  /// **'Shogi tactics trainer'**
  String get puzzleDesc;

  /// No description provided for @important.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get important;

  /// No description provided for @yourQuestionMayHaveBeenAnswered.
  ///
  /// In en, this message translates to:
  /// **'Your question may already have an answer {param1}'**
  String yourQuestionMayHaveBeenAnswered(String param1);

  /// No description provided for @inTheFAQ.
  ///
  /// In en, this message translates to:
  /// **'in the F.A.Q.'**
  String get inTheFAQ;

  /// No description provided for @toReportSomeoneForCheatingOrBadBehavior.
  ///
  /// In en, this message translates to:
  /// **'To report a user for cheating or bad behaviour, {param1}'**
  String toReportSomeoneForCheatingOrBadBehavior(String param1);

  /// No description provided for @useTheReportForm.
  ///
  /// In en, this message translates to:
  /// **'use the report form'**
  String get useTheReportForm;

  /// No description provided for @toRequestSupport.
  ///
  /// In en, this message translates to:
  /// **'To request support, {param1}'**
  String toRequestSupport(String param1);

  /// No description provided for @tryTheContactPage.
  ///
  /// In en, this message translates to:
  /// **'try the contact page'**
  String get tryTheContactPage;

  /// No description provided for @thisTopicIsArchived.
  ///
  /// In en, this message translates to:
  /// **'This topic has been archived and can no longer be replied to.'**
  String get thisTopicIsArchived;

  /// No description provided for @joinTheTeamXToPost.
  ///
  /// In en, this message translates to:
  /// **'Join the {param1}, to post in this forum'**
  String joinTheTeamXToPost(String param1);

  /// No description provided for @teamNamedX.
  ///
  /// In en, this message translates to:
  /// **'{param1} team'**
  String teamNamedX(String param1);

  /// No description provided for @youCannotPostYetPlaySomeGames.
  ///
  /// In en, this message translates to:
  /// **'You can\'t post in the forums yet. Play some games!'**
  String get youCannotPostYetPlaySomeGames;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @unsubscribe.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe'**
  String get unsubscribe;

  /// No description provided for @notationSystem.
  ///
  /// In en, this message translates to:
  /// **'Notation'**
  String get notationSystem;

  /// No description provided for @invadingPieces.
  ///
  /// In en, this message translates to:
  /// **'Invading pieces'**
  String get invadingPieces;

  /// No description provided for @enteringKing.
  ///
  /// In en, this message translates to:
  /// **'Entering king'**
  String get enteringKing;

  /// No description provided for @totalImpasseValue.
  ///
  /// In en, this message translates to:
  /// **'Total value'**
  String get totalImpasseValue;

  /// No description provided for @postGameStudy.
  ///
  /// In en, this message translates to:
  /// **'Post-game study'**
  String get postGameStudy;

  /// No description provided for @postGameStudies.
  ///
  /// In en, this message translates to:
  /// **'Post-game studies'**
  String get postGameStudies;

  /// No description provided for @postGameStudyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Post-game studies are listed in their own category and allow directly offering rematch or seeking a new game.'**
  String get postGameStudyExplanation;

  /// No description provided for @postGameStudiesOfGame.
  ///
  /// In en, this message translates to:
  /// **'Post-game studies of this game'**
  String get postGameStudiesOfGame;

  /// No description provided for @studyWithOpponent.
  ///
  /// In en, this message translates to:
  /// **'Study with opponent'**
  String get studyWithOpponent;

  /// No description provided for @studyOfPlayers.
  ///
  /// In en, this message translates to:
  /// **'Study of players'**
  String get studyOfPlayers;

  /// No description provided for @studyWith.
  ///
  /// In en, this message translates to:
  /// **'Study with:'**
  String get studyWith;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @standardStudy.
  ///
  /// In en, this message translates to:
  /// **'Standard study'**
  String get standardStudy;

  /// No description provided for @welcomeToX.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {param}!'**
  String welcomeToX(String param);

  /// No description provided for @hangOn.
  ///
  /// In en, this message translates to:
  /// **'Hang on!'**
  String get hangOn;

  /// No description provided for @gameInProgressWithX.
  ///
  /// In en, this message translates to:
  /// **'You have a game in progress with {param}.'**
  String gameInProgressWithX(String param);

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @gameInProgressDescription.
  ///
  /// In en, this message translates to:
  /// **'You can\'t start a new game until this one is finished.'**
  String get gameInProgressDescription;

  /// No description provided for @challengeDeclined.
  ///
  /// In en, this message translates to:
  /// **'Challenge declined'**
  String get challengeDeclined;

  /// No description provided for @challengeAccepted.
  ///
  /// In en, this message translates to:
  /// **'Challenge accepted'**
  String get challengeAccepted;

  /// No description provided for @challengeCanceled.
  ///
  /// In en, this message translates to:
  /// **'Challenge canceled'**
  String get challengeCanceled;

  /// No description provided for @challengeCorrespondenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Correspondence challenges stay active, even when you leave this page.'**
  String get challengeCorrespondenceDescription;

  /// No description provided for @openChallenge.
  ///
  /// In en, this message translates to:
  /// **'Open challenge'**
  String get openChallenge;

  /// No description provided for @challengeDescription.
  ///
  /// In en, this message translates to:
  /// **'Join the challenge or watch the game'**
  String get challengeDescription;

  /// No description provided for @challengeFromX.
  ///
  /// In en, this message translates to:
  /// **'Challenge from {param}'**
  String challengeFromX(String param);

  /// No description provided for @xChallengesY.
  ///
  /// In en, this message translates to:
  /// **'{param1} challenges {param2}'**
  String xChallengesY(String param1, String param2);

  /// No description provided for @pressXtoFocus.
  ///
  /// In en, this message translates to:
  /// **'Press {param} to focus'**
  String pressXtoFocus(String param);

  /// No description provided for @pressXtoSubmit.
  ///
  /// In en, this message translates to:
  /// **'Press {param} to submit'**
  String pressXtoSubmit(String param);

  /// No description provided for @clickGame.
  ///
  /// In en, this message translates to:
  /// **'Click to replay, analyse, and discuss the game!'**
  String get clickGame;

  /// No description provided for @analyse.
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get analyse;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @variantNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Variant not supported'**
  String get variantNotSupported;

  /// No description provided for @readyToPlay.
  ///
  /// In en, this message translates to:
  /// **'Ready to play'**
  String get readyToPlay;

  /// No description provided for @generalShogiDiscussionForum.
  ///
  /// In en, this message translates to:
  /// **'General Shogi Discussion'**
  String get generalShogiDiscussionForum;

  /// No description provided for @gameAnalysisForum.
  ///
  /// In en, this message translates to:
  /// **'Game Analysis'**
  String get gameAnalysisForum;

  /// No description provided for @lishogiFeedbackForum.
  ///
  /// In en, this message translates to:
  /// **'Lishogi Feedback'**
  String get lishogiFeedbackForum;

  /// No description provided for @offTopicDiscussionForum.
  ///
  /// In en, this message translates to:
  /// **'Off-Topic Discussion'**
  String get offTopicDiscussionForum;

  /// No description provided for @kickPlayer.
  ///
  /// In en, this message translates to:
  /// **'Kick player'**
  String get kickPlayer;

  /// No description provided for @managePlayers.
  ///
  /// In en, this message translates to:
  /// **'Manage players'**
  String get managePlayers;

  /// No description provided for @notReversible.
  ///
  /// In en, this message translates to:
  /// **'Not reversible'**
  String get notReversible;

  /// No description provided for @shareMainlineUrl.
  ///
  /// In en, this message translates to:
  /// **'Share mainline URL'**
  String get shareMainlineUrl;

  /// No description provided for @tourCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get tourCreated;

  /// No description provided for @tourRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get tourRecent;

  /// No description provided for @tourFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get tourFormat;

  /// No description provided for @tourUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tourUpcoming;

  /// No description provided for @bestResults.
  ///
  /// In en, this message translates to:
  /// **'Best results'**
  String get bestResults;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @dateStartedNewest.
  ///
  /// In en, this message translates to:
  /// **'Date started (newest)'**
  String get dateStartedNewest;

  /// No description provided for @timeAlmostUp.
  ///
  /// In en, this message translates to:
  /// **'Time is almost up!'**
  String get timeAlmostUp;

  /// No description provided for @gameAgainstX.
  ///
  /// In en, this message translates to:
  /// **'Game vs {param}'**
  String gameAgainstX(String param);

  /// No description provided for @pageReload.
  ///
  /// In en, this message translates to:
  /// **'Page needs to be reloaded'**
  String get pageReload;

  /// No description provided for @acceptPlayersStartSimul.
  ///
  /// In en, this message translates to:
  /// **'Once you\'ve accepted two or more players, you can start the simul.'**
  String get acceptPlayersStartSimul;

  /// No description provided for @acceptRandomCandidate.
  ///
  /// In en, this message translates to:
  /// **'Accept random candidate'**
  String get acceptRandomCandidate;

  /// No description provided for @simulIsFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get simulIsFull;

  /// No description provided for @exploreSiteAndHaveFun.
  ///
  /// In en, this message translates to:
  /// **'Explore the site and have fun :)'**
  String get exploreSiteAndHaveFun;

  /// No description provided for @hakoiriMusumeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Help the king escape through the bottom opening of the board by sliding the pieces.'**
  String get hakoiriMusumeExplanation;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @xJoinedTheGame.
  ///
  /// In en, this message translates to:
  /// **'{param} joined the game'**
  String xJoinedTheGame(String param);

  /// No description provided for @connectingToTheGame.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the game'**
  String get connectingToTheGame;

  /// No description provided for @bestMoveWasX.
  ///
  /// In en, this message translates to:
  /// **'Best move was {param}'**
  String bestMoveWasX(String param);

  /// No description provided for @mateCreatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Checkmate is now unavoidable'**
  String get mateCreatedDescription;

  /// No description provided for @mateDelayedDescription.
  ///
  /// In en, this message translates to:
  /// **'Not the best checkmate sequence'**
  String get mateDelayedDescription;

  /// No description provided for @mateLostDescription.
  ///
  /// In en, this message translates to:
  /// **'Lost forced checkmate sequence'**
  String get mateLostDescription;

  /// No description provided for @dotSymbol.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get dotSymbol;

  /// No description provided for @colonSymbol.
  ///
  /// In en, this message translates to:
  /// **':'**
  String get colonSymbol;

  /// No description provided for @tournamentCandidates.
  ///
  /// In en, this message translates to:
  /// **'Tournament candidates'**
  String get tournamentCandidates;

  /// No description provided for @kickedAndDeniedPlayers.
  ///
  /// In en, this message translates to:
  /// **'Kicked and denied players'**
  String get kickedAndDeniedPlayers;

  /// No description provided for @noPlayersJoinedYet.
  ///
  /// In en, this message translates to:
  /// **'No players joined yet'**
  String get noPlayersJoinedYet;

  /// No description provided for @tourClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tourClosed;

  /// No description provided for @proMode.
  ///
  /// In en, this message translates to:
  /// **'Professional mode'**
  String get proMode;

  /// No description provided for @proModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Illegal moves result in a loss, premoves are disabled, checks are not highlighted and only certain piece sets are allowed'**
  String get proModeDescription;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @ranks.
  ///
  /// In en, this message translates to:
  /// **'Ranks'**
  String get ranks;

  /// No description provided for @youRankedUp.
  ///
  /// In en, this message translates to:
  /// **'You ranked up!'**
  String get youRankedUp;

  /// No description provided for @ranksAfterStable.
  ///
  /// In en, this message translates to:
  /// **'Ranks are awarded only after stable rating is reached.'**
  String get ranksAfterStable;

  /// No description provided for @oneUrlPerLine.
  ///
  /// In en, this message translates to:
  /// **'One URL per line.'**
  String get oneUrlPerLine;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable'**
  String get translationUnavailable;

  /// No description provided for @newPlayerIntro.
  ///
  /// In en, this message translates to:
  /// **'Welcome to lishogi. If you\'re new here, this quick overview will help you get started and discover what the site offers.'**
  String get newPlayerIntro;

  /// No description provided for @newPlayerRegisterCta.
  ///
  /// In en, this message translates to:
  /// **'Create an account to unlock all features'**
  String get newPlayerRegisterCta;

  /// No description provided for @newPlayerPreferences.
  ///
  /// In en, this message translates to:
  /// **'Customize the look and feel of the site - piece sets, boards, notation, sounds and more.'**
  String get newPlayerPreferences;

  /// No description provided for @newPlayerLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn how each piece moves, understand the basic rules, and practice with guided lessons.'**
  String get newPlayerLearn;

  /// No description provided for @newPlayerPlayPeople.
  ///
  /// In en, this message translates to:
  /// **'Play rated or casual games against other players, or challenge your friends.'**
  String get newPlayerPlayPeople;

  /// No description provided for @newPlayerPlayAi.
  ///
  /// In en, this message translates to:
  /// **'Practice against the computer and choose a difficulty that matches your level.'**
  String get newPlayerPlayAi;

  /// No description provided for @newPlayerTournaments.
  ///
  /// In en, this message translates to:
  /// **'Play in shogi tournaments against other players or organize your own tournaments.'**
  String get newPlayerTournaments;

  /// No description provided for @newPlayerPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Improve your skills by solving shogi puzzles.'**
  String get newPlayerPuzzles;

  /// No description provided for @newPlayerStudies.
  ///
  /// In en, this message translates to:
  /// **'Studies and lessons created by the community - or create and share your own.'**
  String get newPlayerStudies;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get allLanguages;

  /// No description provided for @begForDonations.
  ///
  /// In en, this message translates to:
  /// **'Everything on Lishogi is free for everyone forever. If you can, please consider donating to help the project.'**
  String get begForDonations;

  /// No description provided for @chooseFileOrDrag.
  ///
  /// In en, this message translates to:
  /// **'Choose a file or drag it here'**
  String get chooseFileOrDrag;

  /// No description provided for @profilePicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get profilePicture;

  /// No description provided for @documentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get documentation;

  /// No description provided for @lishogiUsername.
  ///
  /// In en, this message translates to:
  /// **'Lishogi username'**
  String get lishogiUsername;

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here, yet.'**
  String get nothingHere;

  /// No description provided for @mentionedYouInX.
  ///
  /// In en, this message translates to:
  /// **'mentioned you in « {param} ».'**
  String mentionedYouInX(String param);

  /// No description provided for @xMentionedYouInY.
  ///
  /// In en, this message translates to:
  /// **'{param1} mentioned you in « {param2} ».'**
  String xMentionedYouInY(String param1, String param2);

  /// No description provided for @invitedYouToX.
  ///
  /// In en, this message translates to:
  /// **'invited you to « {param} ».'**
  String invitedYouToX(String param);

  /// No description provided for @xInvitedYouToY.
  ///
  /// In en, this message translates to:
  /// **'{param1} invited you to « {param2} ».'**
  String xInvitedYouToY(String param1, String param2);

  /// No description provided for @youAreNowPartOfTeam.
  ///
  /// In en, this message translates to:
  /// **'You are now part of the team.'**
  String get youAreNowPartOfTeam;

  /// No description provided for @youHaveJoinedTeamX.
  ///
  /// In en, this message translates to:
  /// **'You have joined « {param} ».'**
  String youHaveJoinedTeamX(String param);

  /// No description provided for @tournamentComingUp.
  ///
  /// In en, this message translates to:
  /// **'Tournament you signed up for is coming up'**
  String get tournamentComingUp;

  /// No description provided for @doNotForget.
  ///
  /// In en, this message translates to:
  /// **'Do not forget!'**
  String get doNotForget;

  /// No description provided for @adjournedGameWithX.
  ///
  /// In en, this message translates to:
  /// **'Adjourned game with {param}'**
  String adjournedGameWithX(String param);

  /// No description provided for @lostAgainstCheater.
  ///
  /// In en, this message translates to:
  /// **'You lost to a cheater'**
  String get lostAgainstCheater;

  /// No description provided for @refundXPointsPerfY.
  ///
  /// In en, this message translates to:
  /// **'Refund: {param1} {param2} rating points.'**
  String refundXPointsPerfY(String param1, String param2);

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications.'**
  String get noNotifications;

  /// No description provided for @browserNoNotificationPopups.
  ///
  /// In en, this message translates to:
  /// **'Browser does not support notification popups'**
  String get browserNoNotificationPopups;

  /// No description provided for @notificationPopupsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notification popups disabled by browser setting'**
  String get notificationPopupsDisabled;

  /// No description provided for @failedToLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get failedToLoadNotifications;

  /// No description provided for @failedToClearNotifications.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear notifications'**
  String get failedToClearNotifications;

  /// No description provided for @failedToLoadChallenges.
  ///
  /// In en, this message translates to:
  /// **'Failed to load challenges'**
  String get failedToLoadChallenges;

  /// No description provided for @failedToDeclineChallenge.
  ///
  /// In en, this message translates to:
  /// **'Failed to decline the challenge'**
  String get failedToDeclineChallenge;

  /// No description provided for @failedToCancelChallenge.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel the challenge'**
  String get failedToCancelChallenge;

  /// No description provided for @failedToUpdateSubscription.
  ///
  /// In en, this message translates to:
  /// **'Failed to update the subscription'**
  String get failedToUpdateSubscription;

  /// No description provided for @failedToSaveCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to save categories'**
  String get failedToSaveCategories;

  /// No description provided for @imageStillUploading.
  ///
  /// In en, this message translates to:
  /// **'The image is still uploading, please wait before saving.'**
  String get imageStillUploading;

  /// No description provided for @copyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrl;

  /// No description provided for @orInviteLishogiUser.
  ///
  /// In en, this message translates to:
  /// **'Or invite a Lishogi user'**
  String get orInviteLishogiUser;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @dragToResize.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize'**
  String get dragToResize;

  /// No description provided for @noPlayerFound.
  ///
  /// In en, this message translates to:
  /// **'No player found'**
  String get noPlayerFound;

  /// No description provided for @failure.
  ///
  /// In en, this message translates to:
  /// **'Failure'**
  String get failure;

  /// No description provided for @counters.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get counters;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @aboutHeading.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutHeading;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @enableBlindMode.
  ///
  /// In en, this message translates to:
  /// **'Accessibility: Enable blind mode'**
  String get enableBlindMode;

  /// No description provided for @disableBlindMode.
  ///
  /// In en, this message translates to:
  /// **'Accessibility: Disable blind mode'**
  String get disableBlindMode;

  /// No description provided for @reportSpamOrOffensiveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Report spam or offensive language'**
  String get reportSpamOrOffensiveLanguage;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @poorConnection.
  ///
  /// In en, this message translates to:
  /// **'Poor connection'**
  String get poorConnection;

  /// No description provided for @decentConnection.
  ///
  /// In en, this message translates to:
  /// **'Decent connection'**
  String get decentConnection;

  /// No description provided for @goodConnection.
  ///
  /// In en, this message translates to:
  /// **'Good connection'**
  String get goodConnection;

  /// No description provided for @excellentConnection.
  ///
  /// In en, this message translates to:
  /// **'Excellent connection'**
  String get excellentConnection;

  /// No description provided for @xChampion.
  ///
  /// In en, this message translates to:
  /// **'{param} Champion!'**
  String xChampion(String param);

  /// No description provided for @xTopTwo.
  ///
  /// In en, this message translates to:
  /// **'{param} Top 2!'**
  String xTopTwo(String param);

  /// No description provided for @xTopThree.
  ///
  /// In en, this message translates to:
  /// **'{param} Top 3 player!'**
  String xTopThree(String param);

  /// No description provided for @xTopTen.
  ///
  /// In en, this message translates to:
  /// **'{param} Top 10 player!'**
  String xTopTen(String param);

  /// No description provided for @congratulationsRatingThreshold.
  ///
  /// In en, this message translates to:
  /// **'Congratulations for breaking the {param} rating threshold!'**
  String congratulationsRatingThreshold(String param);

  /// No description provided for @titleVerificationReason.
  ///
  /// In en, this message translates to:
  /// **'To ensure honest players aren\'t falsely accused of cheating, we request titled players to identify themselves. You can confirm your title and decide to remain anonymous. We will not reveal your identity.'**
  String get titleVerificationReason;

  /// No description provided for @titleVerificationContact.
  ///
  /// In en, this message translates to:
  /// **'Please contact us by email at {param}. You can also contact a moderator on lishogi.org.'**
  String titleVerificationContact(String param);

  /// No description provided for @gotItThanks.
  ///
  /// In en, this message translates to:
  /// **'Got it, thanks!'**
  String get gotItThanks;

  /// No description provided for @noOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have an official title'**
  String get noOfficialTitle;

  /// No description provided for @closedAccount.
  ///
  /// In en, this message translates to:
  /// **'CLOSED'**
  String get closedAccount;

  /// No description provided for @emailUsage.
  ///
  /// In en, this message translates to:
  /// **'We will only use it for your account, such as signup confirmation, login links and password reset.'**
  String get emailUsage;

  /// No description provided for @magicLinkExplanation.
  ///
  /// In en, this message translates to:
  /// **'We will send you an email containing a link to log you in.'**
  String get magicLinkExplanation;

  /// No description provided for @almostThereX.
  ///
  /// In en, this message translates to:
  /// **'Almost there, {param1}! Now check your email ({param2}) for signup confirmation.'**
  String almostThereX(String param1, String param2);

  /// No description provided for @clickHereForHelp.
  ///
  /// In en, this message translates to:
  /// **'Click here for help'**
  String get clickHereForHelp;

  /// No description provided for @torExitNode.
  ///
  /// In en, this message translates to:
  /// **'Tor exit node'**
  String get torExitNode;

  /// No description provided for @oops.
  ///
  /// In en, this message translates to:
  /// **'Oops'**
  String get oops;

  /// No description provided for @torCannotSignup.
  ///
  /// In en, this message translates to:
  /// **'Sorry, you can\'t sign up to Lishogi through Tor!'**
  String get torCannotSignup;

  /// No description provided for @torPlayAnonymously.
  ///
  /// In en, this message translates to:
  /// **'You can play, train and use almost all Lishogi features as an anonymous user.'**
  String get torPlayAnonymously;

  /// No description provided for @notReceivingIt.
  ///
  /// In en, this message translates to:
  /// **'Not receiving it?'**
  String get notReceivingIt;

  /// No description provided for @makeSureEmailIsCorrect.
  ///
  /// In en, this message translates to:
  /// **'Make sure your email address is correct:'**
  String get makeSureEmailIsCorrect;

  /// No description provided for @changeIt.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get changeIt;

  /// No description provided for @waitUpToFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'Wait up to 5 minutes.'**
  String get waitUpToFiveMinutes;

  /// No description provided for @emailMayTakeAWhile.
  ///
  /// In en, this message translates to:
  /// **'Depending on your email provider, it can take a while to arrive.'**
  String get emailMayTakeAWhile;

  /// No description provided for @stillNotGettingIt.
  ///
  /// In en, this message translates to:
  /// **'Still not getting it?'**
  String get stillNotGettingIt;

  /// No description provided for @didYouMakeSureEmailIsCorrect.
  ///
  /// In en, this message translates to:
  /// **'Did you make sure your email address is correct?'**
  String get didYouMakeSureEmailIsCorrect;

  /// No description provided for @didYouWaitFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'Did you wait 5 minutes?'**
  String get didYouWaitFiveMinutes;

  /// No description provided for @ifSoX.
  ///
  /// In en, this message translates to:
  /// **'If so, {param}.'**
  String ifSoX(String param);

  /// No description provided for @proceedToHelpPage.
  ///
  /// In en, this message translates to:
  /// **'proceed to this page to solve the issue'**
  String get proceedToHelpPage;

  /// No description provided for @mustAgreeToPolicies.
  ///
  /// In en, this message translates to:
  /// **'You must agree to the Lishogi policies listed below:'**
  String get mustAgreeToPolicies;

  /// No description provided for @newPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The new passwords don\'t match'**
  String get newPasswordsDontMatch;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign up failed. Please try again.'**
  String get signupFailed;

  /// No description provided for @waitFewSecondsAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please wait a few seconds and try again.'**
  String get waitFewSecondsAndTryAgain;

  /// No description provided for @formExpired.
  ///
  /// In en, this message translates to:
  /// **'This form has expired. Please try again.'**
  String get formExpired;

  /// No description provided for @linkInvalidOrExpired.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or has expired. Please request a new one.'**
  String get linkInvalidOrExpired;

  /// No description provided for @linkInvalidOrOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'This link is no longer valid, or is for a different account.'**
  String get linkInvalidOrOtherAccount;

  /// No description provided for @usernameAlreadyChanged.
  ///
  /// In en, this message translates to:
  /// **'You have already changed your username'**
  String get usernameAlreadyChanged;

  /// No description provided for @pleaseWaitBeforeTryingAgain.
  ///
  /// In en, this message translates to:
  /// **'Please wait some time before trying again.'**
  String get pleaseWaitBeforeTryingAgain;

  /// No description provided for @errorOccurredX.
  ///
  /// In en, this message translates to:
  /// **'Error occurred - {param}'**
  String errorOccurredX(String param);

  /// No description provided for @reopenYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Reopen your account'**
  String get reopenYourAccount;

  /// No description provided for @reopenAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'If you closed your account, but have since changed your mind, you can reopen it here.'**
  String get reopenAccountIntro;

  /// No description provided for @reopenAccountConditions.
  ///
  /// In en, this message translates to:
  /// **'You need the email address the account had when you closed it. Reopening does not work if a moderator closed the account, if the account was restricted, or if another account now uses that email address.'**
  String get reopenAccountConditions;

  /// No description provided for @reopenAccountCaptcha.
  ///
  /// In en, this message translates to:
  /// **'Solve the shogi captcha below, and we will send you an email containing a link to reopen your account.'**
  String get reopenAccountCaptcha;

  /// No description provided for @emailOfTheAccount.
  ///
  /// In en, this message translates to:
  /// **'Email address associated with the account'**
  String get emailOfTheAccount;

  /// No description provided for @noAccountWithUsername.
  ///
  /// In en, this message translates to:
  /// **'No account found with this username.'**
  String get noAccountWithUsername;

  /// No description provided for @accountAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'This account is already active.'**
  String get accountAlreadyActive;

  /// No description provided for @loggedInDevicesX.
  ///
  /// In en, this message translates to:
  /// **'This is a list of devices and applications that are logged into your account. If you notice any suspicious activity, make sure to {param1} and {param2}.'**
  String loggedInDevicesX(String param1, String param2);

  /// No description provided for @checkYourRecoveryEmail.
  ///
  /// In en, this message translates to:
  /// **'check your recovery email address'**
  String get checkYourRecoveryEmail;

  /// No description provided for @changeYourPassword.
  ///
  /// In en, this message translates to:
  /// **'change your password'**
  String get changeYourPassword;

  /// No description provided for @currentSession.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get currentSession;

  /// No description provided for @thirdPartyAppPermissionsX.
  ///
  /// In en, this message translates to:
  /// **'Third party application with permissions: {param}'**
  String thirdPartyAppPermissionsX(String param);

  /// No description provided for @thirdPartyAppPublicData.
  ///
  /// In en, this message translates to:
  /// **'Third party application using only public data.'**
  String get thirdPartyAppPublicData;

  /// No description provided for @lastUsedX.
  ///
  /// In en, this message translates to:
  /// **'Last used {param}'**
  String lastUsedX(String param);

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @failedToRevokeAccess.
  ///
  /// In en, this message translates to:
  /// **'Failed to revoke access'**
  String get failedToRevokeAccess;

  /// No description provided for @emailConfirmHelp.
  ///
  /// In en, this message translates to:
  /// **'Help with email confirmation'**
  String get emailConfirmHelp;

  /// No description provided for @didNotReceiveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'You signed up, but didn\'t receive your confirmation email?'**
  String get didNotReceiveConfirmation;

  /// No description provided for @whatUsernameDidYouCreate.
  ///
  /// In en, this message translates to:
  /// **'What username did you create?'**
  String get whatUsernameDidYouCreate;

  /// No description provided for @noUserByNameX.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any user by this name: {param}.'**
  String noUserByNameX(String param);

  /// No description provided for @youCanUseItToX.
  ///
  /// In en, this message translates to:
  /// **'You can use it to {param}.'**
  String youCanUseItToX(String param);

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'create a new account'**
  String get createNewAccount;

  /// No description provided for @emailSentToX.
  ///
  /// In en, this message translates to:
  /// **'We have sent an email to {param}.'**
  String emailSentToX(String param);

  /// No description provided for @emailTakesTime.
  ///
  /// In en, this message translates to:
  /// **'It can take some time to arrive.'**
  String get emailTakesTime;

  /// No description provided for @waitTenMinutes.
  ///
  /// In en, this message translates to:
  /// **'Wait 10 minutes and refresh your email inbox.'**
  String get waitTenMinutes;

  /// No description provided for @checkSpamFolder.
  ///
  /// In en, this message translates to:
  /// **'Also check your spam folder, it might end up there. If so, mark it as NOT spam.'**
  String get checkSpamFolder;

  /// No description provided for @sendUsThisEmail.
  ///
  /// In en, this message translates to:
  /// **'If everything else fails, then send us this email:'**
  String get sendUsThisEmail;

  /// No description provided for @copyAndSendToX.
  ///
  /// In en, this message translates to:
  /// **'Copy and paste the above text and send it to {param}'**
  String copyAndSendToX(String param);

  /// No description provided for @weWillComeBackToYou.
  ///
  /// In en, this message translates to:
  /// **'We will come back to you shortly to help you complete your signup.'**
  String get weWillComeBackToYou;

  /// No description provided for @userXIsConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The user {param} is successfully confirmed.'**
  String userXIsConfirmed(String param);

  /// No description provided for @youCanX.
  ///
  /// In en, this message translates to:
  /// **'You can {param}.'**
  String youCanX(String param);

  /// No description provided for @loginRightNowAsX.
  ///
  /// In en, this message translates to:
  /// **'login right now as {param}'**
  String loginRightNowAsX(String param);

  /// No description provided for @noConfirmationNeeded.
  ///
  /// In en, this message translates to:
  /// **'You do not need a confirmation email.'**
  String get noConfirmationNeeded;

  /// No description provided for @accountXIsClosed.
  ///
  /// In en, this message translates to:
  /// **'The account {param} is closed.'**
  String accountXIsClosed(String param);

  /// No description provided for @accountXHasNoEmail.
  ///
  /// In en, this message translates to:
  /// **'The account {param} doesn\'t have an email.'**
  String accountXHasNoEmail(String param);

  /// No description provided for @visitTheX.
  ///
  /// In en, this message translates to:
  /// **'Visit the {param}.'**
  String visitTheX(String param);

  /// No description provided for @contactPage.
  ///
  /// In en, this message translates to:
  /// **'contact page'**
  String get contactPage;

  /// No description provided for @youOrXTooManyGames.
  ///
  /// In en, this message translates to:
  /// **'You or {param} have too many ongoing games.'**
  String youOrXTooManyGames(String param);

  /// No description provided for @alreadyPlayingX.
  ///
  /// In en, this message translates to:
  /// **'You are already playing {param}'**
  String alreadyPlayingX(String param);

  /// No description provided for @failedToCreateRematch.
  ///
  /// In en, this message translates to:
  /// **'Sorry, couldn\'t create the rematch.'**
  String get failedToCreateRematch;

  /// No description provided for @thereIsAGameInProgress.
  ///
  /// In en, this message translates to:
  /// **'There is a game in progress!'**
  String get thereIsAGameInProgress;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'403 - Access denied!'**
  String get accessDenied;

  /// No description provided for @notAuthorizedToAccessPage.
  ///
  /// In en, this message translates to:
  /// **'You tried to visit a page you\'re not authorized to access.'**
  String get notAuthorizedToAccessPage;

  /// No description provided for @simultaneousExhibition.
  ///
  /// In en, this message translates to:
  /// **'Simultaneous exhibition'**
  String get simultaneousExhibition;

  /// No description provided for @simulLabel.
  ///
  /// In en, this message translates to:
  /// **'SIMUL'**
  String get simulLabel;

  /// No description provided for @nbWinsShort.
  ///
  /// In en, this message translates to:
  /// **'{param} W'**
  String nbWinsShort(String param);

  /// No description provided for @nbDrawsShort.
  ///
  /// In en, this message translates to:
  /// **'{param} D'**
  String nbDrawsShort(String param);

  /// No description provided for @nbLossesShort.
  ///
  /// In en, this message translates to:
  /// **'{param} L'**
  String nbLossesShort(String param);

  /// No description provided for @nbOngoingShort.
  ///
  /// In en, this message translates to:
  /// **'{param} ongoing'**
  String nbOngoingShort(String param);

  /// No description provided for @aboutSimulImageAlt.
  ///
  /// In en, this message translates to:
  /// **'Simul IRL with Bobby Fischer'**
  String get aboutSimulImageAlt;

  /// No description provided for @postEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get postEdited;

  /// No description provided for @deleteTopic.
  ///
  /// In en, this message translates to:
  /// **'Delete topic'**
  String get deleteTopic;

  /// No description provided for @deleteTopicConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the whole topic with all its replies?'**
  String get deleteTopicConfirm;

  /// No description provided for @postErased.
  ///
  /// In en, this message translates to:
  /// **'erased'**
  String get postErased;

  /// No description provided for @xReactedWithY.
  ///
  /// In en, this message translates to:
  /// **'{param1} reacted with {param2}'**
  String xReactedWithY(String param1, String param2);

  /// No description provided for @cannotPostToCategory.
  ///
  /// In en, this message translates to:
  /// **'You cannot post to this category'**
  String get cannotPostToCategory;

  /// No description provided for @postLengthXToY.
  ///
  /// In en, this message translates to:
  /// **'A post must have between {param1} and {param2} characters.'**
  String postLengthXToY(String param1, String param2);

  /// No description provided for @postNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'Post no longer exists.'**
  String get postNoLongerExists;

  /// No description provided for @notAuthorizedToEditPost.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to modify this post.'**
  String get notAuthorizedToEditPost;

  /// No description provided for @postCannotBeEdited.
  ///
  /// In en, this message translates to:
  /// **'Post can no longer be edited'**
  String get postCannotBeEdited;

  /// No description provided for @editWasNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your edit was not saved:'**
  String get editWasNotSaved;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later.'**
  String get tooManyRequests;

  /// No description provided for @failedToDeletePost.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the post'**
  String get failedToDeletePost;

  /// No description provided for @failedToReact.
  ///
  /// In en, this message translates to:
  /// **'Failed to send forum post reaction'**
  String get failedToReact;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'The game could not be imported, please try again later.'**
  String get importFailed;

  /// No description provided for @tooManyImports.
  ///
  /// In en, this message translates to:
  /// **'Too many games imported, please try again later.'**
  String get tooManyImports;

  /// No description provided for @invalidClock.
  ///
  /// In en, this message translates to:
  /// **'Invalid clock'**
  String get invalidClock;

  /// No description provided for @variantTimeControlUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t play that time control with this variant'**
  String get variantTimeControlUnavailable;

  /// No description provided for @noRatedUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Can\'t create rated unlimited in lobby'**
  String get noRatedUnlimited;

  /// No description provided for @invalidHandicap.
  ///
  /// In en, this message translates to:
  /// **'Invalid handicap'**
  String get invalidHandicap;

  /// No description provided for @chooseColorForHandicap.
  ///
  /// In en, this message translates to:
  /// **'Choose a colour for a handicap game'**
  String get chooseColorForHandicap;

  /// No description provided for @invalidCharacters.
  ///
  /// In en, this message translates to:
  /// **'Invalid characters'**
  String get invalidCharacters;

  /// No description provided for @mustNotContainLishogi.
  ///
  /// In en, this message translates to:
  /// **'Must not contain \"lishogi\"'**
  String get mustNotContainLishogi;

  /// No description provided for @atLeastOneVariant.
  ///
  /// In en, this message translates to:
  /// **'At least one variant'**
  String get atLeastOneVariant;

  /// No description provided for @customPositionOneVariant.
  ///
  /// In en, this message translates to:
  /// **'Custom position allowed only with one variant'**
  String get customPositionOneVariant;

  /// No description provided for @customPositionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Custom position is not valid'**
  String get customPositionInvalid;

  /// No description provided for @tooManySimuls.
  ///
  /// In en, this message translates to:
  /// **'Too many simuls created, please try again later.'**
  String get tooManySimuls;

  /// No description provided for @dateMustBeInFuture.
  ///
  /// In en, this message translates to:
  /// **'The date must be set in the future'**
  String get dateMustBeInFuture;

  /// No description provided for @tooManyTournaments.
  ///
  /// In en, this message translates to:
  /// **'Too many tournaments created, please try again later.'**
  String get tooManyTournaments;

  /// No description provided for @newTeamBattle.
  ///
  /// In en, this message translates to:
  /// **'New Team Battle'**
  String get newTeamBattle;

  /// No description provided for @entryConditions.
  ///
  /// In en, this message translates to:
  /// **'Entry conditions'**
  String get entryConditions;

  /// No description provided for @askToJoinHelp.
  ///
  /// In en, this message translates to:
  /// **'Players can only join after you approve their request'**
  String get askToJoinHelp;

  /// No description provided for @maxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Max players allowed to join'**
  String get maxPlayers;

  /// No description provided for @maxPlayersHelp.
  ///
  /// In en, this message translates to:
  /// **'Cannot be higher than format default'**
  String get maxPlayersHelp;

  /// No description provided for @minimumRatedGames.
  ///
  /// In en, this message translates to:
  /// **'Minimum rated games'**
  String get minimumRatedGames;

  /// No description provided for @minimumRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minimumRating;

  /// No description provided for @maximumWeeklyRating.
  ///
  /// In en, this message translates to:
  /// **'Maximum weekly rating'**
  String get maximumWeeklyRating;

  /// No description provided for @ratedTournamentHelp.
  ///
  /// In en, this message translates to:
  /// **'Games are rated and impact players ratings'**
  String get ratedTournamentHelp;

  /// No description provided for @tournamentChatHelp.
  ///
  /// In en, this message translates to:
  /// **'Let players discuss in a chat room'**
  String get tournamentChatHelp;

  /// No description provided for @positionHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste a valid SFEN to start every game from a given position.'**
  String get positionHelp;

  /// No description provided for @positionHelpEditorX.
  ///
  /// In en, this message translates to:
  /// **'You can use the {param} to generate a SFEN position, then paste it here.'**
  String positionHelpEditorX(String param);

  /// No description provided for @positionHelpEditorLink.
  ///
  /// In en, this message translates to:
  /// **'board editor'**
  String get positionHelpEditorLink;

  /// No description provided for @positionHelpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to start games from the normal initial position.'**
  String get positionHelpEmpty;

  /// No description provided for @leaveEmptyToStartNow.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to start now'**
  String get leaveEmptyToStartNow;

  /// No description provided for @tournamentDescriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'Anything special you want to tell the participants? Try to keep it short.'**
  String get tournamentDescriptionHelp;

  /// No description provided for @cannotReceiveChallenges.
  ///
  /// In en, this message translates to:
  /// **'You cannot receive challenges from all users'**
  String get cannotReceiveChallenges;

  /// No description provided for @notOrganizedByLishogi.
  ///
  /// In en, this message translates to:
  /// **'This tournament is NOT organized by Lishogi.'**
  String get notOrganizedByLishogi;

  /// No description provided for @notResponsibleForPrizes.
  ///
  /// In en, this message translates to:
  /// **'If it has prizes, Lishogi is NOT responsible for paying them.'**
  String get notResponsibleForPrizes;

  /// No description provided for @tourFinishInFuture.
  ///
  /// In en, this message translates to:
  /// **'Finish date needs to be in the future'**
  String get tourFinishInFuture;

  /// No description provided for @tourVariantLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change variant after players have joined'**
  String get tourVariantLocked;

  /// No description provided for @tourClockLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change clock control after players have joined'**
  String get tourClockLocked;

  /// No description provided for @tourRatedLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change rated mode after players have joined'**
  String get tourRatedLocked;

  /// No description provided for @tourProModeLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change to professional mode after players have joined'**
  String get tourProModeLocked;

  /// No description provided for @tourFormatLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change format after tournament is created'**
  String get tourFormatLocked;

  /// No description provided for @tourCandidatesLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change tournament from \'candidates only\' to open, if candidates list is not empty'**
  String get tourCandidatesLocked;

  /// No description provided for @tourDurationLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change tournament duration after tournament ends'**
  String get tourDurationLocked;

  /// No description provided for @tourInvalidPosition.
  ///
  /// In en, this message translates to:
  /// **'Invalid starting position'**
  String get tourInvalidPosition;

  /// No description provided for @tourInvalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Provide valid duration'**
  String get tourInvalidDuration;

  /// No description provided for @tourEndTooEarly.
  ///
  /// In en, this message translates to:
  /// **'End date needs to come at least 20 minutes after start date'**
  String get tourEndTooEarly;

  /// No description provided for @tourCannotBeRated.
  ///
  /// In en, this message translates to:
  /// **'Games with this time control cannot be rated'**
  String get tourCannotBeRated;

  /// No description provided for @tourNoArenaCorrespondence.
  ///
  /// In en, this message translates to:
  /// **'Cannot have correspondence in arena format'**
  String get tourNoArenaCorrespondence;

  /// No description provided for @tourDurationTooShort.
  ///
  /// In en, this message translates to:
  /// **'Increase tournament duration, or decrease game clock'**
  String get tourDurationTooShort;

  /// No description provided for @tourDurationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Reduce tournament duration'**
  String get tourDurationTooLong;

  /// No description provided for @tourTeamBattleArenaOnly.
  ///
  /// In en, this message translates to:
  /// **'Team battle supports only arena format'**
  String get tourTeamBattleArenaOnly;

  /// No description provided for @tourTeamBattleNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'Team battle doesn\'t support candidates only option'**
  String get tourTeamBattleNoCandidates;

  /// No description provided for @tourInvalidMaxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Invalid max players - limit must be less than format default (faq) and greater than 1'**
  String get tourInvalidMaxPlayers;

  /// No description provided for @tourInvalidRatings.
  ///
  /// In en, this message translates to:
  /// **'Invalid ratings'**
  String get tourInvalidRatings;

  /// No description provided for @xTournamentStats.
  ///
  /// In en, this message translates to:
  /// **'{param} tournament stats'**
  String xTournamentStats(String param);

  /// No description provided for @rankAvgExplanation.
  ///
  /// In en, this message translates to:
  /// **'The rank avg is a percentage of your ranking. Lower is better.'**
  String get rankAvgExplanation;

  /// No description provided for @rankAvgExample.
  ///
  /// In en, this message translates to:
  /// **'For instance, being ranked 3 in a tournament of 100 players = 3%. Being ranked 10 in a tournament of 1000 players = 1%.'**
  String get rankAvgExample;

  /// No description provided for @averagesAreX.
  ///
  /// In en, this message translates to:
  /// **'All averages on this page are {param}.'**
  String averagesAreX(String param);

  /// No description provided for @medians.
  ///
  /// In en, this message translates to:
  /// **'medians'**
  String get medians;

  /// No description provided for @pointsAvg.
  ///
  /// In en, this message translates to:
  /// **'Points avg'**
  String get pointsAvg;

  /// No description provided for @pointsSum.
  ///
  /// In en, this message translates to:
  /// **'Points sum'**
  String get pointsSum;

  /// No description provided for @rankAvg.
  ///
  /// In en, this message translates to:
  /// **'Rank avg'**
  String get rankAvg;

  /// No description provided for @totalRow.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalRow;

  /// No description provided for @xHasNotCreatedTournaments.
  ///
  /// In en, this message translates to:
  /// **'{param} hasn\'t created any tournament yet!'**
  String xHasNotCreatedTournaments(String param);

  /// No description provided for @xHasNotPlayedTournaments.
  ///
  /// In en, this message translates to:
  /// **'{param} hasn\'t played in any tournament yet!'**
  String xHasNotPlayedTournaments(String param);

  /// No description provided for @xHasNotJoinedTournaments.
  ///
  /// In en, this message translates to:
  /// **'{param} hasn\'t joined any tournament yet!'**
  String xHasNotJoinedTournaments(String param);

  /// No description provided for @xUpcomingTournaments.
  ///
  /// In en, this message translates to:
  /// **'{param} upcoming tournaments'**
  String xUpcomingTournaments(String param);

  /// No description provided for @gameWithXIsOver.
  ///
  /// In en, this message translates to:
  /// **'Your game with {param} is over.'**
  String gameWithXIsOver(String param);

  /// No description provided for @xPlayedAMove.
  ///
  /// In en, this message translates to:
  /// **'{param} played a move'**
  String xPlayedAMove(String param);

  /// No description provided for @takebackOffer.
  ///
  /// In en, this message translates to:
  /// **'Takeback offer'**
  String get takebackOffer;

  /// No description provided for @xProposesTakeback.
  ///
  /// In en, this message translates to:
  /// **'{param} proposes a takeback'**
  String xProposesTakeback(String param);

  /// No description provided for @drawOffer.
  ///
  /// In en, this message translates to:
  /// **'Draw offer'**
  String get drawOffer;

  /// No description provided for @aboutToLoseOnTimeAgainstX.
  ///
  /// In en, this message translates to:
  /// **'You are about to lose on time against {param}'**
  String aboutToLoseOnTimeAgainstX(String param);

  /// No description provided for @xChallengesYou.
  ///
  /// In en, this message translates to:
  /// **'{param} challenges you!'**
  String xChallengesYou(String param);

  /// No description provided for @xAcceptsYourChallenge.
  ///
  /// In en, this message translates to:
  /// **'{param} accepts your challenge!'**
  String xAcceptsYourChallenge(String param);

  /// No description provided for @navigateMoveTree.
  ///
  /// In en, this message translates to:
  /// **'Navigate the move tree'**
  String get navigateMoveTree;

  /// No description provided for @analysisOptions.
  ///
  /// In en, this message translates to:
  /// **'Analysis options'**
  String get analysisOptions;

  /// No description provided for @toggleLocalAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Toggle local computer analysis'**
  String get toggleLocalAnalysis;

  /// No description provided for @toggleAllAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Toggle all computer analysis'**
  String get toggleAllAnalysis;

  /// No description provided for @computerArrows.
  ///
  /// In en, this message translates to:
  /// **'Computer arrows'**
  String get computerArrows;

  /// No description provided for @playComputerBestMove.
  ///
  /// In en, this message translates to:
  /// **'Play computer best move'**
  String get playComputerBestMove;

  /// No description provided for @focusChat.
  ///
  /// In en, this message translates to:
  /// **'Focus chat'**
  String get focusChat;

  /// No description provided for @showHelpDialog.
  ///
  /// In en, this message translates to:
  /// **'Show this help dialog'**
  String get showHelpDialog;

  /// No description provided for @studyActions.
  ///
  /// In en, this message translates to:
  /// **'Study actions'**
  String get studyActions;

  /// No description provided for @mouseTricks.
  ///
  /// In en, this message translates to:
  /// **'Mouse tricks'**
  String get mouseTricks;

  /// No description provided for @cannotImportNotationX.
  ///
  /// In en, this message translates to:
  /// **'Cannot import notation - {param}'**
  String cannotImportNotationX(String param);

  /// No description provided for @failedToSavePremoves.
  ///
  /// In en, this message translates to:
  /// **'Failed to save conditional premoves. Reload the page to check the saved ones.'**
  String get failedToSavePremoves;

  /// No description provided for @moveAnnotation.
  ///
  /// In en, this message translates to:
  /// **'Move annotation'**
  String get moveAnnotation;

  /// No description provided for @noEngineSupported.
  ///
  /// In en, this message translates to:
  /// **'No engine supported'**
  String get noEngineSupported;

  /// No description provided for @cannotAnalysePosition.
  ///
  /// In en, this message translates to:
  /// **'Cannot analyse this position'**
  String get cannotAnalysePosition;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloud;

  /// No description provided for @fileSizeLimitX.
  ///
  /// In en, this message translates to:
  /// **'File size must not exceed {param}MB.'**
  String fileSizeLimitX(String param);

  /// No description provided for @onlyJpgAndPng.
  ///
  /// In en, this message translates to:
  /// **'Only JPG and PNG images are allowed.'**
  String get onlyJpgAndPng;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Please try again.'**
  String get uploadFailed;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @uploadHintX.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG; Max {param}MB'**
  String uploadHintX(String param);

  /// No description provided for @uploadCoverImage.
  ///
  /// In en, this message translates to:
  /// **'Upload cover image'**
  String get uploadCoverImage;

  /// No description provided for @coverImagePreview.
  ///
  /// In en, this message translates to:
  /// **'Cover image preview'**
  String get coverImagePreview;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @unknownCommandX.
  ///
  /// In en, this message translates to:
  /// **'Unknown command: \"{param}\". Type /help for the list of commands'**
  String unknownCommandX(String param);

  /// No description provided for @cliCommands.
  ///
  /// In en, this message translates to:
  /// **'Commands'**
  String get cliCommands;

  /// No description provided for @globalHotkeys.
  ///
  /// In en, this message translates to:
  /// **'Global hotkeys'**
  String get globalHotkeys;

  /// No description provided for @watchSomeonePlay.
  ///
  /// In en, this message translates to:
  /// **'Watch someone play'**
  String get watchSomeonePlay;

  /// No description provided for @challengeSomeone.
  ///
  /// In en, this message translates to:
  /// **'Challenge someone to play'**
  String get challengeSomeone;

  /// No description provided for @changeBackgroundTheme.
  ///
  /// In en, this message translates to:
  /// **'Change the background theme'**
  String get changeBackgroundTheme;

  /// No description provided for @watchSomeoneStream.
  ///
  /// In en, this message translates to:
  /// **'Watch someone stream'**
  String get watchSomeoneStream;

  /// No description provided for @searchForUser.
  ///
  /// In en, this message translates to:
  /// **'Search for a user'**
  String get searchForUser;

  /// No description provided for @typeACommand.
  ///
  /// In en, this message translates to:
  /// **'Type a command'**
  String get typeACommand;

  /// No description provided for @focusChatInput.
  ///
  /// In en, this message translates to:
  /// **'Focus the chat input'**
  String get focusChatInput;

  /// No description provided for @closeModals.
  ///
  /// In en, this message translates to:
  /// **'Close modals like this one'**
  String get closeModals;

  /// No description provided for @clickToExpand.
  ///
  /// In en, this message translates to:
  /// **'Click to expand'**
  String get clickToExpand;

  /// No description provided for @blocking.
  ///
  /// In en, this message translates to:
  /// **'Blocking...'**
  String get blocking;

  /// No description provided for @failedToBlock.
  ///
  /// In en, this message translates to:
  /// **'Failed to block'**
  String get failedToBlock;

  /// No description provided for @failedToSavePreference.
  ///
  /// In en, this message translates to:
  /// **'Failed to save preference'**
  String get failedToSavePreference;

  /// No description provided for @failedToLoadPage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the page. Please try again.'**
  String get failedToLoadPage;

  /// No description provided for @fontColor.
  ///
  /// In en, this message translates to:
  /// **'Font:'**
  String get fontColor;

  /// No description provided for @colorNumberX.
  ///
  /// In en, this message translates to:
  /// **'Color #{param}:'**
  String colorNumberX(String param);

  /// No description provided for @notSupportedByBrowser.
  ///
  /// In en, this message translates to:
  /// **'Your browser does not support this'**
  String get notSupportedByBrowser;

  /// No description provided for @helpTranslateLishogi.
  ///
  /// In en, this message translates to:
  /// **'Help translate Lishogi'**
  String get helpTranslateLishogi;

  /// No description provided for @keyboardX.
  ///
  /// In en, this message translates to:
  /// **'Keyboard: {param}'**
  String keyboardX(String param);

  /// No description provided for @imageUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Use https:// or // and fewer than 350 bytes.'**
  String get imageUrlHint;

  /// No description provided for @currentTournamentRank.
  ///
  /// In en, this message translates to:
  /// **'Current tournament rank'**
  String get currentTournamentRank;

  /// No description provided for @voiceChatRequiresMediaDevices.
  ///
  /// In en, this message translates to:
  /// **'Voice chat requires navigator.mediaDevices'**
  String get voiceChatRequiresMediaDevices;

  /// No description provided for @voiceChatOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get voiceChatOff;

  /// No description provided for @voiceChatConnecting.
  ///
  /// In en, this message translates to:
  /// **'connecting'**
  String get voiceChatConnecting;

  /// No description provided for @voiceChatOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get voiceChatOn;

  /// No description provided for @voiceChatFailed.
  ///
  /// In en, this message translates to:
  /// **'failed'**
  String get voiceChatFailed;

  /// No description provided for @searchTournamentPlayers.
  ///
  /// In en, this message translates to:
  /// **'Search tournament players'**
  String get searchTournamentPlayers;

  /// No description provided for @tournamentIsStarting.
  ///
  /// In en, this message translates to:
  /// **'The tournament is starting!'**
  String get tournamentIsStarting;

  /// No description provided for @cannotChallengeX.
  ///
  /// In en, this message translates to:
  /// **'Cannot challenge player - {param}'**
  String cannotChallengeX(String param);

  /// No description provided for @tourFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get tourFull;

  /// No description provided for @waitingToRejoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be able to re-join the tournament'**
  String get waitingToRejoin;

  /// No description provided for @openJoining.
  ///
  /// In en, this message translates to:
  /// **'Open joining'**
  String get openJoining;

  /// No description provided for @closeJoining.
  ///
  /// In en, this message translates to:
  /// **'Close joining'**
  String get closeJoining;

  /// No description provided for @topGames.
  ///
  /// In en, this message translates to:
  /// **'Top games'**
  String get topGames;

  /// No description provided for @maxGamesReachedX.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of games reached: {param}'**
  String maxGamesReachedX(String param);

  /// No description provided for @currentPerfRating.
  ///
  /// In en, this message translates to:
  /// **'Current {param1} rating: {param2}.'**
  String currentPerfRating(String param1, String param2);

  /// No description provided for @initialPosition.
  ///
  /// In en, this message translates to:
  /// **'Initial position'**
  String get initialPosition;

  /// No description provided for @tourNotInProgress.
  ///
  /// In en, this message translates to:
  /// **'The tournament is not in progress'**
  String get tourNotInProgress;

  /// No description provided for @arrangementHasGame.
  ///
  /// In en, this message translates to:
  /// **'This pairing already has a game'**
  String get arrangementHasGame;

  /// No description provided for @arrangementPlayerLeft.
  ///
  /// In en, this message translates to:
  /// **'One of the players has left the tournament'**
  String get arrangementPlayerLeft;

  /// No description provided for @failedToCreateChallenge.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the challenge'**
  String get failedToCreateChallenge;

  /// No description provided for @opponentLeftCounter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your opponent left the game. You can claim victory in {count} second.} other{Your opponent left the game. You can claim victory in {count} seconds.}}'**
  String opponentLeftCounter(int count);

  /// No description provided for @nbMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} move} other{{count} moves}}'**
  String nbMoves(int count);

  /// No description provided for @nbPlayers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} player} other{{count} players}}'**
  String nbPlayers(int count);

  /// No description provided for @nbGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} game} other{{count} games}}'**
  String nbGames(int count);

  /// No description provided for @nbBookmarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} bookmark} other{{count} bookmarks}}'**
  String nbBookmarks(int count);

  /// No description provided for @nbDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day} other{{count} days}}'**
  String nbDays(int count);

  /// No description provided for @nbHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour} other{{count} hours}}'**
  String nbHours(int count);

  /// No description provided for @rankIsUpdatedEveryNbMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rank is updated every minute} other{Rank is updated every {count} minutes}}'**
  String rankIsUpdatedEveryNbMinutes(int count);

  /// No description provided for @nbPuzzles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} puzzle} other{{count} puzzles}}'**
  String nbPuzzles(int count);

  /// No description provided for @nbGamesWithYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} game with you} other{{count} games with you}}'**
  String nbGamesWithYou(int count);

  /// No description provided for @xGetsNbMoreSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{param1} gets {count} more second} other{{param1} gets {count} more seconds}}'**
  String xGetsNbMoreSeconds(int count, String param1);

  /// No description provided for @nbRated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} rated} other{{count} rated}}'**
  String nbRated(int count);

  /// No description provided for @nbWins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} win} other{{count} wins}}'**
  String nbWins(int count);

  /// No description provided for @nbLosses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} loss} other{{count} losses}}'**
  String nbLosses(int count);

  /// No description provided for @nbDraws.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} draw} other{{count} draws}}'**
  String nbDraws(int count);

  /// No description provided for @nbPlaying.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} playing} other{{count} playing}}'**
  String nbPlaying(int count);

  /// No description provided for @nbAdjourned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} adjourned} other{{count} adjourned}}'**
  String nbAdjourned(int count);

  /// No description provided for @giveNbSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Give {count} second} other{Give {count} seconds}}'**
  String giveNbSeconds(int count);

  /// No description provided for @nbTournamentPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} tournament point} other{{count} tournament points}}'**
  String nbTournamentPoints(int count);

  /// No description provided for @nbStudies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} study} other{{count} studies}}'**
  String nbStudies(int count);

  /// No description provided for @moreThanNbRatedGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{≥ {count} rated game} other{≥ {count} rated games}}'**
  String moreThanNbRatedGames(int count);

  /// No description provided for @moreThanNbPerfRatedGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{≥ {count} {param2} rated game} other{≥ {count} {param2} rated games}}'**
  String moreThanNbPerfRatedGames(int count, String param2);

  /// No description provided for @needNbMorePerfGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You need to play {count} more {param2} rated game} other{You need to play {count} more {param2} rated games}}'**
  String needNbMorePerfGames(int count, String param2);

  /// No description provided for @nbImportedGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} imported game} other{{count} imported games}}'**
  String nbImportedGames(int count);

  /// No description provided for @nbFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} follower} other{{count} followers}}'**
  String nbFollowers(int count);

  /// No description provided for @nbFollowing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} following} other{{count} following}}'**
  String nbFollowing(int count);

  /// No description provided for @playedXTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played {count} time} other{Played {count} times}}'**
  String playedXTimes(int count);

  /// No description provided for @nbGamesInPlay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} game in play} other{{count} games in play}}'**
  String nbGamesInPlay(int count);

  /// No description provided for @maximumNbCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Maximum: {count} character.} other{Maximum: {count} characters.}}'**
  String maximumNbCharacters(int count);

  /// No description provided for @blocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} block} other{{count} blocks}}'**
  String blocks(int count);

  /// No description provided for @nbForumPosts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} forum post} other{{count} forum posts}}'**
  String nbForumPosts(int count);

  /// No description provided for @nbPerfTypePlayersThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} {param2} player this month.} other{{count} {param2} players this month.}}'**
  String nbPerfTypePlayersThisMonth(int count, String param2);

  /// No description provided for @availableInNbLanguages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Available in {count} language!} other{Available in {count} languages!}}'**
  String availableInNbLanguages(int count);

  /// No description provided for @nbSecondsToPlayTheFirstMove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} second to play the first move} other{{count} seconds to play the first move}}'**
  String nbSecondsToPlayTheFirstMove(int count);

  /// No description provided for @nbSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} second} other{{count} seconds}}'**
  String nbSeconds(int count);

  /// No description provided for @nbMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute} other{{count} minutes}}'**
  String nbMinutes(int count);

  /// No description provided for @andSaveNbPremoveLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and save {count} premove line} other{and save {count} premove lines}}'**
  String andSaveNbPremoveLines(int count);

  /// No description provided for @nbCandidatePlayers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} candidate player} other{{count} candidate players}}'**
  String nbCandidatePlayers(int count);

  /// No description provided for @nbAcceptedPlayers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} accepted player} other{{count} accepted players}}'**
  String nbAcceptedPlayers(int count);

  /// No description provided for @nbOngoingGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} ongoing game} other{{count} ongoing games}}'**
  String nbOngoingGames(int count);

  /// No description provided for @ratingOverNbGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} rating over {param2} game} other{{count} rating over {param2} games}}'**
  String ratingOverNbGames(int count, String param2);

  /// No description provided for @bannedForXMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Banned from playing for {count} minute. Reason: Too many aborts, unplayed games, or rage quits.} other{Banned from playing for {count} minutes. Reason: Too many aborts, unplayed games, or rage quits.}}'**
  String bannedForXMinutes(int count);

  /// No description provided for @xAndNbOthers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} and {param2} other} other{{count} and {param2} others}}'**
  String xAndNbOthers(int count, String param2);

  /// No description provided for @userDescription.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} played {param2} game since {param3}.} other{{count} played {param2} games since {param3}.}}'**
  String userDescription(int count, String param2, String param3);

  /// No description provided for @nbComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} comment} other{{count} comments}}'**
  String nbComments(int count);

  /// No description provided for @stormMoveToStart.
  ///
  /// In en, this message translates to:
  /// **'Move to start'**
  String get stormMoveToStart;

  /// No description provided for @stormPuzzlesSolved.
  ///
  /// In en, this message translates to:
  /// **'puzzles solved'**
  String get stormPuzzlesSolved;

  /// No description provided for @stormNewDailyHighscore.
  ///
  /// In en, this message translates to:
  /// **'New daily highscore!'**
  String get stormNewDailyHighscore;

  /// No description provided for @stormNewWeeklyHighscore.
  ///
  /// In en, this message translates to:
  /// **'New weekly highscore!'**
  String get stormNewWeeklyHighscore;

  /// No description provided for @stormNewMonthlyHighscore.
  ///
  /// In en, this message translates to:
  /// **'New monthly highscore!'**
  String get stormNewMonthlyHighscore;

  /// No description provided for @stormNewAllTimeHighscore.
  ///
  /// In en, this message translates to:
  /// **'New all-time highscore!'**
  String get stormNewAllTimeHighscore;

  /// No description provided for @stormPreviousHighscoreWasX.
  ///
  /// In en, this message translates to:
  /// **'Previous highscore was {param}'**
  String stormPreviousHighscoreWasX(String param);

  /// No description provided for @stormPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get stormPlayAgain;

  /// No description provided for @stormHighscoreX.
  ///
  /// In en, this message translates to:
  /// **'Highscore: {param}'**
  String stormHighscoreX(String param);

  /// No description provided for @stormScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get stormScore;

  /// No description provided for @stormMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get stormMoves;

  /// No description provided for @stormAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get stormAccuracy;

  /// No description provided for @stormCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo'**
  String get stormCombo;

  /// No description provided for @stormTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get stormTime;

  /// No description provided for @stormTimePerMove.
  ///
  /// In en, this message translates to:
  /// **'Time per move'**
  String get stormTimePerMove;

  /// No description provided for @stormHighestSolved.
  ///
  /// In en, this message translates to:
  /// **'Highest solved'**
  String get stormHighestSolved;

  /// No description provided for @stormPuzzlesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Puzzles played'**
  String get stormPuzzlesPlayed;

  /// No description provided for @stormNewRun.
  ///
  /// In en, this message translates to:
  /// **'New run (hotkey: Space)'**
  String get stormNewRun;

  /// No description provided for @stormEndRun.
  ///
  /// In en, this message translates to:
  /// **'End run (hotkey: Enter)'**
  String get stormEndRun;

  /// No description provided for @stormHighscores.
  ///
  /// In en, this message translates to:
  /// **'Highscores'**
  String get stormHighscores;

  /// No description provided for @stormViewBestRuns.
  ///
  /// In en, this message translates to:
  /// **'View best runs'**
  String get stormViewBestRuns;

  /// No description provided for @stormBestRunOfDay.
  ///
  /// In en, this message translates to:
  /// **'Best run of day'**
  String get stormBestRunOfDay;

  /// No description provided for @stormRuns.
  ///
  /// In en, this message translates to:
  /// **'Runs'**
  String get stormRuns;

  /// No description provided for @stormNoPuzzlesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No puzzles are available right now.'**
  String get stormNoPuzzlesAvailable;

  /// No description provided for @stormAllTime.
  ///
  /// In en, this message translates to:
  /// **'All-time'**
  String get stormAllTime;

  /// No description provided for @stormFailedPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Failed puzzles'**
  String get stormFailedPuzzles;

  /// No description provided for @stormSlowPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Slow puzzles'**
  String get stormSlowPuzzles;

  /// No description provided for @stormThisRunHasExpired.
  ///
  /// In en, this message translates to:
  /// **'This run has expired!'**
  String get stormThisRunHasExpired;

  /// No description provided for @stormThisRunWasOpenedInAnotherTab.
  ///
  /// In en, this message translates to:
  /// **'This run was opened in another tab!'**
  String get stormThisRunWasOpenedInAnotherTab;

  /// No description provided for @stormRunFromAnotherTabSaved.
  ///
  /// In en, this message translates to:
  /// **'A run from another tab was saved, so this run would not count.'**
  String get stormRunFromAnotherTabSaved;

  /// No description provided for @stormClickToReload.
  ///
  /// In en, this message translates to:
  /// **'Click to reload'**
  String get stormClickToReload;

  /// No description provided for @stormRunNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This run was not saved.'**
  String get stormRunNotSaved;

  /// No description provided for @stormRunNotSavedNotVerified.
  ///
  /// In en, this message translates to:
  /// **'This run was not saved: it ended before it could be verified.'**
  String get stormRunNotSavedNotVerified;

  /// No description provided for @stormRunMayNotBeSaved.
  ///
  /// In en, this message translates to:
  /// **'This run may not be saved: the request to the server failed. Check your connection.'**
  String get stormRunMayNotBeSaved;

  /// No description provided for @stormXRuns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 run} other{{count} runs}}'**
  String stormXRuns(int count);

  /// No description provided for @stormPlayedNbRunsOfPuzzleStorm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Played one run of {param2}} other{Played {count} runs of {param2}}}'**
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2);

  /// No description provided for @streamerLishogiStreamers.
  ///
  /// In en, this message translates to:
  /// **'Lishogi streamers'**
  String get streamerLishogiStreamers;

  /// No description provided for @studyPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get studyPrivate;

  /// No description provided for @studyMyStudies.
  ///
  /// In en, this message translates to:
  /// **'My studies'**
  String get studyMyStudies;

  /// No description provided for @studyStudiesIContributeTo.
  ///
  /// In en, this message translates to:
  /// **'Studies I contribute to'**
  String get studyStudiesIContributeTo;

  /// No description provided for @studyMyPublicStudies.
  ///
  /// In en, this message translates to:
  /// **'My public studies'**
  String get studyMyPublicStudies;

  /// No description provided for @studyMyPrivateStudies.
  ///
  /// In en, this message translates to:
  /// **'My private studies'**
  String get studyMyPrivateStudies;

  /// No description provided for @studyMyFavoriteStudies.
  ///
  /// In en, this message translates to:
  /// **'My favourite studies'**
  String get studyMyFavoriteStudies;

  /// No description provided for @studyAllStudies.
  ///
  /// In en, this message translates to:
  /// **'All studies'**
  String get studyAllStudies;

  /// No description provided for @studyStudiesCreatedByX.
  ///
  /// In en, this message translates to:
  /// **'Studies created by {param}'**
  String studyStudiesCreatedByX(String param);

  /// No description provided for @studyStudyByX.
  ///
  /// In en, this message translates to:
  /// **'A shogi study by {param}'**
  String studyStudyByX(String param);

  /// No description provided for @studyNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet.'**
  String get studyNoneYet;

  /// No description provided for @studyHot.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get studyHot;

  /// No description provided for @studyDateAddedNewest.
  ///
  /// In en, this message translates to:
  /// **'Date added (newest)'**
  String get studyDateAddedNewest;

  /// No description provided for @studyDateAddedOldest.
  ///
  /// In en, this message translates to:
  /// **'Date added (oldest)'**
  String get studyDateAddedOldest;

  /// No description provided for @studyRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get studyRecentlyUpdated;

  /// No description provided for @studyMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get studyMostPopular;

  /// No description provided for @studyAddNewChapter.
  ///
  /// In en, this message translates to:
  /// **'Add a new chapter'**
  String get studyAddNewChapter;

  /// No description provided for @studyAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get studyAddMembers;

  /// No description provided for @studyInviteToTheStudy.
  ///
  /// In en, this message translates to:
  /// **'Invite to the study'**
  String get studyInviteToTheStudy;

  /// No description provided for @studyPleaseOnlyInvitePeopleYouKnow.
  ///
  /// In en, this message translates to:
  /// **'Please only invite people you know, and who actively want to join this study.'**
  String get studyPleaseOnlyInvitePeopleYouKnow;

  /// No description provided for @studySearchByUsername.
  ///
  /// In en, this message translates to:
  /// **'Search by username'**
  String get studySearchByUsername;

  /// No description provided for @studySpectator.
  ///
  /// In en, this message translates to:
  /// **'Spectator'**
  String get studySpectator;

  /// No description provided for @studyContributor.
  ///
  /// In en, this message translates to:
  /// **'Contributor'**
  String get studyContributor;

  /// No description provided for @studyKick.
  ///
  /// In en, this message translates to:
  /// **'Kick'**
  String get studyKick;

  /// No description provided for @studyLeaveTheStudy.
  ///
  /// In en, this message translates to:
  /// **'Leave the study'**
  String get studyLeaveTheStudy;

  /// No description provided for @studyYouAreNowAContributor.
  ///
  /// In en, this message translates to:
  /// **'You are now a contributor'**
  String get studyYouAreNowAContributor;

  /// No description provided for @studyYouAreNowASpectator.
  ///
  /// In en, this message translates to:
  /// **'You are now a spectator'**
  String get studyYouAreNowASpectator;

  /// No description provided for @studyTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get studyTags;

  /// No description provided for @studyLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get studyLike;

  /// No description provided for @studyNewTag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get studyNewTag;

  /// No description provided for @studyCommentThisPosition.
  ///
  /// In en, this message translates to:
  /// **'Comment on this position'**
  String get studyCommentThisPosition;

  /// No description provided for @studyCommentThisMove.
  ///
  /// In en, this message translates to:
  /// **'Comment on this move'**
  String get studyCommentThisMove;

  /// No description provided for @studyAnnotateWithGlyphs.
  ///
  /// In en, this message translates to:
  /// **'Annotate with glyphs'**
  String get studyAnnotateWithGlyphs;

  /// No description provided for @studyTheChapterIsTooShortToBeAnalysed.
  ///
  /// In en, this message translates to:
  /// **'The chapter is too short to be analysed.'**
  String get studyTheChapterIsTooShortToBeAnalysed;

  /// No description provided for @studyOnlyContributorsCanRequestAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Only the study contributors can request a computer analysis.'**
  String get studyOnlyContributorsCanRequestAnalysis;

  /// No description provided for @studyGetAFullComputerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Get a full server-side computer analysis of the mainline.'**
  String get studyGetAFullComputerAnalysis;

  /// No description provided for @studyMakeSureTheChapterIsComplete.
  ///
  /// In en, this message translates to:
  /// **'Make sure the chapter is complete. You can only request analysis once.'**
  String get studyMakeSureTheChapterIsComplete;

  /// No description provided for @studyAnalysisRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.'**
  String get studyAnalysisRequestDeclined;

  /// No description provided for @studyAllSyncMembersRemainOnTheSamePosition.
  ///
  /// In en, this message translates to:
  /// **'All SYNC members remain on the same position'**
  String get studyAllSyncMembersRemainOnTheSamePosition;

  /// No description provided for @studyShareChanges.
  ///
  /// In en, this message translates to:
  /// **'Share changes with spectators and save them on the server'**
  String get studyShareChanges;

  /// No description provided for @studyFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get studyFirst;

  /// No description provided for @studyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get studyPrevious;

  /// No description provided for @studyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get studyNext;

  /// No description provided for @studyLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get studyLast;

  /// No description provided for @studyShareAndExport.
  ///
  /// In en, this message translates to:
  /// **'Share & export'**
  String get studyShareAndExport;

  /// No description provided for @studyCloneStudy.
  ///
  /// In en, this message translates to:
  /// **'Clone'**
  String get studyCloneStudy;

  /// No description provided for @studyChapterKif.
  ///
  /// In en, this message translates to:
  /// **'Chapter KIF'**
  String get studyChapterKif;

  /// No description provided for @studyChapterCsa.
  ///
  /// In en, this message translates to:
  /// **'Chapter CSA'**
  String get studyChapterCsa;

  /// No description provided for @studyStudyUrl.
  ///
  /// In en, this message translates to:
  /// **'Study URL'**
  String get studyStudyUrl;

  /// No description provided for @studyCurrentChapterUrl.
  ///
  /// In en, this message translates to:
  /// **'Current chapter URL'**
  String get studyCurrentChapterUrl;

  /// No description provided for @studyCurrentGameUrl.
  ///
  /// In en, this message translates to:
  /// **'Current game URL'**
  String get studyCurrentGameUrl;

  /// No description provided for @studyYouCanPasteThisInTheForumToEmbed.
  ///
  /// In en, this message translates to:
  /// **'You can paste this in the forum to embed'**
  String get studyYouCanPasteThisInTheForumToEmbed;

  /// No description provided for @studyStartAtInitialPosition.
  ///
  /// In en, this message translates to:
  /// **'Start at initial position'**
  String get studyStartAtInitialPosition;

  /// No description provided for @studyStartAtX.
  ///
  /// In en, this message translates to:
  /// **'Start at {param}'**
  String studyStartAtX(String param);

  /// No description provided for @studyEmbedInYourWebsite.
  ///
  /// In en, this message translates to:
  /// **'Embed in your website or blog'**
  String get studyEmbedInYourWebsite;

  /// No description provided for @studyReadMoreAboutEmbedding.
  ///
  /// In en, this message translates to:
  /// **'Read more about embedding'**
  String get studyReadMoreAboutEmbedding;

  /// No description provided for @studyOnlyPublicStudiesCanBeEmbedded.
  ///
  /// In en, this message translates to:
  /// **'Only public studies can be embedded!'**
  String get studyOnlyPublicStudiesCanBeEmbedded;

  /// No description provided for @studyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get studyOpen;

  /// No description provided for @studyStudyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Study not found'**
  String get studyStudyNotFound;

  /// No description provided for @studyEditChapter.
  ///
  /// In en, this message translates to:
  /// **'Edit chapter'**
  String get studyEditChapter;

  /// No description provided for @studyNewChapter.
  ///
  /// In en, this message translates to:
  /// **'New chapter'**
  String get studyNewChapter;

  /// No description provided for @studyOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get studyOrientation;

  /// No description provided for @studyAnalysisMode.
  ///
  /// In en, this message translates to:
  /// **'Analysis mode'**
  String get studyAnalysisMode;

  /// No description provided for @studyPinnedChapterComment.
  ///
  /// In en, this message translates to:
  /// **'Pinned chapter comment'**
  String get studyPinnedChapterComment;

  /// No description provided for @studySaveChapter.
  ///
  /// In en, this message translates to:
  /// **'Save chapter'**
  String get studySaveChapter;

  /// No description provided for @studyClearAnnotations.
  ///
  /// In en, this message translates to:
  /// **'Clear annotations'**
  String get studyClearAnnotations;

  /// No description provided for @studyDeleteChapter.
  ///
  /// In en, this message translates to:
  /// **'Delete chapter'**
  String get studyDeleteChapter;

  /// No description provided for @studyDeleteThisChapter.
  ///
  /// In en, this message translates to:
  /// **'Delete this chapter? There is no going back!'**
  String get studyDeleteThisChapter;

  /// No description provided for @studyClearAllCommentsInThisChapter.
  ///
  /// In en, this message translates to:
  /// **'Clear all comments, glyphs and drawn shapes in this chapter?'**
  String get studyClearAllCommentsInThisChapter;

  /// No description provided for @studyRightUnderTheBoard.
  ///
  /// In en, this message translates to:
  /// **'Right under the board'**
  String get studyRightUnderTheBoard;

  /// No description provided for @studyNoPinnedComment.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get studyNoPinnedComment;

  /// No description provided for @studyNormalAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Normal analysis'**
  String get studyNormalAnalysis;

  /// No description provided for @studyHideNextMoves.
  ///
  /// In en, this message translates to:
  /// **'Hide next moves'**
  String get studyHideNextMoves;

  /// No description provided for @studyInteractiveLesson.
  ///
  /// In en, this message translates to:
  /// **'Interactive lesson'**
  String get studyInteractiveLesson;

  /// No description provided for @studyChapterX.
  ///
  /// In en, this message translates to:
  /// **'Chapter {param}'**
  String studyChapterX(String param);

  /// No description provided for @studyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get studyEmpty;

  /// No description provided for @studyStartFromInitialPosition.
  ///
  /// In en, this message translates to:
  /// **'Start from initial position'**
  String get studyStartFromInitialPosition;

  /// No description provided for @studyEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get studyEditor;

  /// No description provided for @studyStartFromCustomPosition.
  ///
  /// In en, this message translates to:
  /// **'Start from custom position'**
  String get studyStartFromCustomPosition;

  /// No description provided for @studyLoadAGameByUrl.
  ///
  /// In en, this message translates to:
  /// **'Load games by URLs'**
  String get studyLoadAGameByUrl;

  /// No description provided for @studyLoadAPositionFromSfen.
  ///
  /// In en, this message translates to:
  /// **'Load a position from SFEN'**
  String get studyLoadAPositionFromSfen;

  /// No description provided for @studyAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get studyAutomatic;

  /// No description provided for @studyUrlOfTheGame.
  ///
  /// In en, this message translates to:
  /// **'URL of the games, one per line'**
  String get studyUrlOfTheGame;

  /// No description provided for @studyLoadAGameFromX.
  ///
  /// In en, this message translates to:
  /// **'Load games from {param1}'**
  String studyLoadAGameFromX(String param1);

  /// No description provided for @studyCreateChapter.
  ///
  /// In en, this message translates to:
  /// **'Create chapter'**
  String get studyCreateChapter;

  /// No description provided for @studyCreateStudy.
  ///
  /// In en, this message translates to:
  /// **'Create study'**
  String get studyCreateStudy;

  /// No description provided for @studyEditStudy.
  ///
  /// In en, this message translates to:
  /// **'Edit study'**
  String get studyEditStudy;

  /// No description provided for @studyVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get studyVisibility;

  /// No description provided for @studyPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get studyPublic;

  /// No description provided for @studyUnlisted.
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get studyUnlisted;

  /// No description provided for @studyInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get studyInviteOnly;

  /// No description provided for @studyAllowCloning.
  ///
  /// In en, this message translates to:
  /// **'Allow cloning'**
  String get studyAllowCloning;

  /// No description provided for @studyNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get studyNobody;

  /// No description provided for @studyOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get studyOnlyMe;

  /// No description provided for @studyContributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get studyContributors;

  /// No description provided for @studyMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get studyMembers;

  /// No description provided for @studyEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get studyEveryone;

  /// No description provided for @studyEnableSync.
  ///
  /// In en, this message translates to:
  /// **'Enable sync'**
  String get studyEnableSync;

  /// No description provided for @studyYesKeepEveryoneOnTheSamePosition.
  ///
  /// In en, this message translates to:
  /// **'Yes: keep everyone on the same position'**
  String get studyYesKeepEveryoneOnTheSamePosition;

  /// No description provided for @studyNoLetPeopleBrowseFreely.
  ///
  /// In en, this message translates to:
  /// **'No: let people browse freely'**
  String get studyNoLetPeopleBrowseFreely;

  /// No description provided for @studyStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get studyStart;

  /// No description provided for @studyClearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get studyClearChat;

  /// No description provided for @studyDeleteTheStudyChatHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete the study chat history? There is no going back!'**
  String get studyDeleteTheStudyChatHistory;

  /// No description provided for @studyDeleteStudy.
  ///
  /// In en, this message translates to:
  /// **'Delete study'**
  String get studyDeleteStudy;

  /// No description provided for @studyDeleteTheEntireStudy.
  ///
  /// In en, this message translates to:
  /// **'Delete the entire study? There is no going back!'**
  String get studyDeleteTheEntireStudy;

  /// No description provided for @studyWhereDoYouWantToStudyThat.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to study that?'**
  String get studyWhereDoYouWantToStudyThat;

  /// No description provided for @studyStudyTopics.
  ///
  /// In en, this message translates to:
  /// **'Study topics'**
  String get studyStudyTopics;

  /// No description provided for @studyTopicsDescription.
  ///
  /// In en, this message translates to:
  /// **'Topics to organize your studies with'**
  String get studyTopicsDescription;

  /// No description provided for @studyMyTopics.
  ///
  /// In en, this message translates to:
  /// **'My topics'**
  String get studyMyTopics;

  /// No description provided for @studyPopularTopics.
  ///
  /// In en, this message translates to:
  /// **'Popular topics'**
  String get studyPopularTopics;

  /// No description provided for @studyManageTopics.
  ///
  /// In en, this message translates to:
  /// **'Manage topics'**
  String get studyManageTopics;

  /// No description provided for @studyStartTag.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get studyStartTag;

  /// No description provided for @studyEndTag.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get studyEndTag;

  /// No description provided for @studySiteTag.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get studySiteTag;

  /// No description provided for @studyEventTag.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get studyEventTag;

  /// No description provided for @studyTimeControlTag.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get studyTimeControlTag;

  /// No description provided for @studyXTeamTag.
  ///
  /// In en, this message translates to:
  /// **'{param} team'**
  String studyXTeamTag(String param);

  /// No description provided for @studyOpeningTag.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get studyOpeningTag;

  /// No description provided for @studyProblemNameTag.
  ///
  /// In en, this message translates to:
  /// **'Problem name'**
  String get studyProblemNameTag;

  /// No description provided for @studyProblemIdTag.
  ///
  /// In en, this message translates to:
  /// **'Problem Id'**
  String get studyProblemIdTag;

  /// No description provided for @studyDateOfPublicationTag.
  ///
  /// In en, this message translates to:
  /// **'Date of publication'**
  String get studyDateOfPublicationTag;

  /// No description provided for @studyComposerTag.
  ///
  /// In en, this message translates to:
  /// **'Composer'**
  String get studyComposerTag;

  /// No description provided for @studyPublicationTag.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get studyPublicationTag;

  /// No description provided for @studyCollectionTag.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get studyCollectionTag;

  /// No description provided for @studyLengthTag.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get studyLengthTag;

  /// No description provided for @studyPrizeTag.
  ///
  /// In en, this message translates to:
  /// **'Prize'**
  String get studyPrizeTag;

  /// No description provided for @studyInitHelp.
  ///
  /// In en, this message translates to:
  /// **'Help the player find the initial move, with a comment.'**
  String get studyInitHelp;

  /// No description provided for @studyIntroGamebook.
  ///
  /// In en, this message translates to:
  /// **'Introduce the gamebook with a comment'**
  String get studyIntroGamebook;

  /// No description provided for @studyPutFirstMove.
  ///
  /// In en, this message translates to:
  /// **'Put the opponent\'s first move on the board.'**
  String get studyPutFirstMove;

  /// No description provided for @studyExplainMove.
  ///
  /// In en, this message translates to:
  /// **'Explain the opponent move, and help the player find the next move, with a comment.'**
  String get studyExplainMove;

  /// No description provided for @studyReflectOnMove.
  ///
  /// In en, this message translates to:
  /// **'You may reflect on the player\'s correct move, with a comment; or leave empty to jump immediately to the next move.'**
  String get studyReflectOnMove;

  /// No description provided for @studyVariationMoves.
  ///
  /// In en, this message translates to:
  /// **'Add variation moves to explain why specific other moves are wrong.'**
  String get studyVariationMoves;

  /// No description provided for @studyExplainWrongMove.
  ///
  /// In en, this message translates to:
  /// **'Explain why this move is wrong in a comment'**
  String get studyExplainWrongMove;

  /// No description provided for @studyOrPromote.
  ///
  /// In en, this message translates to:
  /// **'Or promote it as the mainline if it is the right move.'**
  String get studyOrPromote;

  /// No description provided for @studyOtherMove.
  ///
  /// In en, this message translates to:
  /// **'When any other wrong move is played:'**
  String get studyOtherMove;

  /// No description provided for @studyExplainAllWrong.
  ///
  /// In en, this message translates to:
  /// **'Explain why all other moves are wrong'**
  String get studyExplainAllWrong;

  /// No description provided for @studyHintOnDemand.
  ///
  /// In en, this message translates to:
  /// **'Optional, on-demand hint for the player:'**
  String get studyHintOnDemand;

  /// No description provided for @studyPlayerTip.
  ///
  /// In en, this message translates to:
  /// **'Give the player a tip so they can find the right move'**
  String get studyPlayerTip;

  /// No description provided for @studyPlayQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you play in this position?'**
  String get studyPlayQuestion;

  /// No description provided for @studyInterestingMove.
  ///
  /// In en, this message translates to:
  /// **'Interesting move'**
  String get studyInterestingMove;

  /// No description provided for @studyDubiousMove.
  ///
  /// In en, this message translates to:
  /// **'Dubious move'**
  String get studyDubiousMove;

  /// No description provided for @studyOnlyMove.
  ///
  /// In en, this message translates to:
  /// **'Only move'**
  String get studyOnlyMove;

  /// No description provided for @studyZugzwang.
  ///
  /// In en, this message translates to:
  /// **'Zugzwang'**
  String get studyZugzwang;

  /// No description provided for @studyEqualPosition.
  ///
  /// In en, this message translates to:
  /// **'Equal position'**
  String get studyEqualPosition;

  /// No description provided for @studyUnclearPosition.
  ///
  /// In en, this message translates to:
  /// **'Unclear position'**
  String get studyUnclearPosition;

  /// No description provided for @studyXIsSlightlyBetter.
  ///
  /// In en, this message translates to:
  /// **'{param} is slightly better'**
  String studyXIsSlightlyBetter(String param);

  /// No description provided for @studyXIsBetter.
  ///
  /// In en, this message translates to:
  /// **'{param} is better'**
  String studyXIsBetter(String param);

  /// No description provided for @studyXIsWinning.
  ///
  /// In en, this message translates to:
  /// **'{param} is winning'**
  String studyXIsWinning(String param);

  /// No description provided for @studyNovelty.
  ///
  /// In en, this message translates to:
  /// **'Novelty'**
  String get studyNovelty;

  /// No description provided for @studyDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Development'**
  String get studyDevelopment;

  /// No description provided for @studyInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get studyInitiative;

  /// No description provided for @studyAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get studyAttack;

  /// No description provided for @studyCounterplay.
  ///
  /// In en, this message translates to:
  /// **'Counterplay'**
  String get studyCounterplay;

  /// No description provided for @studyTimeTrouble.
  ///
  /// In en, this message translates to:
  /// **'Time trouble'**
  String get studyTimeTrouble;

  /// No description provided for @studyWithCompensation.
  ///
  /// In en, this message translates to:
  /// **'With compensation'**
  String get studyWithCompensation;

  /// No description provided for @studyWithTheIdea.
  ///
  /// In en, this message translates to:
  /// **'With the idea'**
  String get studyWithTheIdea;

  /// No description provided for @studyXStudy.
  ///
  /// In en, this message translates to:
  /// **'{param}\'s study'**
  String studyXStudy(String param);

  /// No description provided for @studyPrivateStudyNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Sorry! This study is private, you cannot access it.'**
  String get studyPrivateStudyNoAccess;

  /// No description provided for @studyCloneCreatesPrivate.
  ///
  /// In en, this message translates to:
  /// **'This will create a new private study with the same chapters.'**
  String get studyCloneCreatesPrivate;

  /// No description provided for @studyCloneOwner.
  ///
  /// In en, this message translates to:
  /// **'You will be the owner of that new study.'**
  String get studyCloneOwner;

  /// No description provided for @studyCloneSeparate.
  ///
  /// In en, this message translates to:
  /// **'The two studies can be updated separately.'**
  String get studyCloneSeparate;

  /// No description provided for @studyCloneDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting one study will not delete the other study.'**
  String get studyCloneDeleting;

  /// No description provided for @studyCloneTheStudy.
  ///
  /// In en, this message translates to:
  /// **'Clone the study'**
  String get studyCloneTheStudy;

  /// No description provided for @studySelectMoveToComment.
  ///
  /// In en, this message translates to:
  /// **'Select a move to comment'**
  String get studySelectMoveToComment;

  /// No description provided for @studyPressRecToComment.
  ///
  /// In en, this message translates to:
  /// **'Press REC to comment moves'**
  String get studyPressRecToComment;

  /// No description provided for @studyOnlyMembersCanComment.
  ///
  /// In en, this message translates to:
  /// **'Only the study members can comment on moves'**
  String get studyOnlyMembersCanComment;

  /// No description provided for @studyPressRecToAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Press REC to annotate moves'**
  String get studyPressRecToAnnotate;

  /// No description provided for @studySelectMoveToAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Select a move to annotate'**
  String get studySelectMoveToAnnotate;

  /// No description provided for @studyDeletePinnedComment.
  ///
  /// In en, this message translates to:
  /// **'Delete permanent description?'**
  String get studyDeletePinnedComment;

  /// No description provided for @studyAnalysisDisabled.
  ///
  /// In en, this message translates to:
  /// **'You disabled computer analysis.'**
  String get studyAnalysisDisabled;

  /// No description provided for @studyChapterLimitX.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of {param} chapters per study. Please create a new study.'**
  String studyChapterLimitX(String param);

  /// No description provided for @studyDeleteCommentOfX.
  ///
  /// In en, this message translates to:
  /// **'Delete {param}\'s comment?'**
  String studyDeleteCommentOfX(String param);

  /// No description provided for @studyXOnY.
  ///
  /// In en, this message translates to:
  /// **'{param1} on {param2}'**
  String studyXOnY(String param1, String param2);

  /// No description provided for @studyOnlyOwnerCanInvite.
  ///
  /// In en, this message translates to:
  /// **'Only the study owner or study creators can invite'**
  String get studyOnlyOwnerCanInvite;

  /// No description provided for @studyMaxMembersX.
  ///
  /// In en, this message translates to:
  /// **'Max study members reached: {param}'**
  String studyMaxMembersX(String param);

  /// No description provided for @studyNoSuchUser.
  ///
  /// In en, this message translates to:
  /// **'No such user'**
  String get studyNoSuchUser;

  /// No description provided for @studyAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'Already a member'**
  String get studyAlreadyMember;

  /// No description provided for @studyUserDoesNotWantToJoin.
  ///
  /// In en, this message translates to:
  /// **'This user does not want to join'**
  String get studyUserDoesNotWantToJoin;

  /// No description provided for @studyNoStudyInvitations.
  ///
  /// In en, this message translates to:
  /// **'This user doesn\'t accept study invitations'**
  String get studyNoStudyInvitations;

  /// No description provided for @studyOnlyFriendsInvitations.
  ///
  /// In en, this message translates to:
  /// **'This user only accepts study invitations from friends'**
  String get studyOnlyFriendsInvitations;

  /// No description provided for @studyCannotInviteYourself.
  ///
  /// In en, this message translates to:
  /// **'You can\'t invite yourself'**
  String get studyCannotInviteYourself;

  /// No description provided for @studyGameNotFinished.
  ///
  /// In en, this message translates to:
  /// **'The game doesn\'t exist or isn\'t finished yet'**
  String get studyGameNotFinished;

  /// No description provided for @studyGameNotFinishedOrNotPlayer.
  ///
  /// In en, this message translates to:
  /// **'The game doesn\'t exist, isn\'t finished yet or you are not a player in it'**
  String get studyGameNotFinishedOrNotPlayer;

  /// No description provided for @studyNbChapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} Chapter} other{{count} Chapters}}'**
  String studyNbChapters(int count);

  /// No description provided for @teamBattleOfXTeamsYLeaders.
  ///
  /// In en, this message translates to:
  /// **'Battle of {param1} teams and {param2} leaders'**
  String teamBattleOfXTeamsYLeaders(String param1, String param2);

  /// No description provided for @teamPickYourTeam.
  ///
  /// In en, this message translates to:
  /// **'Pick your team'**
  String get teamPickYourTeam;

  /// No description provided for @teamWhichTeam.
  ///
  /// In en, this message translates to:
  /// **'Which team will you represent in this battle?'**
  String get teamWhichTeam;

  /// No description provided for @teamNbMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} member} other{{count} members}}'**
  String teamNbMembers(int count);

  /// No description provided for @tfaTwoFactorAuth.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get tfaTwoFactorAuth;

  /// No description provided for @tfaAuthenticationCode.
  ///
  /// In en, this message translates to:
  /// **'Authentication code'**
  String get tfaAuthenticationCode;

  /// No description provided for @tfaOpenAppToViewCode.
  ///
  /// In en, this message translates to:
  /// **'Open the two-factor authentication app on your device to view your authentication code and verify your identity.'**
  String get tfaOpenAppToViewCode;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['af', 'ar', 'be', 'ca', 'cs', 'da', 'de', 'el', 'en', 'es', 'fa', 'fi', 'fr', 'gl', 'he', 'hi', 'hu', 'id', 'it', 'ja', 'ko', 'lt', 'nb', 'nl', 'pl', 'pt', 'ro', 'ru', 'sr', 'sv', 'th', 'tl', 'tr', 'uk', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en': {
  switch (locale.countryCode) {
    case 'US': return AppLocalizationsEnUs();
   }
  break;
   }
    case 'pt': {
  switch (locale.countryCode) {
    case 'BR': return AppLocalizationsPtBr();
   }
  break;
   }
    case 'zh': {
  switch (locale.countryCode) {
    case 'TW': return AppLocalizationsZhTw();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af': return AppLocalizationsAf();
    case 'ar': return AppLocalizationsAr();
    case 'be': return AppLocalizationsBe();
    case 'ca': return AppLocalizationsCa();
    case 'cs': return AppLocalizationsCs();
    case 'da': return AppLocalizationsDa();
    case 'de': return AppLocalizationsDe();
    case 'el': return AppLocalizationsEl();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fa': return AppLocalizationsFa();
    case 'fi': return AppLocalizationsFi();
    case 'fr': return AppLocalizationsFr();
    case 'gl': return AppLocalizationsGl();
    case 'he': return AppLocalizationsHe();
    case 'hi': return AppLocalizationsHi();
    case 'hu': return AppLocalizationsHu();
    case 'id': return AppLocalizationsId();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
    case 'lt': return AppLocalizationsLt();
    case 'nb': return AppLocalizationsNb();
    case 'nl': return AppLocalizationsNl();
    case 'pl': return AppLocalizationsPl();
    case 'pt': return AppLocalizationsPt();
    case 'ro': return AppLocalizationsRo();
    case 'ru': return AppLocalizationsRu();
    case 'sr': return AppLocalizationsSr();
    case 'sv': return AppLocalizationsSv();
    case 'th': return AppLocalizationsTh();
    case 'tl': return AppLocalizationsTl();
    case 'tr': return AppLocalizationsTr();
    case 'uk': return AppLocalizationsUk();
    case 'vi': return AppLocalizationsVi();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
