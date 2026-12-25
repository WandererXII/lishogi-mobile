import 'package:dartshogi/dartshogi.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/common/usi_line.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/board_preview.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform_segmented_control.dart';
import 'package:lichess_mobile/src/widgets/variant_setting.dart';
import 'package:material_ui/material_ui.dart';

sealed class CreateStudyChapterParams() {
  String? get usiLine;

  /// The variant of [usiLine].
  Variant? get variant;
  Side? get orientation;
}

class CreateChapterOfExistingStudy(
  final StudyId studyId, {
  @override final String? usiLine,
  @override final Variant? variant,
  @override final Side? orientation,
}) extends CreateStudyChapterParams;

class CreateFirstChapterOfNewStudy(
  final CreateStudyPayload studyPayload, {
  @override final String? usiLine,
  @override final Variant? variant,
  @override final Side? orientation,
}) extends CreateStudyChapterParams;

enum _ChapterSource() {
  empty,
  sfen,
  game,
}

class const CreateStudyChapterBottomSheet({
  required final CreateStudyChapterParams params,
  required final String initialChapterName,
  final void Function(StudyId, IList<StudyChapterId>)? onChaptersCreated,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<CreateStudyChapterBottomSheet> createState() =>
      _CreateStudyChapterBottomSheetState();
}

class _CreateStudyChapterBottomSheetState() extends ConsumerState<CreateStudyChapterBottomSheet> {
  String chapterName = '';

  final _nameController = TextEditingController();
  final _textController = TextEditingController();

  _ChapterSource _source = _ChapterSource.empty;
  Side orientation = Side.sente;
  late Variant _variant = widget.params.variant ?? Variant.standard;
  String? errorText;

  /// Whether a chapter creation request is in flight.
  bool _isSubmitting = false;

  bool get _hasExistingLine => widget.params.usiLine != null;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        chapterName = widget.initialChapterName;

        if (_hasExistingLine) {
          _source = _ChapterSource.game;
          _textController.text = widget.params.usiLine!;
          orientation = widget.params.orientation ?? Side.sente;
        }

        _nameController.text = chapterName;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    setState(() {
      _textController.text = value;
      _validateInput();
    });
  }

  /// Recomputes [errorText] from the current input and source.
  void _validateInput() {
    errorText = null;

    final value = _textController.text.trim();
    if (value.isEmpty) {
      return;
    }

    switch (_source) {
      case _ChapterSource.empty:
        break;
      case _ChapterSource.sfen:
        if (tryPositionFromSfen(value, rule: _variant.rule) == null) {
          errorText = context.l10n.invalidSfen;
        }
      case _ChapterSource.game:
        if (UsiLine.tryParse(value, rule: _variant.rule) == null) {
          errorText = context.l10n.mobileInvalidGame;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      // The sheet grows upwards from the bottom of the screen and does no keyboard avoidance of
      // its own, so without this the on-screen keyboard covers the orientation row and the submit
      // button while the chapter name is being edited.
      padding: Styles.verticalBodyPadding.add(
        EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      ),
      children: [
        Card.filled(
          margin: Styles.bodySectionPadding,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.0,
              children: [
                ListTile(
                  title: Text(context.l10n.mobileChapterName),
                  subtitle: TextField(
                    controller: _nameController,
                    onChanged: (value) => setState(() => chapterName = value),
                  ),
                ),
                if (!_hasExistingLine)
                  VariantSetting(
                    variant: _variant,
                    onChanged: (variant) => setState(() {
                      _variant = variant;
                      _validateInput();
                    }),
                  ),
                // [expandedInsets] makes the control fill the available width, so its size does not
                // depend on which segment is selected
                if (!_hasExistingLine)
                  PlatformSegmentedControl<_ChapterSource>(
                    expandedInsets: const EdgeInsets.symmetric(horizontal: 20.0),
                    segments: [
                      (_ChapterSource.empty, context.l10n.studyEmpty),
                      (_ChapterSource.sfen, 'SFEN'),
                      (_ChapterSource.game, 'USI'),
                    ],
                    selected: _source,
                    onChanged: (source) {
                      setState(() {
                        _source = source;
                        errorText = null;
                        switch (_source) {
                          case _ChapterSource.empty:
                            break;
                          case _ChapterSource.sfen || _ChapterSource.game:
                            _onTextChanged('');
                        }
                      });
                    },
                  ),
                if (_source == _ChapterSource.sfen)
                  SmallBoardPreview(
                    rule: _variant.rule,
                    orientation: orientation,
                    sfen: errorText == null && _textController.text.isNotEmpty
                        ? _textController.text
                        : emptySfen(_variant.rule),
                    description: TextField(
                      maxLines: 5,
                      decoration: InputDecoration(
                        errorText: errorText,
                        labelText: context.l10n.mobilePasteSfenHere,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.paste),
                          onPressed: _getClipboardData,
                          tooltip: context.l10n.mobilePasteFromClipboard,
                        ),
                      ),
                      controller: _textController,
                      readOnly: true,
                      onTap: () => _getClipboardData(),
                    ),
                  ),
                if (_source == _ChapterSource.game && !_hasExistingLine)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8.0,
                      children: [
                        SizedBox(
                          height: 150,
                          child: TextField(
                            expands: true,
                            maxLines: null,
                            decoration: InputDecoration(
                              hintText: context.l10n.mobilePasteGameHere,
                              errorText: errorText,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.paste),
                                onPressed: _getClipboardData,
                                tooltip: context.l10n.mobilePasteFromClipboard,
                              ),
                            ),
                            readOnly: true,
                            onTap: _getClipboardData,
                            controller: _textController,
                          ),
                        ),
                      ],
                    ),
                  ),
                ListTile(
                  title: Text(context.l10n.studyOrientation),
                  trailing: TextButton(
                    onPressed: () {
                      showChoicePicker(
                        context,
                        choices: Side.values,
                        selectedItem: orientation,
                        labelBuilder: (Side side) => Text(context.l10n.sideName(side)),
                        onSelectedItemChanged: (Side side) => setState(() => orientation = side),
                      );
                    },
                    child: Text(context.l10n.sideName(orientation)),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: FilledButton(
            onPressed: _canSubmit()
                ? () async {
                    await _createChapter(switch (_source) {
                      _ChapterSource.empty => 'startpos',
                      _ChapterSource.sfen || _ChapterSource.game => UsiLine.parse(
                        _textController.text,
                        rule: _variant.rule,
                      ).toString(),
                    });
                  }
                : null,
            child: _isSubmitting
                ? const ButtonLoadingIndicator()
                : Text(context.l10n.studyCreateChapter),
          ),
        ),
      ],
    );
  }

  Future<void> _createChapter(String usiLine) async {
    final chapterPayload = CreateStudyChapterPayload(
      usiLine: usiLine,
      name: chapterName,
      orientation: orientation,
      variant: _variant,
    );

    setState(() => _isSubmitting = true);

    try {
      final (studyId, chapterIds) = switch (widget.params) {
        CreateChapterOfExistingStudy(:final studyId) => (
          studyId,
          await ref.read(studyRepositoryProvider).createChapter(studyId, chapterPayload),
        ),
        CreateFirstChapterOfNewStudy(:final studyPayload) =>
          await ref.read(studyRepositoryProvider).createStudy(studyPayload, chapterPayload),
      };

      if (!mounted) return;
      Navigator.of(context).pop();

      widget.onChaptersCreated?.call(studyId, chapterIds);
    } catch (e) {
      if (!mounted) return;
      // Keep the sheet open so the user can amend the input and retry.
      setState(() => _isSubmitting = false);
      showSnackBar(context, 'Could not create chapter: $e', type: SnackBarType.error);
    }
  }

  bool _canSubmit() {
    if (_isSubmitting) return false;
    if (chapterName.trim().isEmpty) return false;

    switch (_source) {
      case _ChapterSource.empty:
        return true;
      case _ChapterSource.sfen || _ChapterSource.game:
        return errorText == null && _textController.text.trim().isNotEmpty;
    }
  }

  Future<void> _getClipboardData() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;

    final text = data?.text?.trim() ?? '';
    // The input fields are read-only and pasting is their only affordance, so failing silently
    // here would be indistinguishable from a broken button.
    if (text.isEmpty) {
      showSnackBar(context, 'Nothing to paste: the clipboard is empty', type: SnackBarType.error);
      return;
    }

    _onTextChanged(text);
  }
}
