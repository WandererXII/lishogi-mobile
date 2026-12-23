import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const kLichessHost = String.fromEnvironment('LISHOGI_HOST', defaultValue: 'lishogi.org');

/// The websocket host used when the server could not tell which ones to use, or the one set with
/// `--dart-define=LISHOGI_WS_HOST`, which overrides the hosts given by the server.
///
/// Defaults to the socket host of lishogi.org, and to [kLichessHost] itself for any other server,
/// such as a local one, which serves its websockets on the same host.
const kLichessWSHost = String.fromEnvironment(
  'LISHOGI_WS_HOST',
  defaultValue: kLichessHost == 'lishogi.org' ? 'socket1.$kLichessHost' : kLichessHost,
);

/// The secret that signs bearer tokens, for a server that checks that they come from the app.
///
/// Tokens are sent unsigned if it is empty.
const kLichessWSSecret = String.fromEnvironment('LISHOGI_WS_SECRET');

const kLichessCDNHost = String.fromEnvironment(
  'LISHOGI_CDN_HOST',
  defaultValue: 'https://lishogi1.org',
);

const kLichessCustomUriSchemeName = 'org.lishogi.mobile';

const kLichessClientId = 'lishogi_mobile';

const kSRIStorageKey = 'socket_random_identifier';

// Rating deviations of lishogi's modules/rating/src/main/Glicko.scala
const kProvisionalDeviation = 130;
const kClueLessDeviation = 260;

const kLishogiTwitterUrl = 'https://twitter.com/lishogi';
const kLishogiDiscordUrl = 'https://discord.gg/YFtpMGg3rR';

// UI
const double kCupertinoBarOpacity = 0.8;

const kGoldenRatio = 1.61803398875;

/// Use same box shadows as material widgets with elevation 1.
List<BoxShadow> get boardShadows =>
    defaultTargetPlatform == .iOS ? const <BoxShadow>[] : kElevationToShadow[1]!;

const kMaxClockTextScaleFactor = 1.94;
const kEmptyWidget = SizedBox.shrink();
const kTabletBoardTableSidePadding = 16.0;

/// Horizontal margin around the board on phones in portrait orientation, on screens where the board
/// does not span the whole screen width (analysis, learn, study...).
///
/// It makes the board smaller, which leaves more vertical space below it.
const kPhoneBoardSideMargin = 12.0;

/// Horizontal margin around the board on phones with a short screen (`isShortVerticalScreen`) in
/// portrait orientation, wider than [kPhoneBoardSideMargin] to leave enough vertical space below
/// the board.
const kShortScreenBoardSideMargin = 32.0;

const kBottomBarHeight = 56.0;
const kMaterialPopupMenuMaxWidth = 500.0;

/// The threshold to detect screens with a small remaining height minus board and hands.
const kSmallHeightMinusBoard = 120;
