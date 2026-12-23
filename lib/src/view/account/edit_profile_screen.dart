import 'package:async/async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/user/countries.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:result_extensions/result_extensions.dart';

final _countries = countries.values.toList();

class const EditProfileScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const EditProfileScreen());
  }

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState() extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _formData = <String, dynamic>{
    'country': null,
    'location': null,
    'bio': null,
    'firstName': null,
    'lastName': null,
    'links': null,
  };

  bool _formHasChanges(User user) {
    final formState = _formKey.currentState;
    if (formState != null) {
      if (formState.validate()) {
        formState.save();
        return _formData['bio'] != user.profile?.bio ||
            _formData['country'] != user.profile?.country ||
            _formData['location'] != user.profile?.location ||
            _formData['firstName'] != user.profile?.firstName ||
            _formData['lastName'] != user.profile?.lastName ||
            _formData['links'] != user.profile?.links?.map((e) => e.url).join('\r\n');
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountProvider);
    switch (account) {
      case AsyncData(:final value):
        return PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.editProfile)),
          body: PopScope(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, _) async {
              if (didPop) {
                return;
              }
              final NavigatorState navigator = Navigator.of(context);
              if (value == null || !_formHasChanges(value)) {
                return navigator.pop();
              }
              final bool? shouldPop = await _showBackDialog(context);
              if (shouldPop ?? false) {
                navigator.pop();
              }
            },
            child: value == null
                ? Center(child: Text(context.l10n.mobileMustBeLoggedIn))
                : GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Padding(
                      padding: Styles.bodyPadding.copyWith(top: 0, bottom: 0),
                      child: ListView(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          SizedBox(height: Styles.bodyPadding.top),
                          Text(context.l10n.allInformationIsPublicAndOptional),
                          const SizedBox(height: 16),
                          _EditProfileForm(value, _formKey, _formData),
                          SizedBox(height: Styles.bodyPadding.bottom),
                        ],
                      ),
                    ),
                  ),
          ),
        );

      case AsyncError(:final error):
        return PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.editProfile)),
          body: Center(child: Text(error.toString())),
        );
      case _:
        return PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.editProfile)),
          body: const Center(child: CircularProgressIndicator.adaptive()),
        );
    }
  }

  Future<bool?> _showBackDialog(BuildContext context) {
    return showAdaptiveDialog<bool>(
      context: context,
      builder: (context) {
        return YesNoDialog(
          title: Text(context.l10n.mobileAreYouSure),
          content: Text(context.l10n.mobileUnsavedChanges),
          onNo: () => Navigator.of(context).pop(false),
          onYes: () => Navigator.of(context).pop(true),
        );
      },
    );
  }
}

class const _EditProfileForm(
  final User user,
  final GlobalKey<FormState> formKey,
  final Map<String, dynamic> formData,
) extends ConsumerStatefulWidget {
  @override
  _EditProfileFormState createState() => _EditProfileFormState();
}

class _EditProfileFormState() extends ConsumerState<_EditProfileForm> {
  Future<void>? _pendingSaveProfile;

  @override
  Widget build(BuildContext context) {
    final String? initialLinks = widget.user.profile?.links?.map((e) => e.url).join('\r\n');

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TextField(
            label: context.l10n.biography,
            initialValue: widget.user.profile?.bio,
            formKey: 'bio',
            formData: widget.formData,
            description: context.l10n.biographyDescription,
            maxLength: 600,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: FormField<String>(
              initialValue: widget.user.profile?.country,
              onSaved: (value) {
                widget.formData['country'] = value;
              },
              builder: (FormFieldState<String> field) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.country, style: Styles.formLabel),
                    const SizedBox(height: 6.0),
                    Autocomplete<String>(
                      initialValue: field.value != null
                          ? TextEditingValue(text: countries[field.value]!)
                          : null,
                      optionsBuilder: (TextEditingValue value) {
                        if (value.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return _countries.where((String option) {
                          return option.toLowerCase().contains(value.text.toLowerCase());
                        });
                      },
                      onSelected: (String selection) {
                        final country = countries.entries.firstWhere(
                          (element) => element.value == selection,
                        );
                        field.didChange(country.key);
                      },
                      fieldViewBuilder:
                          (
                            BuildContext context,
                            TextEditingController textEditingController,
                            FocusNode focusNode,
                            VoidCallback onFieldSubmitted,
                          ) {
                            return TextField(
                              controller: textEditingController,
                              textInputAction: TextInputAction.next,
                              focusNode: focusNode,
                              onSubmitted: (String value) {
                                onFieldSubmitted();
                              },
                            );
                          },
                    ),
                  ],
                );
              },
            ),
          ),
          _TextField(
            label: context.l10n.location,
            initialValue: widget.user.profile?.location,
            formData: widget.formData,
            formKey: 'location',
            maxLength: 80,
          ),
          _TextField(
            label: context.l10n.firstName,
            initialValue: widget.user.profile?.firstName,
            formKey: 'firstName',
            formData: widget.formData,
            maxLength: 20,
          ),
          _TextField(
            label: context.l10n.lastName,
            initialValue: widget.user.profile?.lastName,
            formKey: 'lastName',
            formData: widget.formData,
            maxLength: 20,
          ),

          _TextField(
            label: context.l10n.socialMediaLinks,
            initialValue: initialLinks,
            formKey: 'links',
            formData: widget.formData,
            maxLength: 3000,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
            description:
                'Mastodon, Facebook, GitHub, YouTube, ...\r\n${context.l10n.oneUrlPerLine}',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: FutureBuilder(
              future: _pendingSaveProfile,
              builder: (context, snapshot) {
                return FilledButton(
                  onPressed: snapshot.connectionState == ConnectionState.waiting
                      ? null
                      : () async {
                          if (widget.formKey.currentState!.validate()) {
                            widget.formKey.currentState!.save();
                            widget.formData.removeWhere((key, value) {
                              return value == null;
                            });
                            final future = Result.capture(
                              ref
                                  .read(accountRepositoryProvider)
                                  .saveProfile(
                                    widget.formData.map(
                                      (key, value) => MapEntry(key, value.toString()),
                                    ),
                                  ),
                            );

                            setState(() {
                              _pendingSaveProfile = future;
                            });

                            final result = await future;

                            result.match(
                              onError: (err, _) {
                                if (context.mounted) {
                                  showSnackBar(
                                    context,
                                    'Something went wrong',
                                    type: SnackBarType.error,
                                  );
                                }
                              },
                              onSuccess: (_) {
                                if (context.mounted) {
                                  ref.invalidate(accountProvider);
                                  showSnackBar(
                                    context,
                                    context.l10n.success,
                                    type: SnackBarType.success,
                                  );
                                  Navigator.of(context).pop();
                                }
                              },
                            );
                          }
                        },
                  child: Text(context.l10n.apply),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class const _NumericField({
  required final String label,
  required final int? initialValue,
  required final String formKey,
  required final String? Function(int?)? validator,
  required final Map<String, dynamic> formData,
}) extends StatefulWidget {
  @override
  State<_NumericField> createState() => __NumericFieldState();
}

class __NumericFieldState() extends State<_NumericField> {
  final _controller = TextEditingController();
  @override
  void initState() {
    _controller.text = widget.initialValue?.toString() ?? '';
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: FormField<int>(
        initialValue: widget.initialValue,
        onSaved: (value) {
          widget.formData[widget.formKey] = value;
        },
        validator: widget.validator,
        builder: (FormFieldState<int> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.label, style: Styles.formLabel),
              const SizedBox(height: 6.0),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(errorText: field.errorText),
                onChanged: (value) {
                  field.didChange(int.tryParse(value));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class const _TextField({
  required final String label,
  required final String? initialValue,
  required final String formKey,
  required final Map<String, dynamic> formData,
  final String? description,
  final int? maxLength,
  final int? maxLines,
  final TextInputAction textInputAction = TextInputAction.next,
}) extends StatefulWidget {
  @override
  State<_TextField> createState() => __TextFieldState();
}

class __TextFieldState() extends State<_TextField> {
  final _controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: FormField<String>(
        initialValue: widget.initialValue,
        onSaved: (value) {
          widget.formData[widget.formKey] = value?.trim();
        },

        builder: (FormFieldState<String> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.label, style: Styles.formLabel),
              const SizedBox(height: 6.0),
              TextField(
                maxLength: widget.maxLength,
                maxLines: widget.maxLines,
                controller: _controller,
                decoration: InputDecoration(errorText: field.errorText),
                textInputAction: widget.textInputAction,
                onChanged: (value) {
                  field.didChange(value.trim());
                },
              ),
              if (widget.description != null) ...[
                const SizedBox(height: 6.0),
                Text(widget.description!, style: Styles.formDescription),
              ],
            ],
          );
        },
      ),
    );
  }
}
