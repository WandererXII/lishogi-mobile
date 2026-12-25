import 'package:flutter/services.dart';
import 'package:lichess_mobile/src/model/forum/forum.dart';
import 'package:lichess_mobile/src/model/forum/forum_repository.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/forum/forum_captcha_dialog.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Sends what was written. Throws if the server refuses it.
///
/// The captcha is only null if the editor [ForumEditorScreen.hasCaptcha] is false.
typedef ForumEditorCallback = Future<void> Function(
  String subject,
  String text,
  ForumCaptchaAnswer? captcha,
);

/// Where a post is written: a new topic, a reply, or a change.
///
/// It closes once the post is sent. Until then the text stays, whatever goes wrong.
class const ForumEditorScreen({
  required final String title,
  final String initialText = '',

  /// Whether there is a field for the subject of the topic.
  final bool hasSubject = false,

  /// Whether a captcha is to be solved before sending, as the server wants for a new post.
  final bool hasCaptcha = true,
  required final ForumEditorCallback onSubmit,
  super.key,
}) extends StatefulWidget {
  static Route<void> buildRoute({
    required String title,
    String initialText = '',
    bool hasSubject = false,
    bool hasCaptcha = true,
    required ForumEditorCallback onSubmit,
  }) => buildScreenRoute(
    screen: ForumEditorScreen(
      title: title,
      initialText: initialText,
      hasSubject: hasSubject,
      hasCaptcha: hasCaptcha,
      onSubmit: onSubmit,
    ),
  );

  @override
  State<ForumEditorScreen> createState() => _ForumEditorScreenState();
}

class _ForumEditorScreenState() extends State<ForumEditorScreen> {
  final _subjectController = TextEditingController();
  late final _textController = TextEditingController(text: widget.initialText);
  bool _isSending = false;
  String? _error;

  String get _subject => _subjectController.text.trim();
  String get _text => _textController.text.trim();

  bool get _isChanged => _subject.isNotEmpty || _text != widget.initialText.trim();

  bool get _canSend =>
      _isChanged &&
      _text.length >= kForumMinTextLength &&
      (!widget.hasSubject || _subject.length >= kForumMinTextLength);

  @override
  void dispose() {
    _subjectController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    ForumCaptchaAnswer? captcha;
    if (widget.hasCaptcha) {
      captcha = await showForumCaptchaDialog(context);
      if (captcha == null || !mounted) return;
    }
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_subject, _text, captcha);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Could not send a forum post: $e');
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = forumErrorMessage(e) ?? context.l10n.messageNotSent;
      });
    }
  }

  Future<void> _confirmLeaving() async {
    final leaves = await showDialog<bool>(
      context: context,
      builder: (context) => YesNoDialog(
        title: Text(context.l10n.mobileAreYouSure),
        content: Text(context.l10n.mobileUnsavedChanges),
        onYes: () => Navigator.of(context).pop(true),
        onNo: () => Navigator.of(context).pop(false),
      ),
    );
    if (leaves == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isChanged && !_isSending,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSending) _confirmLeaving();
      },
      child: PlatformScaffold(
        appBar: PlatformAppBar(
          title: AppBarTitleText(widget.title),
          actions: [
            if (_isSending)
              const PlatformAppBarLoadingIndicator()
            else
              IconButton(
                onPressed: _canSend ? _send : null,
                tooltip: context.l10n.send,
                icon: const Icon(Icons.send),
              ),
          ],
        ),
        body: Builder(
          // The padding under the app bar is known only inside of the scaffold.
          builder: (context) => ListView(
            padding: Styles.bodyPadding.add(MediaQuery.paddingOf(context)),
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_error!, style: TextStyle(color: ColorScheme.of(context).error)),
                  ),
                ),
              if (widget.hasSubject)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: TextField(
                    controller: _subjectController,
                    onChanged: (_) => setState(() {}),
                    readOnly: _isSending,
                    autofocus: true,
                    textCapitalization: .sentences,
                    textInputAction: .next,
                    inputFormatters: [LengthLimitingTextInputFormatter(kForumMaxTopicNameLength)],
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: context.l10n.subject,
                    ),
                  ),
                ),
              TextField(
                controller: _textController,
                onChanged: (_) => setState(() {}),
                readOnly: _isSending,
                autofocus: !widget.hasSubject,
                textCapitalization: .sentences,
                keyboardType: .multiline,
                minLines: 8,
                maxLines: null,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: context.l10n.message,
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
