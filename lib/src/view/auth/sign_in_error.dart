import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the OAuth browser flow.
///
/// Its failures are reported through [signInMutation], which callers must listen to with
/// [showSignInErrorSnackBar].
void startSignIn(WidgetRef ref) {
  signInMutation.run(ref, (tsx) async {
    await tsx.get(authControllerProvider.notifier).signIn();
  }).ignore();
}

/// Opens the registration page of the website in the browser, then signs in to the new account.
///
/// When the browser is closed there, the app can't know whether an account was created, or whether
/// its email is still to be confirmed: it offers to sign in, which only asks to authorize the app if
/// the browser is signed in to the new account.
///
/// Its failures are reported through [signInMutation], like those of [startSignIn].
Future<void> startRegistration(BuildContext context, WidgetRef ref) async {
  try {
    await signInMutation.run(ref, (tsx) async {
      await tsx.get(authControllerProvider.notifier).signIn(register: true);
    });
  } on SignInCancelledException {
    if (!context.mounted) return;
    final isRegistered = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => PlatformAlertDialog(
        title: const Text('Account created?'),
        content: const Text('Sign in to use it in the app.'),
        actions: [
          PlatformDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          PlatformDialogAction(
            cupertinoIsDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.signIn),
          ),
        ],
      ),
    );
    if (isRegistered == true && context.mounted) startSignIn(ref);
  } catch (_) {
    // Shown by the listener of the mutation.
  }
}

/// Shows an error snackbar when the sign-in [signInMutation] fails.
///
/// Meant to be used as the listener of `ref.listen(signInMutation, ...)`.
void showSignInErrorSnackBar(BuildContext context, MutationState<void> state) {
  if (state case MutationError(:final error) when error is! SignInCancelledException) {
    showSnackBar(context, signInErrorMessage(context, error), type: SnackBarType.error);
  }
}

/// The message telling the user why signing in failed with [error].
String signInErrorMessage(BuildContext context, Object error) {
  return switch (error) {
    SecureStorageException() => kSecureStorageErrorMessage,
    _ => context.l10n.mobileSomethingWentWrong,
  };
}

/// Shown when the session could not be saved because the device secure storage failed.
const kSecureStorageErrorMessage =
    "Your session could not be saved: this device's secure storage is not working.";
