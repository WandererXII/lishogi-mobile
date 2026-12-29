import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The channel of `MainActivity` that also receives the games shared from other apps.
const _channel = MethodChannel('mobile.lichess.org/share');

/// Whether the user can pick a file. Only the Android host implements it.
bool get canOpenGameFile => defaultTargetPlatform == TargetPlatform.android;

/// Lets the user pick a file, and returns its text: UTF-8, or else Shift_JIS as in most of the older
/// KIF and CSA files. Null if no file was picked.
///
/// Throws a [PlatformException] if the file cannot be read, or is too big for a game.
Future<String?> openGameFile() => _channel.invokeMethod<String>('openTextFile');
