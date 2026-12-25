import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/auth/sign_in_error.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Space below the last item of a list under a floating button, which would otherwise cover it.
const kForumFloatingButtonPadding = 88.0;

/// The end of a list whose next page loads as soon as it is built, with a button to try again when
/// it fails.
///
/// To be given a key that changes with the page.
class const ForumPageLoader({required final Future<void> Function() onLoad, super.key})
    extends StatefulWidget {
  static const height = 64.0;

  @override
  State<ForumPageLoader> createState() => _ForumPageLoaderState();
}

class _ForumPageLoaderState() extends State<ForumPageLoader> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await widget.onLoad();
    } catch (e) {
      debugPrint('Could not load a page of the forum: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ForumPageLoader.height,
      child: Center(
        child: _failed
            ? TextButton(
                onPressed: () {
                  setState(() => _failed = false);
                  _load();
                },
                child: Text(context.l10n.retry),
              )
            : const CircularProgressIndicator.adaptive(),
      ),
    );
  }
}

/// A button to sign in, for what only users can do.
class const ForumSignInButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(signInMutation, (_, next) => showSignInErrorSnackBar(context, next));
    return FilledButton.tonal(
      onPressed: switch (ref.watch(signInMutation)) {
        MutationPending() => null,
        _ => () => startSignIn(ref),
      },
      child: Text(context.l10n.signIn),
    );
  }
}

/// The state of a list that is not there yet: loading, or failed.
class const ForumLoading({
  required final AsyncValue<Object> value,
  required final VoidCallback onRetry,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => value is AsyncError
      ? FullScreenRetryRequest(onRetry: onRetry)
      : const CenterLoadingIndicator();
}
