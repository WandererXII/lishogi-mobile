// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get mobileAbortTraining => 'Abort training';

  @override
  String get mobileAbout => 'Σχετικά με';

  @override
  String get mobileAcceptRematch => 'Accept rematch';

  @override
  String get mobileAccount => 'Λογαριασμός';

  @override
  String get mobileAccountPreferences => 'Ρυθμίσεις';

  @override
  String get mobileAccountPreferencesHelp => 'Αυτές οι ρυθμίσεις αποθηκεύονται στον λογαριασμό σας στο Lishogi και θα ισχύουν σε όλες τις συσκευές σας.';

  @override
  String get mobileAddAccount => 'Add account';

  @override
  String get mobileAddToStudy => 'Προσθήκη στη μελέτη';

  @override
  String get mobileAllGames => 'Όλες οι παρτίδες';

  @override
  String get mobileAllowTakebacksAndHints => 'Να επιτρέπονται οι ανακλήσεις κινήσεων και οι υποδείξεις';

  @override
  String get mobileAmoledBlack => 'Amoled Μαύρο';

  @override
  String get mobileAnalyseImport => 'Open on the analysis board';

  @override
  String get mobileAppLogs => 'Αρχεία καταγραφής εφαρμογής';

  @override
  String get mobileAreYouSure => 'Είστε σίγουρος/η;';

  @override
  String get mobileBackgroundImage => 'Εικόνα φόντου';

  @override
  String get mobileBlindfold => 'Τυφλό';

  @override
  String get mobileBoardHighlights => 'Board highlights (last move and check)';

  @override
  String get mobileBoardPositionLandscape => 'Board position in landscape mode';

  @override
  String get mobileBoardReset => 'Επαναφορά χρωμάτων στα προκαθορισμένα';

  @override
  String get mobileBoardSettings => 'Board settings';

  @override
  String get mobileBotCannotChat => 'Bot accounts cannot send nor receive messages.';

  @override
  String get mobileCalculatingMoves => 'Υπολογισμός κινήσεων...';

  @override
  String get mobileCanBeDisabledDuringGame => 'Can be disabled during a game with the board menu';

  @override
  String get mobileCancelRematchOffer => 'Ακύρωση πρότασης ρεβάνς';

  @override
  String get mobileCancelTakebackOffer => 'Ακύρωση προσφοράς ανάκλησης κίνησης';

  @override
  String get mobileCannotFilterByUnstableRating => 'It is not possible to filter by rating because your rating is not stable.\nPlaying rated games will increase stability.';

  @override
  String get mobileChallengeCreated => 'Η πρόσκληση δημιουργήθηκε: Θα ειδοποιηθείτε μόλις ξεκινήσει η παρτίδα.\nΜπορείτε να έχετε πρόσβαση από την αρχική καρτέλα.';

  @override
  String get mobileChallengeDeclineCasual => 'Στείλτε μου μία φιλική και όχι βαθμολογημένη πρόκληση.';

  @override
  String get mobileChallengeDeclineGeneric => 'Δε δέχομαι προκλήσεις αυτή τη στιγμή.';

  @override
  String get mobileChallengeDeclineLater => 'Δεν είμαι διαθέσιμος αυτήν τη στιγμή, ρωτήστε με ξανά αργότερα.';

  @override
  String get mobileChallengeDeclineNoBot => 'Δε δέχομαι προκλήσεις από bots.';

  @override
  String get mobileChallengeDeclineOnlyBot => 'Δέχομαι προκλήσεις μόνο από bots.';

  @override
  String get mobileChallengeDeclineRated => 'Στείλτε μου μία βαθμολογημένη και όχι φιλική πρόκληση.';

  @override
  String get mobileChallengeDeclineStandard => 'Δε δέχομαι προκλήσεις με παραλλαγές αυτή τη στιγμή.';

  @override
  String get mobileChallengeDeclineTimeControl => 'Δε δέχομαι προκλήσεις με αυτόν τον χρόνο σκέψης.';

  @override
  String get mobileChallengeDeclineTooFast => 'Αυτός ο χρόνος είναι πολύ γρήγορος για μένα, προκαλέστε με ξανά με έναν πιο αργό.';

  @override
  String get mobileChallengeDeclineTooSlow => 'Αυτός ο χρόνος είναι πολύ αργός για μένα, προκαλέστε με ξανά με έναν πιο γρήγορο.';

  @override
  String get mobileChallengeDeclineVariant => 'Δε θέλω να παίξω αυτήν την παραλλαγή.';

  @override
  String get mobileChallengeFromPosition => 'Πρόκληση από τη θέση';

  @override
  String mobileChallengeX(String param) {
    return 'Προκαλέστε τον χρήστη $param';
  }

  @override
  String get mobileChapterMoves => 'Chapter moves (USI)';

  @override
  String get mobileChapterName => 'Όνομα κεφαλαίου';

  @override
  String get mobileChooseCustomBackground => 'Επιλέξτε ένα δικός σας φόντο';

  @override
  String get mobileClearButton => 'Εκκαθάριση';

  @override
  String get mobileClearMoves => 'Clear moves';

  @override
  String get mobileCloseAccountForeverLabel => 'Οριστικό κλείσιμο: δεν είναι δυνατή η επαναφορά';

  @override
  String get mobileCloseAccountForeverWarning => 'Αποτρέπει την επανενεργοποίηση του λογαριασμού σας. Ακόμα και οι διαχειριστές δεν θα μπορούν να επανενεργοποιήσουν τον λογαριασμό σας, αν το ζητήσετε αργότερα.';

  @override
  String get mobileCloseYourAccount => 'κλείσετε τον λογαριασμό σας';

  @override
  String get mobileCollapseVariations => 'Σύμπτυξη βαριάντων';

  @override
  String get mobileColorBlue => 'Blue';

  @override
  String get mobileColorGreen => 'Green';

  @override
  String get mobileColorRed => 'Red';

  @override
  String get mobileColorYellow => 'Yellow';

  @override
  String get mobileComputerAnalysisDisabled => 'Η ανάλυση υπολογιστή απενεργοποιήθηκε';

  @override
  String get mobileConversationBlocked => 'This conversation is blocked.';

  @override
  String get mobileCoordinatesFindSquare => 'Εύρεση τετραγώνου';

  @override
  String get mobileCoordinatesNameSquare => 'Ονομασία τετραγώνου';

  @override
  String get mobileCoordinatesYouHaveThirtySeconds => 'Έχετε 30 δευτερόλεπτα για να αντιστοιχίσετε σωστά όσο το δυνατόν περισσότερα τετράγωνα μπορείτε!';

  @override
  String get mobileCopied => 'Αντιγράφηκε.';

  @override
  String get mobileCopyMainLine => 'Copy main line (USI)';

  @override
  String get mobileCopyToClipboard => 'Αντιγραφή στο πρόχειρο';

  @override
  String get mobileCopyVariation => 'Copy variation (USI)';

  @override
  String get mobileCorrespondenceClearSavedMove => 'Εκκαθάριση αποθηκευμένης κίνησης';

  @override
  String get mobileCorrespondenceGameUpdates => 'Ενημερώσεις σε παρτίδες δι\' αλληλογραφίας';

  @override
  String get mobileCustomizeButton => 'Προσαρμογή';

  @override
  String get mobileCustomizeHomeTip => 'Συμβουλή: Μπορείτε να προσθέσετε περισσότερα εργαλεία στην αρχική οθόνη ή να αφαιρέσετε αυτά που δε χρειάζεστε!';

  @override
  String get mobileCustomizeHomeTipDismiss => 'Απόκρυψη';

  @override
  String get mobileDangerZone => 'Ζώνη Κινδύνου';

  @override
  String get mobileDeclineRematch => 'Decline rematch';

  @override
  String get mobileDeleteAccountConfirmText => 'Κατανοώ ότι δεν γίνεται να ανακτηθούν λογαριασμοί που έχουν διαγραφεί';

  @override
  String get mobileDeleteAccountWarning => 'Μόλις διαγράψετε τον λογαριασμό σας, θα αφαιρεθεί από το Lishogi. Ακόμα και οι διαχειριστές μας δεν θα μπορούν να τον επαναφέρουν.';

  @override
  String get mobileDeleteAllLogsConfirmation => 'Θέλετε να διαγράψετε όλα τα αρχεία καταγραφής;';

  @override
  String get mobileDeleteConversation => 'Delete conversation';

  @override
  String get mobileDeleteConversationConfirm => 'Are you sure you want to delete this conversation?';

  @override
  String get mobileDeleteYourAccount => 'Διαγράψτε τον λογαριασμό σας';

  @override
  String get mobileDimBoard => 'Dim board in dark mode';

  @override
  String mobileDimBoardHint(String param) {
    return 'Not available while “$param” is on';
  }

  @override
  String get mobileDisplayModeCompact => 'Συμπαγής';

  @override
  String get mobileDisplayModeDetailed => 'Λεπτομερής';

  @override
  String get mobileDownloadAnnotated => 'Λήψη με υποσημειώσεις';

  @override
  String get mobileDownloadMyGames => 'Λήψη των παρτίδων σου';

  @override
  String get mobileDownloadRaw => 'Λήψη ακατέργαστο';

  @override
  String get mobileDoYouAcceptChallenge => 'Αποδέχεστε την πρόκληση;';

  @override
  String get mobileDrawRate => 'Ποσοστό ισοπαλιών';

  @override
  String get mobileEnable => 'Ενεργοποίηση';

  @override
  String get mobileEngineDescription => 'Free and open source engine for shogi and many other board games.';

  @override
  String get mobileEngineSettings => 'Ρυθμίσεις μηχανής';

  @override
  String get mobileEvenGame => 'Even game';

  @override
  String get mobileFeedbackButton => 'Πείτε μας τη γνώμη σας';

  @override
  String get mobileFetchPuzzles => 'Tap to fetch new puzzles.';

  @override
  String get mobileFilters => 'Φίλτρα';

  @override
  String get mobileFlipClock => 'Αναστροφή ρολογιού';

  @override
  String get mobileFlipPiecesAfterMove => 'Αναποδογύρισμα κομματιών και πληροφοριών του αντιπάλου μετά από κάθε κίνηση';

  @override
  String get mobileFollowUs => 'To get updates, follow us on social media.';

  @override
  String get mobileGameAsGIF => 'Αποθήκευση ως GIF';

  @override
  String get mobileGameInformation => 'Game information';

  @override
  String get mobileGetFeedbackOnMoves => 'Λάβετε σχόλια για τις κινήσεις σας';

  @override
  String mobileGoodDay(String param) {
    return 'Καλημέρα, $param';
  }

  @override
  String get mobileGoodDayWithoutName => 'Καλημέρα';

  @override
  String mobileGoodEvening(String param) {
    return 'Καλησπέρα, $param';
  }

  @override
  String get mobileGoodEveningWithoutName => 'Καλησπέρα';

  @override
  String get mobileGoodMoveButThereIsBetter => 'Καλή κίνηση, αλλά υπάρχει καλύτερη';

  @override
  String get mobileGoOnlineForPuzzles => 'No more puzzles. Go online to get more.';

  @override
  String get mobileHello => 'Καλωσορίσατε';

  @override
  String get mobileHideEvaluation => 'Hide evaluation';

  @override
  String get mobileHomeTab => 'Αρχική';

  @override
  String get mobileHttpLogs => 'Αρχεία καταγραφής δικτύου';

  @override
  String get mobileInlineNotation => 'Ενσωματωμένη σημειογραφία';

  @override
  String get mobileInvalidGame => 'This is not a valid position or game.';

  @override
  String get mobileKidModeIsEnabled => 'Η λειτουργία για παιδιά είναι ενεργοποιημένη.';

  @override
  String get mobileLess => 'Λιγότερα';

  @override
  String get mobileLoadPosition => 'Φορτώστε θέση';

  @override
  String get mobileLocalDatabaseSize => 'Μέγεθος τοπικής βάσης δεδομένων';

  @override
  String get mobileManagedAccountCannotBeClosed => 'Ο λογαριασμός σας βρίσκεται υπό διαχείριση και δεν μπορεί να κλείσει.';

  @override
  String get mobileMoveOnRelease => 'Κίνηση στο άφημα του ποντίκι';

  @override
  String get mobileMoveOnReleaseSubtitle => 'Όταν μετακινείτε ένα κομμάτι πατώντας, η κίνηση γίνεται όταν σηκώνετε το δάχτυλό σας, επιτρέποντάς σας να σύρετε για να αλλάξετε το τετράγωνο προορισμού.';

  @override
  String get mobileMovesCopied => 'Moves copied.';

  @override
  String get mobileMustBeLoggedIn => 'Πρέπει να συνδεθείτε για να δείτε αυτή τη σελίδα.';

  @override
  String get mobileNbOfflinePuzzles => 'Γρίφοι εκτός σύνδεσης';

  @override
  String get mobileNewDirectMessage => 'Νέο μήνυμα';

  @override
  String get mobileNewGame => 'Νέα παρτίδα';

  @override
  String get mobileNextChapter => 'Επόμενο κεφάλαιο';

  @override
  String get mobileNextGame => 'Go to the next game';

  @override
  String get mobileNextMistake => 'Επόμενο λάθος';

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
  String get mobileNoSearchResults => 'Δε βρέθηκαν αποτελέσματα';

  @override
  String get mobileNotFollowingAnyUser => 'Δεν ακολουθείτε κανέναν χρήστη.';

  @override
  String get mobileNothingToSeeHere => 'Δεν υπάρχει τίποτα εδώ αυτή τη στιγμή.';

  @override
  String get mobileOkButton => 'ΟΚ';

  @override
  String get mobileOngoing => 'Σε εξέλιξη';

  @override
  String get mobileOnlyExistingConversations => 'Μόνο σε υπάρχουσες συνομιλίες';

  @override
  String get mobileOrLetYourOpponentScanQrCode => 'Ή ζητήστε από τον αντίπαλό σας να σαρώσει αυτόν τον κωδικό QR';

  @override
  String get mobileOverTheBoard => 'Παρτίδα χωρίς σύνδεση';

  @override
  String get mobilePasteFromClipboard => 'Επικόλληση από το πρόχειρο';

  @override
  String get mobilePasteGameHere => 'Paste a position (SFEN) or moves (USI), for example:';

  @override
  String get mobilePasteSfenHere => 'Paste the SFEN text here';

  @override
  String get mobilePerfShortCorrespondence => 'Αλληλογρ.';

  @override
  String get mobilePerfShortPuzzle => 'Γρίφος';

  @override
  String get mobilePlayerJoined => 'Joined the game';

  @override
  String get mobilePlayerLeft => 'Left the game';

  @override
  String mobilePlayersMatchingSearchTerm(String param) {
    return 'Παίκτες με \"$param\"';
  }

  @override
  String get mobilePositionLeft => 'Αριστερά';

  @override
  String get mobilePositionRight => 'Δεξιά';

  @override
  String get mobilePracticeMode => 'Λειτουργία εξάσκησης';

  @override
  String get mobilePracticeSettings => 'Practice settings';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Μεγέθυνση του επιλεγμένου κομματιού';

  @override
  String get mobilePreviousPage => 'Προηγούμενη';

  @override
  String get mobilePuzzleDownVote => 'Δε μου άρεσε το τακτικό';

  @override
  String get mobilePuzzleHistoryDescription => 'Ανασκόπηση στις παλιές σας προσπάθειες γρίφων.';

  @override
  String get mobilePuzzleNoPuzzlesToShow => 'Δεν υπάρχουν δεδομένα για εμφάνιση — δοκιμάστε να λύσετε μερικά τακτικά πρώτα!';

  @override
  String get mobilePuzzlesTab => 'Τακτικά';

  @override
  String get mobilePuzzleStormConfirmEndRun => 'Θέλετε να τερματίσετε αυτόν τον γύρο;';

  @override
  String get mobilePuzzleStormFilterNothingToShow => 'Δε βρέθηκαν τακτικά για τις συγκεκριμένες επιλογές φίλτρων, παρακαλώ δοκιμάστε κάποιες άλλες';

  @override
  String get mobilePuzzleStormNothingToShow => 'Δεν υπάρχουν στοιχεία. Παίξτε κάποιους γύρους Tsume Storm.';

  @override
  String get mobilePuzzleStormSubtitle => 'Λύστε όσα περισσότερα τακτικά μπορείτε σε 3 λεπτά.';

  @override
  String get mobilePuzzleThemesSubtitle => 'Choose the theme of your puzzles.';

  @override
  String get mobilePuzzleUpVote => 'Μου άρεσε το τακτικό';

  @override
  String get mobileQuickPairing => 'Γρήγορη αντιστοίχιση';

  @override
  String get mobileRecentGames => 'Πρόσφατα παιχνίδια';

  @override
  String get mobileRecentSearches => 'Πρόσφατες αναζητήσεις';

  @override
  String get mobileRemoveBookmark => 'Διαγραφή σελιδοδείκτη';

  @override
  String get mobileReport => 'Report';

  @override
  String mobileResignAsX(String param) {
    return 'Are you sure you want to resign as $param?';
  }

  @override
  String get mobileResignTheGame => 'Παραίτηση';

  @override
  String get mobileResult => 'Result';

  @override
  String get mobileResume => 'Συνέχεια';

  @override
  String get mobileSearchTime => 'Χρόνος αναζήτησης';

  @override
  String get mobileSearchTimeDescription => 'Ορισμός ώρας για την αξιολόγηση νέων θέσεων';

  @override
  String get mobileSelectAStudy => 'Επιλογή μελέτης';

  @override
  String get mobileServerAnalysis => 'Ανάλυση στον διακομιστή';

  @override
  String get mobileServerDown => 'Lishogi is down. We expect to be back very soon. Thanks for your patience.';

  @override
  String get mobileServerMaintenance => 'Lishogi is undergoing scheduled maintenance. We expect to be back very soon.';

  @override
  String get mobileSessionExpired => 'Your session has expired, please sign in again.';

  @override
  String get mobileSettingsClockPosition => 'Θέση ρολογιού';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Πρότυπα';

  @override
  String get mobileSettingsDraggedPieceTarget => 'Περίγραμμα μεταφερόμενου κομματιού';

  @override
  String get mobileSettingsDraggedTargetCircle => 'Κύκλος';

  @override
  String get mobileSettingsDraggedTargetSquare => 'Τετράγωνο';

  @override
  String get mobileSettingsDrawnShapeColor => 'Drawn shape color';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'Αυτό το χρώμα χρησιμοποιείται για τα σχήματα που σχεδιάζονται με το χέρι χρησιμοποιώντας δύο δάχτυλα.';

  @override
  String get mobileSettingsHomeWidgets => 'Widget αρχικής σελίδες';

  @override
  String get mobileSettingsImmersiveMode => 'Λειτουργία εστίασης';

  @override
  String get mobileSettingsImmersiveModeSubtitle => 'Απόκρυψη της διεπαφής συστήματος κατά την παρτίδα. Ενεργοποιήστε αυτή τη ρύθμιση αν σας αποπροσανατολίζει η λειτουργία πλοήγησης με κινήσεις του συστήματος στις άκρες της οθόνης. Η ρύθμιση εφαρμόζεται στις οθόνες παρτίδων και τακτικών.';

  @override
  String get mobileSettingsPickAnImage => 'Επιλέξτε μια εικόνα';

  @override
  String get mobileSettingsPickAnImageBlur => 'Θόλωμα εικόνας';

  @override
  String get mobileSettingsPickAnImageHelp => 'Η χρήση προσαρμοσμένου υποβάθρου υποστηρίζεται μόνο στη σκουρόχρωμη λειτουργία — για τον λόγο αυτό συνιστάται η επιλογή μιας σκουρόχρωμης εικόνας.';

  @override
  String get mobileSettingsPickAnImageHideBoard => 'Hide board';

  @override
  String get mobileSettingsPickAnImageShowBoard => 'Show board';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Σύρετε για να δείτε και άλλα χρώματα υποβάθρου';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Και με τους δύο τρόπους';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Αγγίζοντας τα δύο τετράγωνα';

  @override
  String get mobileSettingsPreferencesSaved => 'Οι προτιμήσεις σας έχουν αποθηκευτεί στο λογαριασμό σας Lishogi. Θα συγχρονιστούν σε όλες τις συσκευές σας.';

  @override
  String get mobileSettingsShapeDrawing => 'Σχεδίαση σχημάτων';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Ζωγραφίστε σχήματα χρησιμοποιώντας δύο δάχτυλα ως εξής: κρατήστε το ένα δάχτυλο σε ένα άδειο τετράγωνο και με το άλλο σχεδιάστε το σχήμα που θέλετε.';

  @override
  String get mobileSettingsShowBorder => 'Εμφάνιση περιγράμματος';

  @override
  String get mobileSettingsTouchFeedback => 'Δόνηση κατά την κίνηση';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Όταν αυτή η ρύθμιση είναι ενεργοποιημένη, η συσκευή σας θα δονείται σύντομα κάθε φορά που κάνετε μια κίνηση.';

  @override
  String get mobileShare => 'Κοινοποίηση';

  @override
  String get mobileShareChallengeUrl => 'Κοινοποίηση URL πρόκλησης';

  @override
  String get mobileShareGameURL => 'Κοινοποίηση URL παρτίδας';

  @override
  String get mobileShareMoves => 'Share moves (USI)';

  @override
  String get mobileSharePositionAsSfen => 'Share position as SFEN';

  @override
  String get mobileSharePuzzle => 'Κοινοποίηση τακτικού';

  @override
  String get mobileShogiEngine => 'Shogi engine';

  @override
  String get mobileShowComments => 'Εμφάνιση σχολίων';

  @override
  String get mobileShowEngineLines => 'Εμφάνιση γραμμών ανάλυσης';

  @override
  String get mobileShowEvaluationGauge => 'Εμφάνιση μπάρας υπεροχής';

  @override
  String get mobileShowPassword => 'Εμφάνιση κωδικού πρόσβασης';

  @override
  String get mobileShowPieces => 'Show pieces';

  @override
  String get mobileShowResult => 'Εμφάνιση αποτελέσματος';

  @override
  String get mobileShowVariationArrows => 'Εμφάνιση βελών για βαριάντες';

  @override
  String get mobileSmallBoard => 'Small board';

  @override
  String get mobileSomethingWentWrong => 'Κάτι πήγε στραβά.';

  @override
  String get mobileSortFriends => 'Ταξινόμηση φίλων';

  @override
  String mobileSpectatorsX(String param) {
    return 'Spectators ($param)';
  }

  @override
  String get mobileStartingIn => 'Εκκίνηση σε';

  @override
  String get mobileStopShowingThreat => 'Απόκρυψη ένδειξης απειλής';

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
  String get mobileStormThisMonth => 'Aυτόν τον μήνα';

  @override
  String get mobileStormThisWeek => 'Αυτήν την εβδομάδα';

  @override
  String get mobileStormWrongMove => 'When you play a wrong move, the combo bar is depleted, and you lose 10 seconds.';

  @override
  String get mobileStudiesOffline => 'Studies are not available offline.';

  @override
  String get mobileStudyYouCompletedThisLesson => 'Συγχαρητήρια! Ολοκληρώσατε αυτό το μάθημα.';

  @override
  String get mobileSwitchAccount => 'Switch account';

  @override
  String get mobileSystemColors => 'Χρώματα συστήματος';

  @override
  String get mobileTakeback => 'Ανάκληση κίνησης';

  @override
  String get mobileTeamStandings => 'Team standings';

  @override
  String get mobileTheme => 'Εμφάνιση';

  @override
  String get mobileThreads => 'Νήματα';

  @override
  String get mobileThreadsDescription => 'Περισσότερα νήματα θα χρησιμοποιήσουν περισσότερη μπαταρία για καλύτερη ανάλυση';

  @override
  String get mobileTimeagoRightNow => 'αυτή τη στιγμή';

  @override
  String get mobileToggleGlyphAnnotations => 'Εμφάνιση/απόκρυψη σχολίων κινήσεων';

  @override
  String get mobileTooManyLoginAttempts => 'Πάρα πολλές προσπάθειες. Δοκιμάστε ξανά αργότερα.';

  @override
  String get mobileTournamentCompleted => 'Ολοκληρωμένο';

  @override
  String get mobileTournamentFAQ => 'Συχνές ερωτήσεις για τα τουρνουά αρένας';

  @override
  String get mobileTournamentJumpToMyPage => 'Μετάβαση στη σελίδα μου';

  @override
  String get mobileUnlike => 'Stop liking';

  @override
  String get mobileUnsavedChanges => 'Your changes will be lost.';

  @override
  String mobileUnsupportedVariant(String param) {
    return 'Η παραλλαγή $param δεν υποστηρίζεται σε αυτήν την έκδοση.';
  }

  @override
  String get mobileVariantNotSupported => 'This variant is not supported yet.';

  @override
  String get mobileViewGame => 'Προβολή παρτίδας';

  @override
  String get mobileViewLicenses => 'Προβολή αδειών';

  @override
  String get mobileWaitingForOpponentToJoin => 'Αναμονή για αντίπαλο...';

  @override
  String get mobileWatchTab => 'Δείτε';

  @override
  String get mobileWereSorryToSeeYouGo => 'Λυπούμαστε που φεύγετε.';

  @override
  String mobileWouldYouLikeToXInstead(String param) {
    return 'Μήπως προτιμάτε να $param;';
  }

  @override
  String get mobileYouCannotChallengeYourself => 'Δεν μπορείτε να προκαλέσετε τον εαυτό σας';

  @override
  String mobileNbFriendsOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Φίλοι συνδεδεμένοι',
      one: '$count φίλος/η συνδεδεμένος/η',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbPlayed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παίχτηκαν',
      one: '$count παίχτηκε',
    );
    return '$_temp0';
  }

  @override
  String mobilePuzzleNbToReplay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count για επανάληψη',
      one: '$count για επανάληψη',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count ημέρες',
      one: 'σε $count ημέρα',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count ώρες',
      one: 'σε $count ώρα',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count λεπτά',
      one: 'σε $count λεπτό',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count μήνες',
      one: 'σε $count μήνα',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count δευτερόλεπτα',
      one: 'σε $count δευτερόλεπτο',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count εβδομάδες',
      one: 'σε $count εβδομάδα',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ημέρες πριν',
      one: '$count μέρα πριν',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ώρες πριν',
      one: '$count ώρα πριν',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count λεπτά πριν',
      one: '$count λεπτό πριν',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'απομένουν $count λεπτά',
      one: 'απομένει $count λεπτό',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count μήνες πριν',
      one: '$count μήνα πριν',
    );
    return '$_temp0';
  }

  @override
  String mobileTimeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count εβδομάδες πριν',
      one: '$count εβδομάδα πριν',
    );
    return '$_temp0';
  }

  @override
  String get activityActivity => 'Δραστηριότητα';

  @override
  String get activityHostedALiveStream => 'Μεταδίδει ζωντανά';

  @override
  String get activitySignedUp => 'Εγγεγραμμένοι στο lishogi';

  @override
  String activitySupportedNbMonths(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Υποστήριξε το lishogi για $count μήνες ως $param2',
      one: 'Υποστήριξε το lishogi για $count μήνα ως $param2',
    );
    return '$_temp0';
  }

  @override
  String activitySolvedNbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Έλυσε $count τακτικούς γρίφους',
      one: 'Έλυσε $count τακτικό γρίφο',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Έπαιξε $count παρτίδες $param2',
      one: 'Έπαιξε $count παρτίδα $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPostedNbMessages(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Δημοσίευσε $count μηνύματα στο $param2',
      one: 'Δημοσίευσε $count μήνυμα στο $param2',
    );
    return '$_temp0';
  }

  @override
  String activityPlayedNbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Έπαιξε $count κινήσεις',
      one: 'Έπαιξε $count κίνηση',
    );
    return '$_temp0';
  }

  @override
  String activityInNbCorrespondenceGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'σε $count παρτίδες αλληλογραφίας',
      one: 'σε $count παρτίδα αλληλογραφίας',
    );
    return '$_temp0';
  }

  @override
  String activityCompletedNbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ολοκλήρωσε $count παρτίδες αλληλογραφίας',
      one: 'Ολοκλήρωσε $count παρτίδα αλληλογραφίας',
    );
    return '$_temp0';
  }

  @override
  String activityFollowedNbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Άρχισε να ακολουθεί $count παίκτες',
      one: 'Άρχισε να ακολουθεί $count παίκτη',
    );
    return '$_temp0';
  }

  @override
  String activityGainedNbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Απέκτησε $count νέους ακόλουθους',
      one: 'Απέκτησε $count νέο ακόλουθο',
    );
    return '$_temp0';
  }

  @override
  String activityHostedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Φιλοξένησε $count ταυτόχρονες εκθέσεις',
      one: 'Φιλοξένησε $count ταυτόχρονη έκθεση',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbSimuls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Συμμετείχε σε $count ταυτόχρονες εκθέσεις',
      one: 'Συμμετείχε σε $count ταυτόχρονη έκθεση',
    );
    return '$_temp0';
  }

  @override
  String activityCreatedNbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Δημιούργησε $count νέες μελέτες',
      one: 'Δημιούργησε $count νέα μελέτη',
    );
    return '$_temp0';
  }

  @override
  String activityCompetedInNbTournaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Αγωνίστηκε σε $count πρωταθλήματα',
      one: 'Αγωνίστηκε σε $count πρωτάθλημα',
    );
    return '$_temp0';
  }

  @override
  String activityRankedInTournament(int count, String param1, String param2, String param4) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Κατατάχθηκε #$param1 (κορυφαίος $param2%) με $count παιχνίδια σε $param4',
      one: 'Κατατάχθηκε #$param1 (κορυφαίος $param2%) με $count παιχνίδι σε $param4',
    );
    return '$_temp0';
  }

  @override
  String activityJoinedNbTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Έγινε μέλος $count ομαδών',
      one: 'Έγινε μέλος $count ομάδας',
    );
    return '$_temp0';
  }

  @override
  String get arenaArena => 'Arena';

  @override
  String get arenaIsItRated => 'Είναι βαθμολογημένο;';

  @override
  String get arenaIsRated => 'Αυτό το πρωτάθλημα είναι βαθμολογημένο και θα επηρεάσει την βαθμολογία σας.';

  @override
  String get arenaIsNotRated => 'Αυτό το πρωτάθλημα *δεν* είναι βαθμολογημένο και *δεν* θα επηρεάσει την βαθμολογία σας.';

  @override
  String get arenaSomeRated => 'Ορισμένα πρωταθλήματα είναι βαθμολογημένα και θα επηρεάσουν την βαθμολογία σας.';

  @override
  String get arenaHowAreScoresCalculated => 'Πως υπολογίζονται οι βαθμολογίες;';

  @override
  String get arenaHowAreScoresCalculatedAnswer => 'Η νίκη αξίζει 2 πόντους, η ισοπαλία 1 πόντο, και η ήττα κανένα.\nΑν νικήσετε δύο παρτίδες συνεχόμενα αποδίδονται διπλάσιοι πόντοι,\nπου αντιπροσωπεύονται από ένα εικονίδιο φλόγας.\nΟι επόμενες παρτίδες θα αξίζουν διπλάσιους πόντους μέχρι να χάσετε μία. Επομένως, η νίκη θα βαθμολογείται με 4 πόντους, η ισοπαλία 2 πόντους, και η ήττα 0.\nΓια παράδειγμα, δύο νίκες και μία ισοπαλία αξίζουν 6 πόντους: 2 + 2 + (2 x 1)';

  @override
  String get arenaBerserk => 'Αρένα Berserk';

  @override
  String get arenaBerserkAnswer => 'Όταν ο παίκτης πατήσει το πλήκτρο Berserk στην έναρξη της παρτίδας, χάνει τον μισό χρόνο στο ρολόι, αλλά η νίκη αξίζει ένα έξτρα πόντο στο τουρνουά.\n\nΠατώντας Berserk σε χρόνους με προσαύξηση, ακυρώνεται η προσαύξηση (εξαιρείται το 1+2, που γίνεται 1+0). \n\nTo Berserk δεν ισχύει για παρτίδες με μηδενικό αρχικό χρόνο (0+1, 0+2).\n\nΤο Berserk προσθέτει ένα έξτρα πόντο μόνο αν παιχθούν τουλάχιστον 7 κινήσεις στην παρτίδα.';

  @override
  String get arenaHowIsTheWinnerDecided => 'Πως αναδεικνύεται ο νικητής;';

  @override
  String get arenaHowIsTheWinnerDecidedAnswer => 'Ο παίκτης(-ες) με τους περισσότερους πόντους στην λήξη του προκαθορισμένου χρόνου του πρωταθλήματος αναδεικνύεται νικητής(-ες).\n\nΌταν δύο ή περισσότεροι παίκτες έχουν τους ίδιους πόντους, η επίδοση στο πρωτάθλημα καθορίζει τον νικητή.';

  @override
  String get arenaHowDoesPairingWork => 'Πως λειτουργεί η αντιστοίχιση;';

  @override
  String get arenaHowDoesPairingWorkAnswer => 'Στην αρχή του πρωταθλήματος, οι παίκτες αντιστοιχίζονται βάσει της βαθμολογίας τους.\nΜόλις τελειώσει η παρτίδα σας, επιστρέφετε στο δωμάτιο αναμονής του πρωταθλήματος όπου θα κληρωθείτε με παίκτη κοντά στην κατάταξή σας. Αυτό εξασφαλίζει μικρό χρόνο αναμονής, ωστόσο μπορεί να μην αντιμετωπίσετε όλους τους άλλους παίκτες στο πρωτάθλημα.\nΠαίξτε γρήγορα και επιστρέψτε στο δωμάτιο αναμονής για να παίξετε περισσότερες παρτίδες και να κερδίσετε περισσότερους πόντους.';

  @override
  String get arenaHowDoesItEnd => 'Πως τελειώνει;';

  @override
  String get arenaHowDoesItEndAnswer => 'Το πρωτάθλημα έχει ρολόι αντίστροφης μέτρησης. Όταν αυτό φτάσει στο μηδέν, η βαθμολογίες των παικτών κλειδώνουν, και αναδεικνύεται ο νικητής. Οι παρτίδες σε εξέλιξη πρέπει να ολοκληρωθούν, ωστόσο το αποτέλεσμα τους δεν μετράει για το πρωτάθλημα.';

  @override
  String get arenaOtherRules => 'Άλλοι σημαντικοί κανόνες';

  @override
  String get arenaThereIsACountdown => 'Υπάρχει αντίστροφη μέτρηση για την πρώτη κίνηση. Αποτυχία πραγματοποίησης κίνησης σε αυτό το χρόνο θα κατακυρώσει την παρτίδα ως νίκη για τον αντίπαλό σας.';

  @override
  String get arenaThisIsPrivate => 'Αυτό είναι ιδιωτικό πρωτάθλημα';

  @override
  String arenaShareUrl(String param) {
    return 'Μοιραστείτε αυτήν την διεύθυνση URL για να συμμετάσχουν άλλα άτομα: $param';
  }

  @override
  String arenaDrawStreak(String param) {
    return 'Συνεχόμενες ισοπαλίες: Όταν ένας παίκτης έχει διαδοχικές ισοπαλίες στην αρένα, είτε μόνο η πρώτη θα δώσει ένα πόντο, είτε ισοπαλίες που διήρκησαν πάνω από $param κινήσεις. Οι συνεχόμενες ισοπαλίες σταματούν μόνο με μία νίκη και όχι με μία ήττα ή ισοπαλία.';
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
      other: 'Αποδοχή ισοπαλίας στις πρώτες $count κινήσεις της παρτίδας, δεν αποφέρει πόντους σε κανένα παίκτη.',
      one: 'Αποδοχή ισοπαλίας στην πρώτη $count κίνηση της παρτίδας, δεν αποφέρει πόντους σε κανένα παίκτη.',
    );
    return '$_temp0';
  }

  @override
  String arenaViewAllXTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View all $count teams',
      one: 'View the team',
    );
    return '$_temp0';
  }

  @override
  String get coachAlphabetical => 'Alphabetical';

  @override
  String get contactContact => 'Επικοινωνία';

  @override
  String get contactContactLishogi => 'Contact Lishogi';

  @override
  String get coordinatesCoordinates => 'Συντεταγμένες';

  @override
  String get coordinatesCoordinateTraining => 'Εξάσκηση στις συντεταγμένες';

  @override
  String coordinatesAverageScoreAsXY(String param1, String param2) {
    return 'Μέση βαθμολογία ως $param1: $param2';
  }

  @override
  String get coordinatesKnowingTheShogiBoard => 'Knowing the shogiboard coordinates is a very important shogi skill:';

  @override
  String get coordinatesMostShogiCourses => 'All shogi courses and exercises use some kind of a shogi notation. You can pick between the Japanese one and the western one.';

  @override
  String get coordinatesTalkToYourShogiFriends => 'It makes it easier to talk to your shogi friends, since you both understand the \'language of shogi\'.';

  @override
  String get coordinatesYouCanAnalyseAGameMoreEffectively => 'Μπορείτε να αναλύσετε ένα παιχνίδι αποτελεσματικότερα εάν δεν χρειάζεται να αναζητάτε τα ονόματα των τετραγώνων.';

  @override
  String get coordinatesASquareNameAppears => 'Ένα όνομα τετραγώνου εμφανίζεται στη σκακιέρα και πρέπει να πατήσετε το σωστό τετράγωνο. Έχετε 30 δευτερόλεπτα για να αναγνωρίσετε όσο το δυνατόν περισσότερα τετράγωνα!';

  @override
  String get coordinatesStartTraining => 'Έναρξη εξάσκησης';

  @override
  String get learnLearnShogi => 'Learn shogi';

  @override
  String get learnByPlaying => 'παίζοντας!';

  @override
  String learnProgressX(String param) {
    return 'Πρόοδος: $param';
  }

  @override
  String get learnResetMyProgress => 'Μηδενισμός προόδου';

  @override
  String get learnYouWillLoseAllYourProgress => 'Θα χάσετε όλη την πρόοδο σας!';

  @override
  String get learnPlay => 'παίξτε!';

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
  String get learnTheRook => 'Ο πύργος';

  @override
  String get learnItMovesInStraightLines => 'Κινείται σε ευθείες γραμμές';

  @override
  String get learnRookIntro => 'Ο πύργος είναι ένα ισχυρό κομμάτι. Είστε έτοιμοι να το χρησιμοποιήσετε;';

  @override
  String get learnRookGoal => 'Click on the rook to bring it to the star!';

  @override
  String get learnGrabAllTheStarsRemember => 'Grab all the stars! Remember, look outside of the board.';

  @override
  String get learnRookPromotion => 'The rook promotes to the powerful dragon. Don\'t forget that you can also promote your piece when you leave the promotion zone.';

  @override
  String get learnRookSummary => 'The rook can go up, down, left or right as much as it wants.';

  @override
  String get learnDragonSummaryTwo => 'The dragon can move just like the unpromoted rook, but also one square in any diagonal direction, making it much stronger.';

  @override
  String get learnGrabAllTheStars => 'Πιάστε όλα τα αστέρια!';

  @override
  String get learnTheFewerMoves => 'The fewer moves you make, the more points you win!';

  @override
  String get learnRookComplete => 'Συγχαρητήρια! Χειριστήκατε επιτυχώς τον πύργο.';

  @override
  String get learnTheBishop => 'Ο αξιωματικός';

  @override
  String get learnItMovesDiagonally => 'Κινείται διαγώνια';

  @override
  String get learnBishopIntro => 'Στη συνέχεια θα μάθουμε πως να χειριζόμαστε τον αξιωματικό!';

  @override
  String get learnEhThereIsNoPiece => 'Eh? There is no piece on the board. But look outside the board, a bishop! This area is where the pieces you captured go. You can place the piece back on the board. As usual, grab all the stars.';

  @override
  String get learnBishopPromotion => 'Promoting your bishop will make it stronger, it will turn into a piece called \"the horse\".';

  @override
  String get learnBishopSummary => 'The bishop moves in any diagonal direction.';

  @override
  String get learnHorseSummary => 'The promoted bishop moves also diagonally, but it can also go one square up, down, left or right as well.';

  @override
  String get learnBishopComplete => 'Συγχαρητήρια! Μπορείτε να χειριστείτε τον αξιωματικό.';

  @override
  String get learnTheKing => 'Ο βασιλιάς';

  @override
  String get learnTheMostImportantPiece => 'Το πιο σημαντικό κομμάτι';

  @override
  String get learnKingIntro => 'Είστε ο βασιλιάς. Αν πέσετε στη μάχη, το παιχνίδι είναι χαμένο.';

  @override
  String get learnTheKingIsSlow => 'The king is rather slow.';

  @override
  String get learnKingSummary => 'King can move in any direction, but only by one sqaure.';

  @override
  String get learnKingComplete => 'Τώρα, μπορείτε να χειρίζεστε τον αρχηγό!';

  @override
  String get learnTheKnight => 'Ο ίππος';

  @override
  String get learnItMovesInAnLShape => 'It moves in an L shape, but only FORWARD!';

  @override
  String get learnKnightIntro => 'Here\'s another challenge for you. The knight is... a tricky piece.';

  @override
  String get learnKnightsHaveAFancyWay => 'Knights have a fancy way of jumping around!';

  @override
  String get learnKnightSummary => 'The knight can jump in an L shape forward, but only by two squares forward and one square sideways. Its movement also isn\'t restricted by other pieces - it will just jump over them.';

  @override
  String get learnPknightSummary => 'Promoted knight moves are completely different from the unpromoted knight, but you can notice it moves the same as the gold general, so make sure to study that one thoroughly.';

  @override
  String get learnKnightPromotion => 'The knight can also be promoted. His movements change a lot after that, so pay attention.';

  @override
  String get learnKnightComplete => 'Συγχαρητήρια! Έχετε μάθει να χειρίζεστε τον ίππο.';

  @override
  String get learnThePawn => 'Το πιόνι';

  @override
  String get learnItMovesForwardOnly => 'March forward!';

  @override
  String get learnPawnIntro => 'Τα πιόνια είναι αδύναμα, αλλά έχουν αρκετές δυνατότητες.';

  @override
  String get learnPawnsMoveOneSquareOnly => 'Pawns can move to the square directly in front of them, they capture the same way.';

  @override
  String get learnPawnPromotion => 'The pawn can also be promoted, the moves are once again the same as the gold general.';

  @override
  String get learnPawnComplete => 'Συγχαρητήρια! Τα πιόνια δεν έχουν άλλα μυστικά για εσάς.';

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
  String get learnFundamentals => 'Βασικές αρχές';

  @override
  String get learnCapture => 'Αιχμαλώτιση';

  @override
  String get learnTakeTheEnemyPieces => 'Πάρτε τα πιόνια του αντιπάλου';

  @override
  String get learnCaptureIntro => 'Βρείτε τα ανυπεράσπιστα πιόνια του αντιπάλου, και πάρτε τα!';

  @override
  String get learnTakeTheEnemyPiecesAndDontLoseYours => 'Take the enemy pieces!\nAnd don\'t lose yours.';

  @override
  String get learnCaptureComplete => 'Congratulations! You know how to fight with shogi pieces!';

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
  String get learnProtection => 'Προστασία';

  @override
  String get learnKeepYourPiecesSafe => 'Κρατήστε τα πιόνια σας ασφαλή';

  @override
  String get learnProtectionIntro => 'Βρείτε τα πιόνια που επιτίθεται ο αντίπαλος και προστατεύστε τα!';

  @override
  String get learnProtectionComplete => 'Συγχαρητήρια! Ένα πιόνι που δεν χάνεται είναι ένα πιόνι που κερδίζεται!';

  @override
  String get learnEscape => 'Δέχεστε επίθεση!\nΞεφύγετε από την απειλή!';

  @override
  String get learnNoEscape => 'Δεν υπάρχει διαφυγή,\nαλλά υπάρχει άμυνα!';

  @override
  String get learnMakeSureAllSafe => 'Make sure all your pieces are safe!';

  @override
  String get learnDontForgetYouCanDropToDefend => 'Don’t forget you can drop pieces to defend!';

  @override
  String get learnDontLetThemTakeAnyUndefendedPiece => 'Αποτρέψτε το χάσιμο\nανυπερασπίστων κομματιών!';

  @override
  String get learnCheckInOne => 'Σαχ σε μία κίνηση';

  @override
  String get learnAttackTheOpponentsKing => 'Επίθεση στον βασιλιά του αντιπάλου';

  @override
  String get learnCheckInOneIntro => 'Για να κάνετε σαχ στον αντίπαλο σας, επιτεθείτε στον βασιλιά του. Πρέπει να τον υπερασπιστεί!';

  @override
  String get learnCheckInOneGoal => 'Απειλήστε τον βασιλιά του αντιπάλου με μία κίνηση!';

  @override
  String get learnCheckInOneComplete => 'Συγχαρητήρια! Κάνατε σαχ στον αντίπαλο, αναγκάζοντάς τον να προστατεύσει τον βασιλιά του!';

  @override
  String get learnOutOfCheck => 'Ξεφεύγοντας από σαχ';

  @override
  String get learnDefendYourKing => 'Υπερασπιστείτε τον βασιλιά σας';

  @override
  String get learnOutOfCheckIntro => 'Είστε σε σαχ! Πρέπει να ξεφύγετε ή να εμποδίσετε την επίθεση.';

  @override
  String get learnIfYourKingIsAttacked => 'If your king is attacked, you must deal with the attack.';

  @override
  String get learnEscapeWithTheKing => 'Ξεφύγετε με τον βασιλιά!';

  @override
  String get learnTheKingCannotEscapeButBlock => 'Ο βασιλιάς δεν μπορεί να ξεφύγει, αλλά μπορείτε να εμποδίσετε την επίθεση!';

  @override
  String get learnYouCanGetOutOfCheckByTaking => 'Μπορείτε να ξεφύγετε από το σαχ παίρνοντας το επιτιθέμενο πιόνι.';

  @override
  String get learnGetOutOfCheck => 'Get out of check!';

  @override
  String get learnWatchOutForYourOpponentsReply => 'Watch out for your opponent\'s reply!';

  @override
  String get learnOutOfCheckComplete => 'Συγχαρητήρια! Ο βασιλιάς πρέπει να είναι πάντα ασφαλής, βεβαιωθείτε ότι θα τον προστατεύετε ενάντια σε ένα σαχ!';

  @override
  String get learnMateInOne => 'Ματ σε μία';

  @override
  String get learnDefeatTheOpponentsKing => 'Νικήστε τον βασιλιά του αντιπάλου';

  @override
  String get learnMateInOneIntro => 'Κερδίζετε όταν ο αντίπαλος σας δεν μπορεί να υπερασπιστεί ενάντια σε σαχ.';

  @override
  String get learnToWinInShogi => 'To win in shogi, check your opponent\'s king such that they cannot defend. This is mate, or tsume.';

  @override
  String get learnDropsCommonDeliverMate => 'Drops are a very common way to deliver mate.';

  @override
  String get learnAttackYourOpponentsKing => 'Επιτεθείτε στον βασιλιά του αντιπάλου σας με έναν τρόπο που δεν θα μπορεί να τον υπερασπιστεί!';

  @override
  String get learnChooseYourPieceCarefully => 'Choose your piece carefully!';

  @override
  String get learnMateWithADroppedPawnIs => 'Mate with a dropped pawn is illegal - in a real game you would be forfeited!';

  @override
  String get learnMateWithAPushedPawnIs => 'Mate with a pushed pawn is fine.';

  @override
  String get learnMateInOneComplete => 'Congratulations! That is how you win shogi games!';

  @override
  String get learnIntermediate => 'Ενδιάμεσο στάδιο';

  @override
  String get learnBoardSetup => 'Στήσιμο σκακιέρας';

  @override
  String get learnHowTheGameStarts => 'Πώς αρχίζει το παιχνίδι';

  @override
  String get learnBoardSetupIntro => 'Οι δύο στρατοί αντιμετωπίζουν ο ένας τον άλλον, έτοιμοι για τη μάχη.';

  @override
  String get learnThisIsTheInitialPosition => 'This is the initial position\nof every game of shogi!\nMake any move to continue.';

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
  String get learnBoardSetupComplete => 'Congratulations! You know how to set up the shogi board.';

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
  String get learnAdvanced => 'Προχωρημένο στάδιο';

  @override
  String get learnPieceValue => 'Αξία πιονιού';

  @override
  String get learnEvaluatePieceStrength => 'Αξιολογήστε τη δύναμη κάθε πιονιού';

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
  String get learnWhatNext => 'Τι υπάρχει στη συνέχεια;';

  @override
  String get learnYouKnowHowToPlayShogi => 'You know how to play shogi, congratulations! Do you want to become a stronger player?';

  @override
  String get learnRegister => 'Εγγραφείτε';

  @override
  String get learnGetAFreeLishogiAccount => 'Get a free Lishogi account';

  @override
  String get learnExerciseYourTacticalSkills => 'Εξασκήστε τις τακτικές σας ικανότητες';

  @override
  String get learnShogiResources => 'Shogi resources';

  @override
  String get learnCuratedShogiResources => 'See our curated list of shogi resources';

  @override
  String get learnPlayPeople => 'Παίξτε με ανθρώπους';

  @override
  String get learnOpponentsFromAroundTheWorld => 'Αντίπαλοι από όλο τον κόσμο';

  @override
  String get learnPlayMachine => 'Παίξτε με τον υπολογιστή';

  @override
  String get learnTestYourSkillsWithTheComputer => 'Δοκιμάστε τις δεξιότητες σας με τον υπολογιστή';

  @override
  String get learnLetsGo => 'Πάμε!';

  @override
  String learnStageX(String param) {
    return 'Στάδιο $param';
  }

  @override
  String get learnAwesome => 'Τέλεια!';

  @override
  String get learnExcellent => 'Εξαιρετικά!';

  @override
  String get learnGreatJob => 'Πολύ καλή δουλειά!';

  @override
  String get learnPerfect => 'Τέλεια!';

  @override
  String get learnOutstanding => 'Έξοχος!';

  @override
  String get learnWayToGo => 'Εύγε!';

  @override
  String get learnYesYesYes => 'Ναι, ναι, ναι!';

  @override
  String get learnYoureGoodAtThis => 'Είσαι καλός σε αυτό!';

  @override
  String get learnNailedIt => 'To βρήκες.';

  @override
  String get learnRightOn => 'Μπράβο!';

  @override
  String learnStageXComplete(String param) {
    return 'Στάδιο $param ολοκληρώθηκε';
  }

  @override
  String get learnNext => 'Επόμενο';

  @override
  String get learnBackToMenu => 'Επιστροφή στο μενού';

  @override
  String get learnPuzzleFailed => 'Αποτύχατε τον γρίφο!';

  @override
  String get learnRetry => 'Ξαναδοκιμάστε';

  @override
  String get learnFailedToSaveScore => 'Failed to save your score';

  @override
  String get learnFailedToResetProgress => 'Failed to reset your progress';

  @override
  String get patronDonate => 'Δωρίστε';

  @override
  String get patronLishogiPatron => 'Lishogi Patron';

  @override
  String get patronBecomePatron => 'Γίνετε Lishogi Δωρητής';

  @override
  String perfStatPerfStats(String param) {
    return 'Στατιστικά $param';
  }

  @override
  String get perfStatViewTheGames => 'Προβολή παρτίδων';

  @override
  String get perfStatProvisional => 'προσωρινή';

  @override
  String get perfStatNotEnoughRatedGames => 'Δεν έχουν παιχτεί αρκετές παρτίδες με αξιολόγηση ώστε να υπάρξει αξιόπιστη αξιολόγηση.';

  @override
  String perfStatProgressOverLastXGames(String param) {
    return 'Εξέλιξη βάσει των τελευταίων $param παρτίδων:';
  }

  @override
  String perfStatRatingDeviation(String param) {
    return 'Απόκλιση αξιολόγησης: $param.';
  }

  @override
  String perfStatRatingDeviationHelp(String param) {
    return 'Μικρή τιμή σημαίνει ότι η αξιολόγηση είναι πιο σταθερή. Πάνω από $param, η αξιολόγηση θεωρείται προσωρινή.';
  }

  @override
  String get perfStatTotalGames => 'Σύνολο παρτίδων';

  @override
  String get perfStatRatedGames => 'Παρτίδες με αξιολόγηση';

  @override
  String get perfStatTournamentGames => 'Παρτίδες σε τουρνουά';

  @override
  String get perfStatBerserkedGames => 'Παρτίδες Berserked';

  @override
  String get perfStatTimeSpentPlaying => 'Χρόνος που διατέθηκε παίζοντας';

  @override
  String get perfStatAverageOpponent => 'Μέση αξιολόγηση αντιπάλων';

  @override
  String get perfStatVictories => 'Νίκες';

  @override
  String get perfStatDefeats => 'Ήττες';

  @override
  String get perfStatDisconnections => 'Αποσυνδέσεις';

  @override
  String get perfStatNotEnoughGames => 'Δεν έχουν παιχτεί αρκετές παρτίδες';

  @override
  String perfStatHighestRating(String param) {
    return 'Υψηλότερη αξιολόγηση: $param';
  }

  @override
  String perfStatLowestRating(String param) {
    return 'Χαμηλότερη αξιολόγηση: $param';
  }

  @override
  String perfStatFromXToY(String param1, String param2) {
    return 'από $param1 έως $param2';
  }

  @override
  String get perfStatWinningStreak => 'Νίκες σερί';

  @override
  String get perfStatLosingStreak => 'Ήττες σερί';

  @override
  String perfStatLongestStreak(String param) {
    return 'Μεγαλύτερο Σερί: $param';
  }

  @override
  String perfStatCurrentStreak(String param) {
    return 'Τρέχον σερί: $param';
  }

  @override
  String get perfStatBestRated => 'Καλύτερες αξιολογήσιμες νίκες';

  @override
  String get perfStatWorstRated => 'Χειρότερες αξιολογήσιμες ήττες';

  @override
  String get perfStatGamesInARow => 'Παιγμένες παρτίδες στη σειρά';

  @override
  String get perfStatLessThanOneHour => 'Λιγότερο από μία ώρα μεταξύ των παρτίδων';

  @override
  String get perfStatMaxTimePlaying => 'Μέγιστη διάρκεια παίζοντας';

  @override
  String get perfStatNow => 'τώρα';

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
  String get preferencesPreferences => 'Προτιμήσεις';

  @override
  String get preferencesGameDisplay => 'Εμφάνιση παιχνιδιών';

  @override
  String get preferencesBoardLayout => 'Game board layout';

  @override
  String get preferencesDefaultBoardLayout => 'Default';

  @override
  String get preferencesClearHands => 'Hide ghosts of pieces in hand';

  @override
  String get preferencesHandsBackground => 'Show background behind pieces in hand';

  @override
  String get preferencesPieceAnimation => 'Κίνηση πιονιών';

  @override
  String get preferencesBoardHighlightsLastDests => 'Board highlights - last move/drop';

  @override
  String get preferencesBoardHighlightsCheck => 'Board highlights - check';

  @override
  String get preferencesPieceDestinations => 'Προορισμοί κομματιών (έγκυρες κινήσεις και προκινήσεις)';

  @override
  String get preferencesDropDestinations => 'Drop destinations (valid drops and predrops)';

  @override
  String get preferencesBoardCoordinates => 'Συντεταγμένες σκακιέρας (A-H, 1-8)';

  @override
  String get preferencesMoveListWhilePlaying => 'Λίστα κινήσεων κατά τη διάρκεια της παρτίδας';

  @override
  String get preferencesColorName => 'Name used for individual players';

  @override
  String get preferencesDisplayTouchSquareOverlay => 'Square highlight overlay on touch devices';

  @override
  String get preferencesZenMode => 'Λειτουργία Zεν';

  @override
  String get preferencesDisplayBoardResizeHandle => 'Εμφάνιση χειριστηρίου αλλαγής μεγέθους σκακιέρας';

  @override
  String get preferencesOnlyOnInitialPosition => 'Μόνο στην αρχική διάταξη';

  @override
  String get preferencesShogiClock => 'Shogi clock';

  @override
  String get preferencesTenthsOfSeconds => 'Δέκατα του δευτερολέπτου';

  @override
  String get preferencesWhenTimeRemainingLessThanTenSeconds => 'Όταν απομένουν < 10 δευτερόλεπτα';

  @override
  String get preferencesSoundWhenTimeGetsCritical => 'Ηχητική ειδοποίηση όταν ο χρόνος γίνεται κρίσιμος';

  @override
  String get preferencesGiveMoreTime => 'Προσθέστε περισσότερο χρόνο';

  @override
  String get preferencesGameBehavior => 'Συμπεριφορά παιχνιδιού';

  @override
  String get preferencesHowDoYouMovePieces => 'Πώς θέλετε να μετακινείτε τα κομμάτια;';

  @override
  String get preferencesClickTwoSquares => 'Κάνοντας κλικ στα δύο τετράγωνα';

  @override
  String get preferencesDragPiece => 'Σέρνοντας ένα πιόνι';

  @override
  String get preferencesBothClicksAndDrag => 'Και τα δύο';

  @override
  String get preferencesPremovesPlayingDuringOpponentTurn => 'Προκινήσεις (παιγμένες κατά τον χρόνο σκέψης του αντιπάλου)';

  @override
  String get preferencesTakebacksWithOpponentApproval => 'Ανακλήσεις (με έγκριση του αντιπάλου)';

  @override
  String get preferencesInCasualGamesOnly => 'Μόνο σε φιλικά παιχνίδια';

  @override
  String get preferencesMoveConfirmation => 'Επιβεβαίωση κίνησης';

  @override
  String get preferencesInCorrespondenceGames => 'Στις παρτίδες δι\' αλληλογραφίας';

  @override
  String get preferencesCorrespondenceAndUnlimited => 'Δι\' αλληλογραφίας και απεριορίστου χρόνου';

  @override
  String get preferencesConfirmResignationAndDrawOffers => 'Επιβεβαίωση παραίτησης και προσφοράς ισοπαλίας';

  @override
  String get preferencesInputMovesWithTheKeyboard => 'Κάντε κινήσεις με το πληκτρολόγιο';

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
  String get preferencesYourPreferencesHaveBeenSaved => 'Οι προτιμήσεις σας αποθηκεύτηκαν.';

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
      one: 'Played $count time',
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
  String get searchSearch => 'Αναζήτηση';

  @override
  String get settingsSettings => 'Επιλογές';

  @override
  String get settingsCloseAccount => 'Κλείσιμο λογαριασμού';

  @override
  String get settingsClosingIsDefinitive => 'Η Απενεργοποίηση είναι οριστική. Δεν υπάρχει τρόπος ανάκλησης. Είστε σίγουρος;';

  @override
  String get settingsCantOpenSimilarAccount => 'Δεν θα σας επιτραπεί η δημιουργία νέου λογαριασμού με το ίδιο όνομα, ακόμα και αν οι χαρακτήρες σε κεφαλαία-μικρά είναι διαφορετικοί.';

  @override
  String get settingsChangedMindDoNotCloseAccount => 'Άλλαξα γνώμη, μην κλείσετε τον λογαριασμό μου';

  @override
  String get settingsCloseAccountExplanation => 'Είστε σίγουροι για την απενεργοποίηση του λογαριασμού σας; Η απενεργοποίηση είναι μια μόνιμη απόφαση. ΠΟΤΕ ΞΑΝΑ δεν θα μπορέσετε να συνδεθείτε.';

  @override
  String get settingsThisAccountIsClosed => 'Αυτός ο λογαριασμός έχει κλείσει.';

  @override
  String get shogi => 'Shogi';

  @override
  String get playWithAFriend => 'Παίξτε με έναν φίλο';

  @override
  String get playWithTheMachine => 'Παίξτε με τον υπολογιστή';

  @override
  String get playOtherPlayers => 'Play other players';

  @override
  String get toInviteSomeoneToPlayGiveThisUrl => 'Για να προσκαλέσετε κάποιον σε ένα παιχνίδι, στείλτε του αυτήν τη διεύθυνση';

  @override
  String get gameOver => 'Τέλος παιχνιδιού';

  @override
  String get waitingForOpponent => 'Αναμονή για αντίπαλο';

  @override
  String get waiting => 'Αναμονή';

  @override
  String get yourTurn => 'Η σειρά σας';

  @override
  String defeatedAiNameAiLevel(String param1, String param2) {
    return 'Defeated $param1 level $param2';
  }

  @override
  String get level => 'Επίπεδο';

  @override
  String levelX(String param) {
    return 'Level $param';
  }

  @override
  String get toggleTheChat => 'Εναλλαγή προβολής της συνομιλίας';

  @override
  String get chat => 'Συνομιλία';

  @override
  String get page => 'Page';

  @override
  String get resign => 'Παραίτηση';

  @override
  String get checkmate => 'Ματ';

  @override
  String get stalemate => 'Πατ';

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
  String get white => 'Λευκά';

  @override
  String get sente => 'Sente';

  @override
  String get black => 'Μαύρα';

  @override
  String get shitate => 'Shitate';

  @override
  String get uwate => 'Uwate';

  @override
  String get randomColor => 'Τυχαίο χρώμα';

  @override
  String get createAGame => 'Δημιουργήστε παιχνίδι';

  @override
  String xIsVictorious(String param) {
    return '$param is victorious';
  }

  @override
  String youPlayAsX(String param) {
    return 'You play as $param';
  }

  @override
  String get itsYourTurn => 'Είναι η σειρά σας!';

  @override
  String get cheatDetected => 'Cheat Detected';

  @override
  String get newOpponent => 'Νέος αντίπαλος';

  @override
  String get yourOpponentWantsToPlayANewGameWithYou => 'Ο αντίπαλος θέλει να παίξει νέο παιχνίδι μαζί σας';

  @override
  String get joinTheGame => 'Λάβετε μέρος στο παιχνίδι';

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
  String get opponentLeftChoices => 'Ο αντίπαλος σας έφυγε από το παιχνίδι. Μπορείτε να ισχυρισθείτε νίκη, ισοπαλία, ή να περιμένετε.';

  @override
  String get forceResignation => 'Ισχυριστείτε νίκη';

  @override
  String get forceDraw => 'Δηλώστε ισοπαλία';

  @override
  String get talkInChat => 'Παρακαλούμε να είστε ευγενικοί στη συνομιλία!';

  @override
  String get playersCannotSeeMessagesDuringGame => 'Players cannot see your messages during the game!';

  @override
  String get noTeamAdsInChat => 'Please don\'t advertise teams in the chat.';

  @override
  String get voiceChat => 'Voice chat';

  @override
  String get theFirstPersonToComeOnThisUrlWillPlayWithYou => 'Ο πρώτος που θα επισκεφθεί αυτήν τη διεύθυνση θα παίξει μαζί σας.';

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
  String get requestAComputerAnalysis => 'Ζητήστε ανάλυση υπολογιστή';

  @override
  String get computerAnalysis => 'Ανάλυση υπολογιστή';

  @override
  String get computerAnalysisAvailable => 'Ανάλυση υπολογιστή διαθέσιμη';

  @override
  String get analysis => 'Σκακιέρα ανάλυσης';

  @override
  String get analysisDescription => 'Analyse shogi positions and variations on an interactive shogi board';

  @override
  String depthX(String param) {
    return '$param βάθος';
  }

  @override
  String get serverAnalysis => 'Server analysis';

  @override
  String get usingServerAnalysis => 'Ανάλυση διακομιστή';

  @override
  String get loadingEngine => 'Εκκίνηση μηχανής ...';

  @override
  String get engineFailedToLoad => 'Engine failed to load';

  @override
  String get cloudAnalysis => 'Ανάλυση σε νέφος';

  @override
  String get localAnalysis => 'Local analysis';

  @override
  String get goDeeper => 'Βαθύτερα';

  @override
  String get showThreat => 'Εμφάνιση απειλής';

  @override
  String get inLocalBrowser => 'σε τοπικό περιηγητή';

  @override
  String get toggleLocalEvaluation => 'Εναλλαγή τοπικής αξιολόγησης';

  @override
  String get promoteVariation => 'Προώθηση παραλλαγής';

  @override
  String get makeMainLine => 'Δημιουργήστε κύρια γραμμή';

  @override
  String get deleteFromHere => 'Διαγραφή από εδώ';

  @override
  String get forceVariation => 'Θέσε σε βαριάντα';

  @override
  String get move => 'Κίνηση';

  @override
  String get capture => 'Πιάσιμο';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get unknown => 'Άγνωστο';

  @override
  String averageRatingX(String param) {
    return 'Μέση βαθμολογία: $param';
  }

  @override
  String get noGameFound => 'Δεν βρέθηκε παρτίδα';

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
  String get delete => 'Διαγραφή';

  @override
  String get deleteThisImportedGame => 'Διαγραφή εισηγμένης παρτίδας;';

  @override
  String get replayMode => 'Επανάληψη';

  @override
  String get realtimeReplay => 'Σε πραγματικό χρόνο';

  @override
  String get byCPL => 'Με CPL';

  @override
  String get bestMoveArrow => 'Βέλτιστη κίνηση βέλους';

  @override
  String get evaluationGauge => 'Δείκτης αξιολόγησης';

  @override
  String get multipleLines => 'Πολλαπλές γραμμές';

  @override
  String get cpus => 'CPUs';

  @override
  String get memory => 'Μνήμη';

  @override
  String get infiniteAnalysis => 'Άπειρη ανάλυση';

  @override
  String get removesTheDepthLimit => 'Καταργεί το όριο βάθους και κρατά τον υπολογιστή σας ζεστό';

  @override
  String get blunder => 'Σοβαρό σφάλμα';

  @override
  String get blunders => 'Σοβαρά λάθη';

  @override
  String get mistake => 'Λάθος';

  @override
  String get mistakes => 'Λάθη';

  @override
  String get inaccuracy => 'Ανακρίβεια';

  @override
  String get inaccuracies => 'Ανακρίβειες';

  @override
  String get moveTimes => 'Χρόνοι κινήσεων';

  @override
  String get flipBoard => 'Περιστροφή σκακιέρας';

  @override
  String get offerDraw => 'Προσφορά ισοπαλίας';

  @override
  String get offerAdjournment => 'Offer adjournment';

  @override
  String get offerResumption => 'Offer resumption';

  @override
  String get acceptResumption => 'Accept resumption';

  @override
  String get draw => 'Ισοπαλία';

  @override
  String get gameAdjourned => 'Game was adjourned';

  @override
  String get gameResumed => 'Game was resumed';

  @override
  String get currentGames => 'Παιχνίδια σε εξέλιξη';

  @override
  String get viewInFullSize => 'Προβολή σε πλήρες μέγεθος';

  @override
  String get logOut => 'Έξοδος';

  @override
  String get signIn => 'Είσοδος';

  @override
  String get youNeedAnAccountToDoThat => 'Χρειάζεστε λογαριασμό για να το κάνετε αυτό';

  @override
  String get signUp => 'Εγγραφή';

  @override
  String get computersAreNotAllowedToPlay => 'Δεν επιτρέπουμε στους υπολογιστές και παίκτες με υποβοήθηση υπολογιστή να παίζουν στο Lishogi. Παρακαλούμε μη δεχτείτε βοήθεια από σκακιστικούς υπολογιστές, βάσεις δεδομένων ή άλλους παίκτες όσο παίζετε εδώ. Επίσης σημειώστε πως αποθαρρύνουμε την δημιουργία πολλών λογαριασμών και υπερβολή σε αυτό θα καταλήξει σε αποκλεισμό.';

  @override
  String get games => 'Παιχνίδια';

  @override
  String get forum => 'Φόρουμ';

  @override
  String get forumDescription => 'Shogi discussions and feedback about Lishogi development';

  @override
  String xPostedInForumY(String param1, String param2) {
    return 'Ο χρήστης $param1 έγραψε στη συζήτηση $param2';
  }

  @override
  String get latestForumPosts => 'Τελευταίες δημοσιεύσεις στο φόρουμ';

  @override
  String get players => 'Παίκτες';

  @override
  String get friends => 'Φίλοι';

  @override
  String get discussions => 'Συζητήσεις';

  @override
  String get today => 'Σήμερα';

  @override
  String get yesterday => 'Χθες';

  @override
  String get minutesPerSide => 'Λεπτά ανά πλευρά';

  @override
  String get variant => 'Εκδοχή';

  @override
  String get variants => 'Εκδοχές';

  @override
  String get timeControl => 'Χρονόμετρο';

  @override
  String get realTime => 'Πραγματικού χρόνου';

  @override
  String get correspondence => 'Αλληλογραφία';

  @override
  String get daysPerTurn => 'Ημέρες ανά κίνηση';

  @override
  String get oneDay => 'Μία ημέρα';

  @override
  String get time => 'Χρόνος';

  @override
  String get rating => 'Βαθμολογία';

  @override
  String get ratingStats => 'Στατιστικές βαθμολογίας';

  @override
  String get username => 'Όνομα χρήστη';

  @override
  String get usernameOrEmail => 'Όνομα χρήστη ή ηλ. ταχυδρομείο';

  @override
  String get changeUsername => 'Αλλαγή ονόματος του χρήστη';

  @override
  String get changeUsernameNotSame => 'Μόνο η αλλαγή χαρακτήρων σε μικρά-κεφαλαία επιτρέπεται. Για παράδειγμα \"johndoe\" σε \"JohnDoe\".';

  @override
  String get changeUsernameDescription => 'Αλλαγή ονόματος χρήστη. Μπορεί να γίνει μόνο μία φορά και μόνο η αλλαγή χαρακτήρων σε μικρά-κεφαλαία στο όνομα χρήστη επιτρέπεται.';

  @override
  String get password => 'Κωδικός';

  @override
  String get changePassword => 'Αλλάξτε κωδικό';

  @override
  String get changeEmail => 'Αλλαγή ηλ. ταχυδρομείου';

  @override
  String get email => 'Ηλ. ταχυδρομείο';

  @override
  String get passwordReset => 'Επαναφορά κωδικού';

  @override
  String get loginByEmail => 'Log in by email';

  @override
  String get rank => 'Κατάταξη';

  @override
  String get rankGrade => 'Rank';

  @override
  String rankX(String param) {
    return 'Κατάταξη: $param';
  }

  @override
  String get gamesPlayed => 'Παιγμένα παιχνίδια';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get start => 'Start';

  @override
  String get timeOut => 'Τέλος χρόνου';

  @override
  String get drawOfferSent => 'Πρόταση ισοπαλίας εστάλη';

  @override
  String get drawOfferAccepted => 'Πρόταση ισοπαλίας αποδεκτή';

  @override
  String get drawOfferCanceled => 'Πρόταση ισοπαλίας ακυρώθηκε';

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
  String get yourOpponentOffersADraw => 'Ο αντίπαλος σας προτείνει ισοπαλία';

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
  String get accept => 'Αποδοχή';

  @override
  String get decline => 'Άρνηση';

  @override
  String get playingRightNow => 'Παιχνίδι σε εξέλιξη τώρα';

  @override
  String get eventInProgress => 'Σε εξέλιξη τώρα';

  @override
  String get finished => 'Ολοκληρωμένα';

  @override
  String finishesX(String param) {
    return 'τελειώνει $param';
  }

  @override
  String get abortGame => 'Εγκαταλείψτε το παιχνίδι';

  @override
  String get gameAborted => 'Παιχνίδι εγκατελήφθη';

  @override
  String get rules => 'Rules';

  @override
  String get standard => 'Κανονικό';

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
  String get unlimited => 'Απεριόριστου χρόνου';

  @override
  String get mode => 'Ρύθμιση';

  @override
  String get casual => 'Φιλικό';

  @override
  String get rated => 'Βαθμολογημένο';

  @override
  String get casualTournament => 'Φιλικό';

  @override
  String get ratedTournament => 'Βαθμολογημένo';

  @override
  String get rematch => 'Ξαναπαίξτε';

  @override
  String get rematchOfferSent => 'Πρόταση επανάληψης εστάλη';

  @override
  String get rematchOfferAccepted => 'Πρόταση επανάληψης αποδεκτή';

  @override
  String get rematchOfferCanceled => 'Πρόταση επανάληψης ακυρώθηκε';

  @override
  String get rematchOfferDeclined => 'Πρόταση επανάληψης απερρίφθη';

  @override
  String get viewRematch => 'Δείτε την επανάληψη';

  @override
  String get confirmMove => 'Επιβεβαίωση κίνησης';

  @override
  String get play => 'Παίξτε';

  @override
  String get inbox => 'Εισερχόμενα';

  @override
  String get streamerManager => 'Streamer manager';

  @override
  String get coachManager => 'Coach manager';

  @override
  String get chatRoom => 'Ζωντανή συζήτηση';

  @override
  String get loginToChat => 'Συνδεθείτε για να μιλήσετε';

  @override
  String get youHaveBeenTimedOut => 'Έχετε αποσυνδεθεί.';

  @override
  String get composeMessage => 'Σύνθεση μηνύματος';

  @override
  String get subject => 'Θέμα';

  @override
  String get send => 'Αποστολή';

  @override
  String get incrementInSeconds => 'Προσαύξηση σε δευτερόλεπτα';

  @override
  String get byoyomiInSeconds => 'Byoyomi in seconds';

  @override
  String get numberOfPeriods => 'Number of periods';

  @override
  String get freeOnlineShogi => 'Free Online Shogi';

  @override
  String get exportGames => 'Εξαγωγή παιχνιδιών';

  @override
  String get export => 'Export';

  @override
  String get ratingRange => 'Εμβέλεια βαθμολογίας';

  @override
  String get thisAccountViolatedTos => 'Αυτός ο λογαριασμός παραβαίνει τους Όρους Χρήσης του Lishogi';

  @override
  String get proposeATakeback => 'Προσφέρετε ανάκληση της προηγούμενης κίνησης';

  @override
  String get takebackPropositionSent => 'Προσφορά ανάκλησης κίνησης εστάλη';

  @override
  String get takebackPropositionDeclined => 'Προσφορά ανάκλησης κίνησης  μη αποδεκτή';

  @override
  String get takebackPropositionAccepted => 'Προσφορά ακύρωσης κίνησης αποδεκτή';

  @override
  String get takebackPropositionCanceled => 'Προσφορά ακύρωσης κίνησης ακυρώθηκε';

  @override
  String get yourOpponentProposesATakeback => 'Ο αντίπαλος σας πρότεινε ακύρωση της τελευταίας κίνησης';

  @override
  String get bookmarkThisGame => 'Προσθέστε σελιδοδείκτη για αυτό το παιχνίδι';

  @override
  String get tournament => 'Πρωτάθλημα';

  @override
  String get tournamentLeaderboard => 'Tournament leaderboard';

  @override
  String get tournaments => 'Πρωταθλήματα';

  @override
  String get myTournaments => 'My tournaments';

  @override
  String get tournamentPoints => 'Πόντοι από πρωταθλήματα';

  @override
  String get viewTournament => 'Παρακολούθηση πρωταθλήματος';

  @override
  String get backToTournament => 'Επιστροφή στο πρωτάθλημα';

  @override
  String get thematic => 'Θεματικό';

  @override
  String yourPerfRatingIsProvisional(String param) {
    return 'Η $param βαθμολογία σας είναι προσωρινή';
  }

  @override
  String yourPerfRatingIsTooHigh(String param1, String param2) {
    return 'Η $param1 βαθμολογία σας ($param2) είναι πολύ υψηλή';
  }

  @override
  String yourTopWeeklyPerfRatingIsTooHigh(String param1, String param2) {
    return 'Η κορυφαία εβδομαδιαία $param1 βαθμολογία σας ($param2) είναι πολύ υψηλή';
  }

  @override
  String yourPerfRatingIsTooLow(String param1, String param2) {
    return 'Η $param1 βαθμολογία σας ($param2) είναι πολύ χαμηλή';
  }

  @override
  String ratedMoreThanInPerf(String param1, String param2) {
    return 'Βαθμολογημένο ≥ $param1 στο $param2';
  }

  @override
  String ratedLessThanInPerf(String param1, String param2) {
    return 'Βαθμολογημένο ≤ $param1 στο $param2';
  }

  @override
  String mustBeInTeam(String param) {
    return 'Πρέπει να είστε στην ομάδα $param';
  }

  @override
  String youAreNotInTeam(String param) {
    return 'Δεν είστε στην ομάδα $param';
  }

  @override
  String get backToGame => 'Επιστρέψτε στο παιχνίδι';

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
    return 'Ο $param1 έθεσε συμμετοχή στην ομάδα $param2';
  }

  @override
  String xCreatedTeamY(String param1, String param2) {
    return 'Ο $param1 δημιούργησε την ομάδα $param2';
  }

  @override
  String xStartedStreaming(String param) {
    return '$param ξεκίνησε να μεταδίδει';
  }

  @override
  String get averageElo => 'Μέσος όρος βαθμολογίας';

  @override
  String get location => 'Τοποθεσία';

  @override
  String get filterGames => 'Φίλτρο παιχνιδιών';

  @override
  String get reset => 'Επαναφορά';

  @override
  String get apply => 'Εφαρμογή';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get leaderboard => 'Πίνακας βαθμολογίας';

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
  String get fromPosition => 'Από συγκεκριμένη θέση';

  @override
  String get continueFromHere => 'Συνέχεια από εδώ';

  @override
  String get toStudy => 'Μελέτη';

  @override
  String get importGame => 'Εισαγωγή παιχνιδιού';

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
  String get clickOnTheBoardToMakeYourMove => 'Κάνετε κλικ στη σκακιέρα για να κινήσετε τα πιόνια και να αποδείξετε πως είστε άνθρωπος.';

  @override
  String get captcha_fail => 'Please solve the shogi captcha.';

  @override
  String get notACheckmate => 'Δεν είναι ματ';

  @override
  String xCheckmatesInOneMove(String param) {
    return '$param to checkmate in one move';
  }

  @override
  String get retry => 'Επανάληψη';

  @override
  String get reconnecting => 'Επανασύνδεση';

  @override
  String get noFriendsOnline => 'Δεν υπάρχουν συνδεδεμένοι φίλοι';

  @override
  String get favoriteOpponents => 'Αγαπημένοι αντίπαλοι';

  @override
  String get follow => 'Ακολουθήστε';

  @override
  String get following => 'Ακολουθείτε';

  @override
  String get followingList => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get allYouFollow => 'All players you follow';

  @override
  String get unfollow => 'Κατάργηση παρακολούθησης';

  @override
  String get block => 'Αποκλείστε';

  @override
  String get blocked => 'Αποκλεισμένος';

  @override
  String get unblock => 'Κατάργηση απόκλεισης';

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
    return 'Ο $param1 άρχισε να ακολουθεί τον $param2';
  }

  @override
  String get more => 'Περισσότερα';

  @override
  String get memberSince => 'Μέλος από τις';

  @override
  String lastSeenActive(String param) {
    return 'Τελευταία είσοδος $param';
  }

  @override
  String get challengeToPlay => 'Προκαλέστε σε παιχνίδι';

  @override
  String get viewChallenge => 'View challenge';

  @override
  String get noChallenges => 'No challenges';

  @override
  String get player => 'Παίκτης';

  @override
  String get list => 'Κατάλογος';

  @override
  String get graph => 'Διάγραμμα';

  @override
  String get openTournaments => 'Ανοικτά πρωταθλήματα';

  @override
  String get duration => 'Διάρκεια';

  @override
  String get winner => 'Νικητής';

  @override
  String get standing => 'Κατάταξη';

  @override
  String get createANewTournament => 'Δημιουργήστε νέο πρωτάθλημα';

  @override
  String get tournamentCalendar => 'Ημερολόγιο τουρνουά';

  @override
  String get conditionOfEntry => 'Προϋπόθεση εισόδου:';

  @override
  String get advancedSettings => 'Ρυθμίσεις για προχωρημένους';

  @override
  String get safeTournamentName => 'Διαλέξτε ένα πολύ ασφαλές όνομα για το τουρνουά.';

  @override
  String get inappropriateNameWarning => 'Οτιδήποτε ακόμα και ελάχιστα ακατάλληλο μπορεί να κλείσει τον λογαριασμό σας.';

  @override
  String get emptyTournamentAnimalName => 'Leave empty to name the tournament after a random animal.';

  @override
  String get makePrivateTournament => 'Κάντε το τουρνουά ιδιωτικό, και περιορίστε την πρόσβαση με κωδικό';

  @override
  String get join => 'Συμμετοχή';

  @override
  String get askToJoin => 'Ask to join';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get pause => 'Pause';

  @override
  String get denied => 'Denied';

  @override
  String get withdraw => 'Απόσυρση';

  @override
  String get points => 'Πόντοι';

  @override
  String get wins => 'Νίκες';

  @override
  String get losses => 'Ήττες';

  @override
  String get tournamentPairingsAreNowClosed => 'Οι αντιστοιχίσεις του πρωταθλήματος έχουν κλείσει.';

  @override
  String standByX(String param) {
    return 'Αναμένετε $param, αντιστοίχιση παικτών, ετοιμαστείτε!';
  }

  @override
  String get waitingForPlayersToPair => 'Waiting for more players to start pairing...';

  @override
  String get youArePlaying => 'Παίζετε τώρα!';

  @override
  String get winRate => 'Ποσοστό νικών';

  @override
  String get berserkRate => 'Ποσοστό berserk';

  @override
  String get performance => 'Επίδοση';

  @override
  String get tournamentComplete => 'Το πρωτάθλημα ολοκληρώθηκε';

  @override
  String get movesPlayed => 'Παιγμένες κινήσεις';

  @override
  String xWins(String param) {
    return '$param wins';
  }

  @override
  String get draws => 'Ισοπαλίες';

  @override
  String get averageOpponent => 'Μέση βαθμολογία αντιπάλων';

  @override
  String get boardEditor => 'Προετοιμαστής σκακιέρας';

  @override
  String get editorDescription => 'Load shogi positions or create your own shogi position on a shogi board editor';

  @override
  String get handicaps => 'Handicaps';

  @override
  String get handicap => 'Handicap';

  @override
  String get startPosition => 'Αρχική διάταξη';

  @override
  String get clearBoard => 'Εκκαθάριση σκακιέρας';

  @override
  String fillXHand(String param) {
    return 'Fill hand of $param';
  }

  @override
  String get isPrivate => 'Ιδιωτικό';

  @override
  String reportXToModerators(String param) {
    return 'Αναφέρετε τον $param στο προσωπικό';
  }

  @override
  String gameCompletionRate(String param) {
    return 'Ποσοστό ολοκλήρωσης παιχνιδιών: $param';
  }

  @override
  String get profile => 'Προφίλ';

  @override
  String get editProfile => 'Επεξεργασία προφίλ';

  @override
  String get firstName => 'Όνομα';

  @override
  String get lastName => 'Επώνυμο';

  @override
  String get biography => 'Βιογραφικό';

  @override
  String get country => 'Χώρα';

  @override
  String get socialMediaLinks => 'Σύνδεσμοι κοινωνικών μέσων';

  @override
  String get watchLishogiTV => 'Watch Lishogi TV';

  @override
  String get watchLishogiTVDescription => 'Sit back, relax, and watch the best Lishogi players compete on Lishogi TV';

  @override
  String get previouslyOnLishogiTV => 'Previously on Lishogi TV';

  @override
  String get onlinePlayers => 'Συνδεδεμένοι παίκτες';

  @override
  String get onlineBots => 'Online bots';

  @override
  String get activePlayers => 'Ενεργοί παίκτες';

  @override
  String get bewareTheGameIsRatedButHasNoClock => 'Προσοχή, το παιχνίδι βαθμολογείται αλλά του λείπει ρολόι!';

  @override
  String get goodMove => 'Καλή κίνηση';

  @override
  String get brilliantMove => 'Brilliant move';

  @override
  String get bestMove => 'Καλύτερη κίνηση!';

  @override
  String get success => 'Επιτυχία';

  @override
  String get thankYou => 'Ευχαριστούμε!';

  @override
  String fromGameLink(String param) {
    return 'Από το παιχνίδι $param';
  }

  @override
  String get automaticallyProceedToNextGameAfterMoving => 'Προχωρήστε αυτόματα στο επόμενο παιχνίδι μετά την κίνηση';

  @override
  String get autoSwitch => 'Αυτόματη εναλλαγή';

  @override
  String get puzzles => 'Γρίφοι';

  @override
  String get reportPuzzle => 'Report puzzle';

  @override
  String get reportPuzzleReason => 'Why should the puzzle be removed?';

  @override
  String get tournamentWinners => 'Νικητές πρωταθλημάτων';

  @override
  String get name => 'Ονομασία';

  @override
  String get description => 'Περιγραφή';

  @override
  String get no => 'Όχι';

  @override
  String get yes => 'Ναι';

  @override
  String get help => 'Βοήθεια:';

  @override
  String get createANewTopic => 'Δημιουργήστε καινούριο θέμα';

  @override
  String get yourTeamBoards => 'Your team boards';

  @override
  String get topics => 'Θέματα';

  @override
  String get posts => 'Δημοσιεύσεις';

  @override
  String get lastPost => 'Τελευταία δημοσίευση';

  @override
  String get replies => 'Απαντήσεις';

  @override
  String get replyToThisTopic => 'Απαντήστε σε αυτό το θέμα';

  @override
  String get reply => 'Απάντηση';

  @override
  String get message => 'Μήνυμα';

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
  String get createTheTopic => 'Δημιουργήστε θέμα';

  @override
  String get reportAUser => 'Αναφορά χρήστη';

  @override
  String get user => 'Χρήστης';

  @override
  String get reason => 'Αιτία';

  @override
  String get whatIsIheMatter => 'Τι τρέχει;';

  @override
  String get cheat => 'Απάτη';

  @override
  String get insult => 'Προσβολή';

  @override
  String get troll => 'Εμπαιγμός';

  @override
  String get other => 'Άλλο';

  @override
  String get reportDescriptionHelp => 'Κάντε επικόλληση τον σύνδεσμο για το παιχνίδι(α) και εξηγήστε τι είναι παράξενο στη συμπεριφορά του χρήστη. Μην πείτε απλά «επειδή κλέβει», πείτε μας πως καταλήξατε σε αυτό το συμπέρασμα. Η αναφορά σας θα επεξεργαστεί πιο γρήγορα αν είναι γραμμένη στα αγγλικά.';

  @override
  String get error_provideOneCheatedGameLink => 'Καταχωρίστε τουλάχιστον έναν σύνδεσμο σε ένα παιχνίδι εξαπάτησης.';

  @override
  String by(String param) {
    return 'από τον $param';
  }

  @override
  String get thisTopicIsNowClosed => 'Το θέμα έχει κλείσει.';

  @override
  String get notes => 'Σημειώσεις';

  @override
  String get typePrivateNotesHere => 'Γράψτε εδώ τις προσωπικές σας σημειώσεις';

  @override
  String get writeAPrivateNoteAboutThisUser => 'Write a private note about this user';

  @override
  String get noNoteYet => 'No note yet';

  @override
  String get invalidUsernameOrPassword => 'Άκυρο όνομα χρήστη ή κωδικός';

  @override
  String get incorrectPassword => 'Εσφαλμένος κωδικός';

  @override
  String get invalidAuthenticationCode => 'Μη έγκυρος κωδικός επαλήθευσης';

  @override
  String get emailMeALink => 'Στείλτε μου σύνδεσμο μέσω ηλ. ταχυδρομείου';

  @override
  String get currentPassword => 'Κωδικός σε ισχύ';

  @override
  String get newPassword => 'Νέος κωδικός';

  @override
  String get newPasswordAgain => 'Νέος κωδικός (επαλήθευση)';

  @override
  String get clockInitialTime => 'Ρολόι αρχικός χρόνος';

  @override
  String get clockIncrement => 'Ρολόι προσαύξηση';

  @override
  String get clockByoyomi => 'Clock byoyomi';

  @override
  String get privacy => 'Απόρρητο';

  @override
  String get letOtherPlayersFollowYou => 'Επιτρέψτε σε άλλους παίκτες να σας ακολουθούν';

  @override
  String get letOtherPlayersChallengeYou => 'Επιτρέψτε σε άλλους παίκτες να σας προκαλούν σε παιχνίδι';

  @override
  String get letOtherPlayersInviteYouToStudy => 'Επιτρέψτε σε άλλους παίκτες να σας προσκαλούν σε μελέτη';

  @override
  String get sound => 'Ήχος';

  @override
  String get none => 'Καθόλου';

  @override
  String get fast => 'Γρήγορη';

  @override
  String get normal => 'Κανονική';

  @override
  String get slow => 'Αργή';

  @override
  String get compact => 'Compact';

  @override
  String get insideTheBoard => 'Μέσα στη σκακιέρα';

  @override
  String get outsideTheBoard => 'Εκτός της σκακιέρας';

  @override
  String get edgeOfTheBoard => 'Edge of the board';

  @override
  String get onSlowGames => 'Σε αργά παιχνίδια';

  @override
  String get always => 'Πάντα';

  @override
  String get never => 'Ποτέ';

  @override
  String xCompetesInY(String param1, String param2) {
    return 'Ο χρήστης $param1 ανταγωνίζεται στο $param2';
  }

  @override
  String get victory => 'Επιτυχία';

  @override
  String get youWon => 'You won';

  @override
  String get defeat => 'Ήττα';

  @override
  String get youLost => 'You lost';

  @override
  String xVsY(String param1, String param2) {
    return '$param1 vs $param2';
  }

  @override
  String victoryVsYInZ(String param1, String param2, String param3) {
    return '$param1 εναντίον $param2 σε $param3';
  }

  @override
  String defeatVsYInZ(String param1, String param2, String param3) {
    return '$param1 εναντίον $param2 σε $param3';
  }

  @override
  String drawVsYInZ(String param1, String param2, String param3) {
    return '$param1 εναντίον $param2 σε $param3';
  }

  @override
  String get timeline => 'Χρονολόγιο';

  @override
  String get starting => 'Αρχίζει:';

  @override
  String get ending => 'Ending:';

  @override
  String get allInformationIsPublicAndOptional => 'Όλες οι πληροφορίες είναι δημόσιες και προαιρετικές.';

  @override
  String get biographyDescription => 'Talk about yourself, your interests, what you like in shogi, your favourite openings, players, ...';

  @override
  String get listBlockedPlayers => 'Κατάλογος παικτών που έχετε αποκλείσει';

  @override
  String get human => 'Άνθρωπος';

  @override
  String get bots => 'Bots';

  @override
  String get computer => 'Υπολογιστής';

  @override
  String get side => 'Πλευρά';

  @override
  String get clock => 'Χρόνος';

  @override
  String get opponent => 'Αντίπαλος';

  @override
  String get learnMenu => 'Εκμάθηση';

  @override
  String get studyMenu => 'Μελέτη';

  @override
  String get community => 'Κοινότητα';

  @override
  String get tools => 'Εργαλεία';

  @override
  String get increment => 'Προσαύξηση';

  @override
  String get byoyomi => 'Byoyomi';

  @override
  String get periods => 'Periods';

  @override
  String get error_required => 'Αυτό το πεδίο είναι υποχρεωτικό';

  @override
  String get error_email => 'Αυτή η διεύθυνση ηλ. ταχυδρομείου δεν ισχύει';

  @override
  String get error_email_acceptable => 'Αυτή η διεύθυνση ηλ. ταχυδρομείου δεν είναι αποδεκτή';

  @override
  String get error_email_unique => 'Αυτή η διεύθυνση ηλ. ταχυδρομείου χρησιμοποιείται ήδη';

  @override
  String get error_email_different => 'Έχετε αυτήν την διεύθυνση ήδη';

  @override
  String ifRatingIsPlusMinusX(String param) {
    return 'Εάν η βαθμολογία είναι ± $param';
  }

  @override
  String get onlyFriends => 'Μόνο φίλοι';

  @override
  String get menu => 'Κατάλογος';

  @override
  String tpTimeSpentPlaying(String param) {
    return 'Χρόνος που διατέθηκε παίζοντας: $param';
  }

  @override
  String get watchGames => 'Παρακολουθήστε παιχνίδια';

  @override
  String tpTimeSpentOnTV(String param) {
    return 'Χρόνος στην Τηλεόραση: $param';
  }

  @override
  String get watch => 'Παρακολουθήστε';

  @override
  String get streamersMenu => 'Streamers';

  @override
  String get webmasters => 'Διαχειριστές';

  @override
  String aboutX(String param) {
    return 'Σχετικά με $param';
  }

  @override
  String xIsAFreeYLibreOpenSourceShogiServer(String param1, String param2) {
    return '$param1 is a free ($param2), libre, no-ads, open source shogi server.';
  }

  @override
  String get really => 'πραγματικά';

  @override
  String get contribute => 'Συνεισφέρετε';

  @override
  String get termsOfService => 'Όροι χρήσης';

  @override
  String get sourceCode => 'Πηγαίος κώδικας';

  @override
  String get simultaneousExhibitions => 'Ταυτόχρονες εκθέσεις';

  @override
  String xSimul(String param) {
    return '$param simul';
  }

  @override
  String get simulComplete => 'Simul complete';

  @override
  String get backToSimul => 'Back to simul';

  @override
  String get host => 'Διοργανωτής';

  @override
  String hostColorX(String param) {
    return 'Χρώμα διοργανωτή: $param';
  }

  @override
  String get createdSimuls => 'Πρόσφατα δημιουργημένες εκθέσεις';

  @override
  String get hostANewSimul => 'Διοργάνωση νέας έκθεσης';

  @override
  String get yourPendingSimuls => 'Your pending simuls';

  @override
  String get noSimulFound => 'Έκθεση δεν ευρέθη';

  @override
  String get noSimulExplanation => 'Αυτή η ταυτόχρονη έκθεση δεν υπάρχει.';

  @override
  String get returnToSimulHomepage => 'Επιστροφή στην αρχική σελίδα ταυτοχρόνων εκθέσεων';

  @override
  String get aboutSimul => 'Οι ταυτόχρονες εκθέσεις αφορούν ένα μεμονωμένο παίκτη που αντιμετωπίζει αρκετούς παίκτες ταυτόχρονα.';

  @override
  String get aboutSimulImage => 'Από τους 50 αντιπάλους, ο Φίσερ κέρδισε 47 παιχνίδια, κατάφερε 2 ισοπαλίες και έχασε 1.';

  @override
  String get aboutSimulRealLife => 'Η έννοια προέρχεται από πραγματικά γεγονότα. Σε πραγματικούς χώρους, ο διοργανωτής της έκθεσης μετακινείται από τραπέζι σε τραπέζι για να παίξει μία και μόνο κίνηση.';

  @override
  String get aboutSimulRules => 'Όταν ξεκινήσει η έκθεση, κάθε παίκτης ξεκινά το παιχνίδι με τον διοργανωτή, ο οποίος έχει τα λευκά κομμάτια. Η διοργάνωση τελειώνει όταν όλα τα παιχνίδια ολοκληρωθούν.';

  @override
  String get aboutSimulSettings => 'Οι ταυτόχρονες εκθέσεις είναι πάντα αβαθμολόγητες. Οι επαναλήψεις, ανακλήσεις κινήσεων και προσθήκες επιπλέον χρόνου έχουν απενεργοποιηθεί.';

  @override
  String get whenCreateSimul => 'Όταν δημιουργείτε μία έκθεση, θα έχετε να παίξετε με αρκετούς παίκτες ταυτόχρονα.';

  @override
  String get simulVariantsHint => 'Εάν επιλέξετε διάφορες εκδοχές, κάθε παίκτης μπορεί να επιλέξει ποια θα παίξει.';

  @override
  String get simulClockHint => 'Ρολόι Φίσερ. Όσους περισσότερους παίκτες παίξετε, τόσο περισσότερο χρόνο ίσως χρειαστείτε.';

  @override
  String get simulAddExtraTime => 'Μπορείτε να προσθέσετε επιπλέον χρόνο στο ρολόι σας για να σας βοηθήσει στην έκθεση.';

  @override
  String get simulHostExtraTime => 'Παροχή επιπλέον χρόνου στο ρολόι';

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
  String get averageCentipawnLoss => 'Μέση απώλεια εκατοστοπιονιού';

  @override
  String get keyboardShortcuts => 'Συντομεύσεις πληκτρολογίου';

  @override
  String get keyMoveBackwardOrForward => 'μετακίνηση προς τα πίσω / προς τα εμπρός';

  @override
  String get keyGoToStartOrEnd => 'πηγαίνετε στην έναρξη / λήξη';

  @override
  String get keyShowOrHideComments => 'εμφάνιση / απόκρυψη σχολίων';

  @override
  String get keyEnterOrExitVariation => 'είσοδος / έξοδος εκδοχής';

  @override
  String get newTournament => 'Νέο πρωτάθλημα';

  @override
  String get tournamentHomeTitle => 'Shogi tournaments featuring various time controls and variants';

  @override
  String get tournamentHomeDescription => 'Play fast-paced shogi tournaments! Join an official scheduled tournament, or create your own. Bullet, Blitz, Classical and more options available for endless shogi fun.';

  @override
  String get tournamentNotFound => 'Πρωτάθλημα δεν ευρέθη';

  @override
  String get tournamentDoesNotExist => 'Αυτό το πρωτάθλημα δεν υπάρχει.';

  @override
  String get tournamentMayHaveBeenCanceled => 'Ίσως έχει ακυρωθεί, εάν όλοι οι παίκτες αποχώρησαν πριν το πρωτάθλημα ξεκινήσει.';

  @override
  String get returnToTournamentsHomepage => 'Επιστροφή στην αρχική σελίδα πρωταθλημάτων';

  @override
  String monthlyPerfTypeRatingDistribution(String param) {
    return 'Monthly $param rating distribution';
  }

  @override
  String yourPerfTypeRatingIsRating(String param1, String param2) {
    return 'Η βαθμολογία σας στο $param1 είναι $param2.';
  }

  @override
  String youAreBetterThanPercentOfPerfTypePlayers(String param1, String param2) {
    return 'Είστε καλύτεροι από $param1 των παικτών $param2.';
  }

  @override
  String userIsBetterThanPercentOfPerfTypePlayers(String param1, String param2, String param3) {
    return 'Ο/Η $param1 είναι καλύτερος/η από το $param2 των $param3 παικτών.';
  }

  @override
  String youDoNotHaveAnEstablishedPerfTypeRating(String param) {
    return 'Δεν έχετε μια καθιερωμένη βαθμολογία $param.';
  }

  @override
  String get yourRating => 'Η βαθμολογία σας';

  @override
  String get cumulative => 'Αθροιστικά';

  @override
  String get glicko2Rating => 'Βαθμολογία Glicko-2';

  @override
  String get checkYourEmail => 'Ελέγξτε το ηλ. ταχυδρομείο σας';

  @override
  String get weHaveSentYouAnEmailClickTheLink => 'Σας έχουμε στείλει ένα μήνυμα ηλ. ταχυδρομείου. Κάντε κλικ τον σύνδεσμο στο ηλ.ταχυδρομείο για να ενεργοποιήσετε τον λογαριασμό σας.';

  @override
  String get ifYourEmailMatchesWeHaveSentYouALink => 'If your email address matches an eligible account, we\'ve sent you an email with a link.';

  @override
  String get ifYouDoNotSeeTheEmailCheckOtherPlaces => 'Εάν δεν μπορείτε να δείτε το μήνυμα ηλ. ταχυδρομείου, ελέγξτε άλλες θέσεις που θα μπορούσε να είναι, όπως στα διαγραμμένα, ανεπιθύμητη αλληλογραφία, κοινωνικά, ή σε άλλους φακέλους.';

  @override
  String byRegisteringYouAgreeToBeBoundByOur(String param) {
    return 'Με την εγγραφή σας συμφωνείτε ότι δεσμεύεστε από τους $param.';
  }

  @override
  String get networkLagBetweenYouAndLishogi => 'Network lag between you and Lishogi';

  @override
  String get timeToProcessAMoveOnLishogiServer => 'Time to process a move on Lishogi\'s server';

  @override
  String get downloadImported => 'Λήψη εισαγόμενου';

  @override
  String get youCanAlsoScrollOverTheBoardToMoveInTheGame => 'Μπορείτε επίσης να κινηθείτε πάνω στην σκακιέρα για να πάτε στο παιχνίδι.';

  @override
  String get analysisShapesHowTo => 'Πατήστε Shift + κλικ ή δεξί κλικ για να σχεδιάσετε κύκλους και βέλη στην σκακιέρα.';

  @override
  String get letOtherPlayersMessageYou => 'Επιτρέψτε άλλους παίκτες να σας στέλνουν μηνύματα';

  @override
  String get shareYourInsightsData => 'Share your shogi insights data';

  @override
  String get kidMode => 'Λειτουργία παιδιού';

  @override
  String get kidModeExplanation => 'Αυτό έχει σχέση με την ασφάλεια. Στην λειτουργία για παιδιά, απενεργοποιούνται όλες οι επικοινωνίες της ιστοσελίδας. Ενεργοποιήστε το για τα παιδιά σας και τους μαθητές, για την προστασία τους από άλλους διαδικτυακούς χρήστες.';

  @override
  String inKidModeTheLishogiLogoGetsIconX(String param) {
    return 'In kid mode, the Lishogi logo gets a $param icon, so you know your kids are safe.';
  }

  @override
  String get enableKidMode => 'Ενεργοποίηση λειτουργίας παιδιού';

  @override
  String get disableKidMode => 'Απενεργοποίηση λειτουργίας παιδιού';

  @override
  String get security => 'Ασφάλεια';

  @override
  String alternativelyYouCanX(String param) {
    return 'Εναλλακτικά, μπορείτε να $param.';
  }

  @override
  String get revokeAllSessions => 'ανακαλέστε όλες τις συνεδρίες';

  @override
  String get features => 'Features';

  @override
  String get builtForTheLoveOfShogiNotMoney => 'Built for the love of shogi, not money';

  @override
  String get everybodyGetsAllFeaturesForFree => 'Όλα τα στοιχεία είναι δωρεάν για όλους';

  @override
  String get correspondenceShogi => 'Correspondence shogi';

  @override
  String get viewTheSolution => 'Δείτε τη λύση';

  @override
  String xHostsY(String param1, String param2) {
    return '$param1 φιλοξενεί τη $param2';
  }

  @override
  String xJoinsY(String param1, String param2) {
    return '$param1 συμμετέχει στη $param2';
  }

  @override
  String xLikesY(String param1, String param2) {
    return 'Η $param1 αρέσει στον $param2';
  }

  @override
  String xCreatesStudyY(String param1, String param2) {
    return 'Ο $param1 δημιουργεί τη μελέτη $param2';
  }

  @override
  String get lobby => 'Χώρος αναμονής';

  @override
  String get presets => 'Presets';

  @override
  String get anonymous => 'Ανώνυμος';

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String yourScore(String param) {
    return 'Η βαθμολογία σας: $param';
  }

  @override
  String get language => 'Γλώσσα';

  @override
  String get background => 'Φόντο';

  @override
  String get light => 'Φωτεινό';

  @override
  String get dark => 'Σκοτεινό';

  @override
  String get systemBackground => 'System';

  @override
  String get transparent => 'Διάφανο';

  @override
  String get customTheme => 'Custom theme';

  @override
  String get backgroundImageUrl => 'Διεύθυνση εικόνας φόντου:';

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
  String get boardTheme => 'Θέμα σκακιέρας';

  @override
  String get pieceSet => 'Επιλογή κομματιών';

  @override
  String get embedInYourWebsite => 'Ενσωματώστε στην ιστοσελίδα σας';

  @override
  String get usernameAlreadyUsed => 'Αυτό το όνομα χρήστη ήδη χρησιμοποιείται, παρακαλώ δοκιμάστε ένα άλλο.';

  @override
  String get usernamePrefixInvalid => 'Το όνομα χρήστη πρέπει να αρχίζει με ένα γράμμα.';

  @override
  String get usernameSuffixInvalid => 'Το όνομα χρήστη πρέπει να τελειώνει με ένα γράμμα ή έναν αριθμό.';

  @override
  String get usernameCharsInvalid => 'Το όνομα χρήστη πρέπει να περιέχει μόνο γράμματα, αριθμούς, κάτω παύλες και ενωτικά.';

  @override
  String get usernameUnacceptable => 'Αυτό το όνομα χρήστη δεν είναι αποδεκτό.';

  @override
  String get directlySupportLishogi => 'Directly support Lishogi';

  @override
  String get shogiBasics => 'Shogi basics';

  @override
  String get coaches => 'Προπονητές';

  @override
  String get invalidNotation => 'Invalid notation';

  @override
  String get invalidSfen => 'Invalid SFEN';

  @override
  String error_minLength(String param) {
    return 'Ελάχιστο μήκος είναι $param';
  }

  @override
  String error_maxLength(String param) {
    return 'Μέγιστο μήκος είναι $param';
  }

  @override
  String error_min(String param) {
    return 'Πρέπει να είναι μεγαλύτερος ή ίσος με $param';
  }

  @override
  String error_max(String param) {
    return 'Πρέπει να είναι μικρότερος ή ίσος με $param';
  }

  @override
  String get error_unknown => 'Σφάλμα';

  @override
  String get custom => 'Προσαρμογή';

  @override
  String get notifications => 'Ειδοποιήσεις';

  @override
  String get challenges => 'Προκλήσεις';

  @override
  String perfRatingX(String param) {
    return 'Βαθμολογία: $param';
  }

  @override
  String get practiceWithComputer => 'Εξάσκηση με τον υπολογιστή';

  @override
  String anotherWasX(String param) {
    return 'Εναλλακτική ήταν $param';
  }

  @override
  String bestWasX(String param) {
    return 'Το καλύτερο ήταν $param';
  }

  @override
  String get youBrowsedAway => 'Απομακρυνθήκατε';

  @override
  String get resumePractice => 'Συνεχίσετε την πρακτική';

  @override
  String get theGameIsADraw => 'Η παρτίδα είναι ισόπαλη.';

  @override
  String get computerThinking => 'Ο υπολογιστής σκέφτεται ...';

  @override
  String get seeBestMove => 'Δείτε την καλύτερη κίνηση';

  @override
  String get hideBestMove => 'Απόκρυψη καλύτερης κίνησης';

  @override
  String get getAHint => 'Λάβετε μια υπόδειξη';

  @override
  String get evaluatingYourMove => 'Αξιολογώντας την κίνηση σας...';

  @override
  String xWinsGame(String param) {
    return '$param wins';
  }

  @override
  String get learnFromYourMistakes => 'Μάθετε από τα λάθη σας';

  @override
  String get learnFromThisMistake => 'Μάθετε από αυτό το λάθος';

  @override
  String get skipThisMove => 'Παραλείψτε αυτό το βήμα';

  @override
  String get next => 'Επόμενο';

  @override
  String get prev => 'Previous';

  @override
  String xWasPlayed(String param) {
    return '$param παίχτηκε';
  }

  @override
  String findBetterMoveForX(String param) {
    return 'Find a better move for $param';
  }

  @override
  String get resumeLearning => 'Συνεχίστε την μάθηση';

  @override
  String get youCanDoBetter => 'Μπορείτε και καλύτερα';

  @override
  String tryAnotherMoveForX(String param) {
    return 'Try another move for $param';
  }

  @override
  String get solution => 'Λύση';

  @override
  String get waitingForAnalysis => 'Αναμονή για την ανάλυση';

  @override
  String noMistakesFoundForX(String param) {
    return 'No mistakes found for $param';
  }

  @override
  String doneReviewingXMistakes(String param) {
    return 'Done reviewing $param mistakes';
  }

  @override
  String get doItAgain => 'Κάντε το ξανά';

  @override
  String reviewXMistakes(String param) {
    return 'Review $param mistakes';
  }

  @override
  String get advantage => 'Πλεονέκτημα';

  @override
  String get registerToSendChallenges => 'Παρακαλώ εγγραφείτε για να στείλετε προκλήσεις.';

  @override
  String youCannotChallengeX(String param) {
    return 'Δεν μπορείτε να προκαλέσετε $param.';
  }

  @override
  String xDoesNotAcceptChallenges(String param) {
    return '$param δεν δέχεται προκλήσεις.';
  }

  @override
  String yourXRatingIsTooFarFromY(String param1, String param2) {
    return 'Η $param1 βαθμολογία σας απέχει πολύ από τον $param2.';
  }

  @override
  String cannotChallengeDueToProvisionalXRating(String param) {
    return 'Δεν είναι δυνατή η πρόκληση λόγω της προσωρινής $param βαθμολογίας.';
  }

  @override
  String xOnlyAcceptsChallengesFromFriends(String param) {
    return '$param δέχεται προκλήσεις μόνο από φίλους.';
  }

  @override
  String get conditionalPremoves => 'Υποθετικές προκινήσεις';

  @override
  String get addCurrentVariation => 'Προσθέστε τρέχουσα παραλλαγή';

  @override
  String get playVariationToCreateConditionalPremoves => 'Παίξτε μια παραλλαγή για να δημιουργήσετε υποθετικές προκινήσεις';

  @override
  String get noConditionalPremoves => 'Καμία υποθετική προκίνηση';

  @override
  String playX(String param) {
    return 'Παίξτε $param';
  }

  @override
  String get sorry => 'Λυπούμαστε :(';

  @override
  String get weHadToTimeYouOutForAWhile => 'Πρέπει να σας αποκλείσουμε για λίγο.';

  @override
  String timeoutExpires(String param) {
    return 'Ο αποκλεισμός λήγει σε $param.';
  }

  @override
  String get why => 'Γιατί;';

  @override
  String get pleasantShogiExperience => 'We aim to provide a pleasant shogi experience for everyone.';

  @override
  String get goodPractice => 'Για να πραγματοποιηθεί αυτό, πρέπει να βεβαιωθούμε ότι όλοι οι παίκτες ακολουθούν τους κανόνες.';

  @override
  String get potentialProblem => 'Όταν ανιχνευτεί ένα πιθανό πρόβλημα, εμφανίζεται αυτό το μήνυμα.';

  @override
  String get howToAvoidThis => 'Πώς να το αποφύγετε αυτό;';

  @override
  String get playEveryGame => 'Τελειώστε κάθε παρτίδα που ξεκινάτε.';

  @override
  String get tryToWin => 'Προσπαθήστε να νικήσετε (ή να φέρετε ισοπαλία) σε κάθε παιχνίδι που παίζετε.';

  @override
  String get resignLostGames => 'Παραιτηθείτε σε παιχνίδια που χάνετε (μην αφήνετε τον χρόνο σας να τελειώσει).';

  @override
  String get temporaryInconvenience => 'Συγχωρέστε μας για την προσωρινή δυσφορία,';

  @override
  String get wishYouGreatGames => 'και σας ευχόμαστε καλές παρτίδες στο lishogi.org.';

  @override
  String get thankYouForReading => 'Ευχαριστούμε που αφιερώσατε χρόνο για να να τα διαβάσετε!';

  @override
  String get lifetimeScore => 'Συνολικό σκορ';

  @override
  String get currentMatchScore => 'Τρέχον σκορ';

  @override
  String get agreementAssistance => 'I agree that I will at no time receive assistance during my games (from a shogi computer, book, database or another person).';

  @override
  String get agreementNice => 'Αποδέχομαι ότι πάντα θα επιδεικνύω σεβασμό προς όλους του παίκτες.';

  @override
  String get agreementAccount => 'Αποδέχομαι ότι δεν θα δημιουργήσω πολλαπλούς λογαριασμούς.';

  @override
  String get agreementPolicy => 'Αποδέχομαι ότι θα συμμορφωθώ με όλες τις πολιτικές του Lishogi.';

  @override
  String agreeWithX(String param) {
    return 'I agree with: $param';
  }

  @override
  String get searchOrStartNewDiscussion => 'Αναζήτηση ή έναρξη νέας συνομιλίας';

  @override
  String get edit => 'Επεξεργασία';

  @override
  String get veryFastShogi => 'Very fast shogi';

  @override
  String get fastShogi => 'Fast shogi';

  @override
  String get puzzleDesc => 'Shogi tactics trainer';

  @override
  String get important => 'Σημαντικό';

  @override
  String yourQuestionMayHaveBeenAnswered(String param1) {
    return 'Η ερώτησή σας μπορεί να έχει απαντηθεί ήδη $param1';
  }

  @override
  String get inTheFAQ => 'στις συχνές ερωτήσεις.';

  @override
  String toReportSomeoneForCheatingOrBadBehavior(String param1) {
    return 'Για να αναφέρετε έναν χρήστη για κλέψιμο ή για κακή συμπεριφορά, $param1';
  }

  @override
  String get useTheReportForm => 'χρησιμοποιείστε τη φόρμα αναφορών';

  @override
  String toRequestSupport(String param1) {
    return 'Για να ζητήσετε βοήθεια, $param1';
  }

  @override
  String get tryTheContactPage => 'χρησιμοποιείστε την σελίδα επικοινωνίας';

  @override
  String get thisTopicIsArchived => 'Αυτό το θέμα έχει αρχειοθετηθεί και δεν δέχεται απαντήσεις.';

  @override
  String joinTheTeamXToPost(String param1) {
    return 'Δηλώστε συμμετοχή στο $param1, για να κάνετε δημοσιεύσεις σε αυτό το φόρουμ';
  }

  @override
  String teamNamedX(String param1) {
    return '$param1 ομάδες';
  }

  @override
  String get youCannotPostYetPlaySomeGames => 'Δεν μπορείτε να δημοσιεύσετε σε αυτό το φόρουμ ακόμα. Παίξτε μερικά παιχνίδια!';

  @override
  String get subscribe => 'Εγγραφείτε';

  @override
  String get unsubscribe => 'Απεγγραφείτε';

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
  String get tournamentIsStarting => 'Το πρωτάθλημα αρχίζει';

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
  String get topGames => 'Κορυφαίες παρτίδες';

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
      other: 'Ο αντίπαλος έφυγε. Διεκδίκηση νίκης σε $count δευτερόλεπτα.',
      one: 'Ο αντίπαλος έφυγε. Διεκδίκηση νίκης σε $count δευτερόλεπτο.',
    );
    return '$_temp0';
  }

  @override
  String nbMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '$count move',
    );
    return '$_temp0';
  }

  @override
  String nbPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παίκτες',
      one: '$count παίκτης',
    );
    return '$_temp0';
  }

  @override
  String nbGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παιχνίδια',
      one: '$count παιχνίδι',
    );
    return '$_temp0';
  }

  @override
  String nbBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count σελιδοδείκτες',
      one: '$count σελιδοδείκτης',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ημέρες',
      one: '$count ημέρα',
    );
    return '$_temp0';
  }

  @override
  String nbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ώρες',
      one: '$count ώρα',
    );
    return '$_temp0';
  }

  @override
  String rankIsUpdatedEveryNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Η κατάταξη ενημερώνεται κάθε $count λεπτά',
      one: 'Η κατάταξη ενημερώνεται κάθε λεπτό',
    );
    return '$_temp0';
  }

  @override
  String nbPuzzles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count γρίφοι',
      one: '$count γρίφος',
    );
    return '$_temp0';
  }

  @override
  String nbGamesWithYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παιχνίδια με εσάς',
      one: '$count παιχνίδι με εσάς',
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
      other: '$count βαθμολογημένα',
      one: '$count βαθμολογημένο',
    );
    return '$_temp0';
  }

  @override
  String nbWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count νίκες',
      one: '$count νίκη',
    );
    return '$_temp0';
  }

  @override
  String nbLosses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ήττες',
      one: '$count ήττα',
    );
    return '$_temp0';
  }

  @override
  String nbDraws(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ισοπαλίες',
      one: '$count ισοπαλία',
    );
    return '$_temp0';
  }

  @override
  String nbPlaying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παίζονται',
      one: '$count παίζεται',
    );
    return '$_temp0';
  }

  @override
  String nbAdjourned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adjourned',
      one: '$count adjourned',
    );
    return '$_temp0';
  }

  @override
  String giveNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Προσθέστε $count δευτερόλεπτα',
      one: 'Προσθέστε $count δευτερόλεπτα',
    );
    return '$_temp0';
  }

  @override
  String nbTournamentPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count πόντοι πρωταθλήματος',
      one: '$count πόντος πρωταθλήματος',
    );
    return '$_temp0';
  }

  @override
  String nbStudies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count σπουδές',
      one: '$count σπουδή',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbRatedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count βαθμολογημένα παιχνίδια',
      one: '≥ $count βαθμολογημένο παιχνίδι',
    );
    return '$_temp0';
  }

  @override
  String moreThanNbPerfRatedGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '≥ $count βαθμολογημένα παιχνίδια $param2',
      one: '≥ $count βαθμολογημένο παιχνίδι $param2',
    );
    return '$_temp0';
  }

  @override
  String needNbMorePerfGames(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Πρέπει να παίξετε $count επιπλέον $param2 βαθμολογημένα παιχνίδια',
      one: 'Πρέπει να παίξετε $count επιπλέον $param2 βαθμολογημένο παιχνίδι',
    );
    return '$_temp0';
  }

  @override
  String nbImportedGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Εισαγόμενα παιχνίδια',
      one: '$count Εισαγόμενο παιχνίδι',
    );
    return '$_temp0';
  }

  @override
  String nbFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ακόλουθοι',
      one: '$count ακόλουθος',
    );
    return '$_temp0';
  }

  @override
  String nbFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ακολουθούνται',
      one: '$count ακολουθείται',
    );
    return '$_temp0';
  }

  @override
  String playedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Παίχτηκε $count φορές',
      one: 'Παίχτηκε $count φορά',
    );
    return '$_temp0';
  }

  @override
  String nbGamesInPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count παιχνίδια παίζονται τώρα',
      one: '$count παιχνίδι παίζεται τώρα',
    );
    return '$_temp0';
  }

  @override
  String maximumNbCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Όριο: $count χαρακτήρες.',
      one: 'Όριο: $count χαρακτήρες.',
    );
    return '$_temp0';
  }

  @override
  String blocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count αποκλεισμοί',
      one: '$count αποκλεισμός',
    );
    return '$_temp0';
  }

  @override
  String nbForumPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count δημοσιεύσεις φόρουμ',
      one: '$count δημοσίευση φόρουμ',
    );
    return '$_temp0';
  }

  @override
  String nbPerfTypePlayersThisMonth(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $param2 players this month.',
      one: '$count $param2 player this month.',
    );
    return '$_temp0';
  }

  @override
  String availableInNbLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Διαθέσιμο σε $count γλώσσες!',
      one: 'Διαθέσιμο σε $count γλώσσες!',
    );
    return '$_temp0';
  }

  @override
  String nbSecondsToPlayTheFirstMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count δευτερόλεπτα για την πρώτη κίνηση',
      one: '$count δευτερόλεπτο για την πρώτη κίνηση',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count δευτερόλεπτα',
      one: '$count δευτερόλεπτο',
    );
    return '$_temp0';
  }

  @override
  String nbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String andSaveNbPremoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'και αποθηκεύστε $count γραμμές προκίνησης',
      one: 'και αποθηκεύστε $count γραμμή προκίνησης',
    );
    return '$_temp0';
  }

  @override
  String nbCandidatePlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidate players',
      one: '$count candidate player',
    );
    return '$_temp0';
  }

  @override
  String nbAcceptedPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accepted players',
      one: '$count accepted player',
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
      one: '1 run',
    );
    return '$_temp0';
  }

  @override
  String stormPlayedNbRunsOfPuzzleStorm(int count, String param2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count runs of $param2',
      one: 'Played one run of $param2',
    );
    return '$_temp0';
  }

  @override
  String get streamerLishogiStreamers => 'Lishogi streamers';

  @override
  String get studyPrivate => 'Ιδιωτικό';

  @override
  String get studyMyStudies => 'Οι σπουδές μου';

  @override
  String get studyStudiesIContributeTo => 'Σπουδές που συνεισφέρω';

  @override
  String get studyMyPublicStudies => 'Οι δημόσιες σπουδές μου';

  @override
  String get studyMyPrivateStudies => 'Οι ιδιωτικές σπουδές μου';

  @override
  String get studyMyFavoriteStudies => 'Οι αγαπημένες σπουδές μου';

  @override
  String get studyAllStudies => 'Όλες οι σπουδές';

  @override
  String studyStudiesCreatedByX(String param) {
    return 'Σπουδές που δημιουργήθηκαν απο $param';
  }

  @override
  String studyStudyByX(String param) {
    return 'A shogi study by $param';
  }

  @override
  String get studyNoneYet => 'Τίποτα ακόμη εδώ.';

  @override
  String get studyHot => 'Δημοφιλείς';

  @override
  String get studyDateAddedNewest => 'Ημερομηνία προσθήκης (νεώτερες)';

  @override
  String get studyDateAddedOldest => 'Ημερομηνία προσθήκης (παλαιότερες)';

  @override
  String get studyRecentlyUpdated => 'Πρόσφατα ενημερωμένες';

  @override
  String get studyMostPopular => 'Οι πιο δημοφιλείς';

  @override
  String get studyAddNewChapter => 'Προσθήκη νέου κεφαλαίου';

  @override
  String get studyAddMembers => 'Προσθήκη μελών';

  @override
  String get studyInviteToTheStudy => 'Προσκάλεσε στην σπουδή';

  @override
  String get studyPleaseOnlyInvitePeopleYouKnow => 'Παρακαλώ, προσκαλέστε μόνο άτομα που γνωρίζετε και που θέλουν να συμμετέχουν ενεργά σε αυτήν την σπουδή.';

  @override
  String get studySearchByUsername => 'Αναζήτηση με όνομα χρήστη';

  @override
  String get studySpectator => 'Θεατής';

  @override
  String get studyContributor => 'Συνεισφέρων';

  @override
  String get studyKick => 'Διώξε';

  @override
  String get studyLeaveTheStudy => 'Αποχώρησε απο αυτήν την σπουδή';

  @override
  String get studyYouAreNowAContributor => 'Είστε πλέον συνδημιουργός';

  @override
  String get studyYouAreNowASpectator => 'Είστε πλέον θεατής';

  @override
  String get studyTags => 'Tags';

  @override
  String get studyLike => 'Μου αρέσει';

  @override
  String get studyNewTag => 'Νέα ετικέτα';

  @override
  String get studyCommentThisPosition => 'Σχολίασε την υπάρχουσα θέση';

  @override
  String get studyCommentThisMove => 'Σχολίασε αυτήν την κίνηση';

  @override
  String get studyAnnotateWithGlyphs => 'Σχολιασμός με σύμβολα';

  @override
  String get studyTheChapterIsTooShortToBeAnalysed => 'Το κεφάλαιο είναι πολύ μικρό για να αναλυθεί.';

  @override
  String get studyOnlyContributorsCanRequestAnalysis => 'Μόνο αυτοί που συνεισφέρουν στην σπουδή μπορούν να ζητήσουν ανάλυση από υπολογιστή.';

  @override
  String get studyGetAFullComputerAnalysis => 'Αίτηση πλήρης ανάλυσης της κύριας γραμμής παρτίδας από μηχανή του σέρβερ.';

  @override
  String get studyMakeSureTheChapterIsComplete => 'Σιγουρευτείτε ότι το κεφάλαιο είναι ολοκληρωμένο. Μπορείτε να ζητήσετε ανάλυση μόνο μια φορά.';

  @override
  String get studyAnalysisRequestDeclined => 'The computer analysis request was declined. You may have reached the daily limit, or another of your analyses is still in progress.';

  @override
  String get studyAllSyncMembersRemainOnTheSamePosition => 'Όλα τα συγχρονισμένα μέλη παραμένουν στην ίδια θέση';

  @override
  String get studyShareChanges => 'Διαμοιρασμός στους θεατές των αλλαγών και αποθήκευση τους στο σέρβερ';

  @override
  String get studyFirst => 'Πρώτη';

  @override
  String get studyPrevious => 'Προηγούμενη';

  @override
  String get studyNext => 'Επόμενη';

  @override
  String get studyLast => 'Τελευταία';

  @override
  String get studyShareAndExport => 'Διαμοιρασμός & εξαγωγή';

  @override
  String get studyCloneStudy => 'Κλωνοποίησε';

  @override
  String get studyChapterKif => 'Chapter KIF';

  @override
  String get studyChapterCsa => 'Chapter CSA';

  @override
  String get studyStudyUrl => 'URL μελέτης';

  @override
  String get studyCurrentChapterUrl => 'Τρέχον κεφάλαιο URL';

  @override
  String get studyCurrentGameUrl => 'Current game URL';

  @override
  String get studyYouCanPasteThisInTheForumToEmbed => 'You can paste this in the forum to embed';

  @override
  String get studyStartAtInitialPosition => 'Ξεκινάει από αρχική θέση';

  @override
  String studyStartAtX(String param) {
    return 'Ξεκινάει με $param';
  }

  @override
  String get studyEmbedInYourWebsite => 'Embed in your website or blog';

  @override
  String get studyReadMoreAboutEmbedding => 'Read more about embedding';

  @override
  String get studyOnlyPublicStudiesCanBeEmbedded => 'Only public studies can be embedded!';

  @override
  String get studyOpen => 'Άνοιξε';

  @override
  String get studyStudyNotFound => 'Η σπουδή δεν βρέθηκε';

  @override
  String get studyEditChapter => 'Επεξεργάσου το κεφάλαιο';

  @override
  String get studyNewChapter => 'Νέο κεφάλαιο';

  @override
  String get studyOrientation => 'Προσανατολισμός';

  @override
  String get studyAnalysisMode => 'Τύπος ανάλυσης';

  @override
  String get studyPinnedChapterComment => 'Καρφιτσωμένο σχόλιο κεφαλαίου';

  @override
  String get studySaveChapter => 'Αποθήκευση κεφαλαίου';

  @override
  String get studyClearAnnotations => 'Διαγραφή σχολιασμών';

  @override
  String get studyDeleteChapter => 'Διαγραφή κεφαλαίου';

  @override
  String get studyDeleteThisChapter => 'Διαγραφή κεφαλαίου; Μη αναιρέσιμη ενέργεια!';

  @override
  String get studyClearAllCommentsInThisChapter => 'Καθαρισμός όλων των σχολίων, συμβόλων και σχεδίων στο τρέχον κεφάλαιο;';

  @override
  String get studyRightUnderTheBoard => 'Κάτω από την σκακιέρα';

  @override
  String get studyNoPinnedComment => 'Καμία';

  @override
  String get studyNormalAnalysis => 'Απλή ανάλυση';

  @override
  String get studyHideNextMoves => 'Απόκρυψη επόμενων κινήσεων';

  @override
  String get studyInteractiveLesson => 'Διαδραστικό μάθημα';

  @override
  String studyChapterX(String param) {
    return 'Κεφάλαιο $param';
  }

  @override
  String get studyEmpty => 'Κενή';

  @override
  String get studyStartFromInitialPosition => 'Έναρξη από τρέχουσα θέση';

  @override
  String get studyEditor => 'Επεξεργαστής';

  @override
  String get studyStartFromCustomPosition => 'Έναρξη από τρέχουσα θέση';

  @override
  String get studyLoadAGameByUrl => 'Φόρτωση παρτίδας με URL';

  @override
  String get studyLoadAPositionFromSfen => 'Load a position from SFEN';

  @override
  String get studyAutomatic => 'Αυτόματο';

  @override
  String get studyUrlOfTheGame => 'URL παρτίδας';

  @override
  String studyLoadAGameFromX(String param1) {
    return 'Load games from $param1';
  }

  @override
  String get studyCreateChapter => 'Δημιουργία κεφαλαίου';

  @override
  String get studyCreateStudy => 'Δημιουργία μελέτης';

  @override
  String get studyEditStudy => 'Επεξεργασία μελέτης';

  @override
  String get studyVisibility => 'Ορατότητα';

  @override
  String get studyPublic => 'Δημόσια';

  @override
  String get studyUnlisted => 'Ακαταχώρητη';

  @override
  String get studyInviteOnly => 'Με πρόσκληση';

  @override
  String get studyAllowCloning => 'Επέτρεψε αντιγραφή';

  @override
  String get studyNobody => 'Κανένας';

  @override
  String get studyOnlyMe => 'Μόνο εγώ';

  @override
  String get studyContributors => 'Συνδημιουργοί';

  @override
  String get studyMembers => 'Μέλη';

  @override
  String get studyEveryone => 'Οποιοσδήποτε';

  @override
  String get studyEnableSync => 'Ενεργ. συγχρονισμού';

  @override
  String get studyYesKeepEveryoneOnTheSamePosition => 'Ναι: όλοι βλέπουν την ίδια θέση';

  @override
  String get studyNoLetPeopleBrowseFreely => 'Όχι: ελεύθερη επιλογή θέσης';

  @override
  String get studyStart => 'Δημιουργία';

  @override
  String get studyClearChat => 'Εκκαθάριση συνομιλίας';

  @override
  String get studyDeleteTheStudyChatHistory => 'Διαγραφή συνομιλίας μελέτης; Μη αναιρέσιμη ενέργεια!';

  @override
  String get studyDeleteStudy => 'Διαγραφή μελέτης';

  @override
  String get studyDeleteTheEntireStudy => 'Διαγραφή ολόκληρης μελέτης; Μη αναιρέσιμη ενέργεια!';

  @override
  String get studyWhereDoYouWantToStudyThat => 'Που θέλετε να δημιουργήσω την μελέτη;';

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
      other: '$count Κεφάλαια',
      one: '$count Κεφάλαιο',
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
      other: '$count μέλη',
      one: '$count μέλος',
    );
    return '$_temp0';
  }

  @override
  String get tfaTwoFactorAuth => 'Ταυτοποίηση δύο παραγόντων';

  @override
  String get tfaAuthenticationCode => 'Κωδικός ταυτοποίησης';

  @override
  String get tfaOpenAppToViewCode => 'Open the two-factor authentication app on your device to view your authentication code and verify your identity.';
}
