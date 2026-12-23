import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/binding/crashlytics.dart';

/// Concrete implementation of [LichessBinding] for the Play Store.
class PlayLichessBinding() extends LichessBindingBase {
  factory ensureInitialized() {
    return LichessBinding.ensureInitialized(() => PlayLichessBinding());
  }

  /// The options of the Firebase project, null as long as Lishogi has none.
  static const FirebaseOptions? _firebaseOptions = null;

  @override
  bool get hasFirebase => _firebaseOptions != null;

  @override
  Future<void> initializeFirebase() async {
    if (!hasFirebase) return;

    await Firebase.initializeApp(options: _firebaseOptions);

    if (kReleaseMode) {
      FlutterError.onError = firebaseCrashlytics.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        if (kDebugMode) {
          return false;
        } else {
          firebaseCrashlytics.recordError(error, stack);
          return true;
        }
      };
    }
  }

  @override
  Crashlytics get firebaseCrashlytics =>
      hasFirebase ? PlayCrashlytics(FirebaseCrashlytics.instance) : const NoOpCrashlytics();
}
