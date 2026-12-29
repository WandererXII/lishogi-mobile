import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// The app bar title of a screen with a board, on which the variant cannot be missed.
///
/// Some variants look the same as standard shogi. So all of them show a large icon and their name,
/// over the [subtitle], and explain themselves when touched. Standard shogi has the plain [title].
class const VariantTitle({
  required final Variant variant,

  /// The whole title for standard shogi.
  required final Widget title,

  /// Shown on a single line below the name of the variant.
  required final Widget subtitle,
  super.key,
}) extends StatelessWidget {
  /// The size of the text of the [subtitle].
  static const subtitleFontSize = 13.0;

  @override
  Widget build(BuildContext context) {
    if (variant == Variant.standard) return title;

    final colorScheme = ColorScheme.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(8.0)),
        onTap: () => _showVariantDialog(context, variant),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisSize: .min,
            children: [
              Icon(variant.icon, size: 34.0, color: colorScheme.primary),
              const SizedBox(width: 8.0),
              Flexible(
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [
                    AppBarTitleText(
                      variant.label(context.l10n),
                      minFontSize: 13.0,
                      maxFontSize: 18.0,
                    ),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: subtitleFontSize,
                        fontWeight: .normal,
                        height: 1.1,
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: .ellipsis,
                      child: subtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showVariantDialog(BuildContext context, Variant variant) => showAdaptiveDialog<void>(
  context: context,
  barrierDismissible: true,
  builder: (context) => PlatformAlertDialog(
    title: Text(variant.label(context.l10n)),
    content: Text(variant.description(context.l10n)),
    actions: [
      PlatformDialogAction(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.mobileOkButton),
      ),
    ],
  ),
);

extension VariantDisplay on Variant {
  /// The icon of the variant on lishogi.
  IconData get icon => Perf.of(this, hasClock: true).icon;

  /// The rules of the variant, in one sentence.
  String description(AppLocalizations l10n) => switch (this) {
    .standard => l10n.standardDescription,
    .minishogi => l10n.minishogiDescription,
    .chushogi => l10n.chushogiDescription,
    .annanshogi => l10n.annanshogiDescription,
    .kyotoshogi => l10n.kyotoshogiDescription,
    .checkshogi => l10n.checkshogiDescription,
    .dobutsu => l10n.dobutsuDescription,
  };
}
