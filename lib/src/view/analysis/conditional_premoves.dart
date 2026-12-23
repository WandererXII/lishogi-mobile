import 'package:auto_size_text/auto_size_text.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/notation.dart';
import 'package:lichess_mobile/src/model/common/usi.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

class const ConditionalPremoves(final AnalysisOptions options) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = analysisControllerProvider(options);
    final analysisState = ref.watch(ctrlProvider).requireValue;

    final lines = analysisState.forecast!.lines;
    // Else it only explains how to create the lines.
    final canAdd = analysisState.currentPremoveCandidate != null;

    // All of it scrolls, as there is little height left under the board of a phone.
    return ListView(
      // Above a bar floating over the view.
      padding: EdgeInsets.only(left: 4.0, right: 4.0, bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        if (analysisState.pendingMove != null &&
            analysisState.linesForPendingMove?.isNotEmpty == true) ...[
          _PlayAndSaveButton(options),
          const PlatformDivider(indent: 0),
        ],
        if (canAdd) ...[_AddVariationButton(options), const PlatformDivider(indent: 0)],
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const Divider(),
          _SavedVariation(
            options,
            startingNode: analysisState.liveMoveNode!,
            path: line,
            onTap: () {
              ref
                  .read(analysisControllerProvider(options).notifier)
                  .userJump(UsiPath.join(analysisState.pathToLiveMove!, line));
            },
          ),
        ],
        if (!canAdd) ...[
          if (lines.isNotEmpty) const PlatformDivider(indent: 0),
          _AddVariationButton(options),
        ],
      ],
    );
  }
}

class const _AddVariationButton(final AnalysisOptions options) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisState = ref.watch(analysisControllerProvider(options)).requireValue;

    final icon = analysisState.currentPremoveCandidate != null ? Icons.save : Icons.info;

    return InkWell(
      onTap: analysisState.currentPremoveCandidate != null
          ? ref.read(analysisControllerProvider(options).notifier).addCurrentPathAsPremove
          : null,
      child: Row(
        children: [
          Padding(padding: const EdgeInsets.all(8.0), child: Icon(icon)),
          Expanded(
            child: analysisState.currentPremoveCandidate != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        style: TextStyle(
                          color: ColorScheme.of(context).onSurface.withValues(alpha: 0.7),
                        ),
                        context.l10n.addCurrentVariation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      _Variation(
                        startingNode: analysisState.liveMoveNode!,
                        path: analysisState.currentPremoveCandidate!,
                        maxLines: 1,
                      ),
                    ],
                  )
                : Center(
                    child: AutoSizeText(
                      context.l10n.playVariationToCreateConditionalPremoves,
                      maxLines: 1,
                      minFontSize: 12,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class const _PlayAndSaveButton(final AnalysisOptions options) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisState = ref.watch(analysisControllerProvider(options)).requireValue;

    final followUpLines = analysisState.linesForPendingMove!.count((path) => path.size > 1);

    return FilledButton.icon(
      icon: const Icon(Icons.play_arrow),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            style: const TextStyle(fontWeight: FontWeight.bold),
            context.l10n.playX(
              moveText(
                ref.watch(moveNotationProvider),
                analysisState.liveMoveNode!.position,
                analysisState.pendingMove!.move,
              ),
            ),
          ),
          if (followUpLines > 0)
            Text(context.l10n.andSaveNbPremoveLines(followUpLines))
          else
            Text(context.l10n.noConditionalPremoves),
        ],
      ),
      onPressed: () {
        showConfirmDialog<void>(
          context,
          title: Text(context.l10n.confirmMove),
          onConfirm: ref
              .read(analysisControllerProvider(options).notifier)
              .playPendingMoveAndSaveForecast,
        );
      },
    );
  }
}

class const _SavedVariation(
  final AnalysisOptions options, {
  required final ViewNode startingNode,
  required final UsiPath path,
  final VoidCallback? onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsetsGeometry.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: _Variation(startingNode: startingNode, path: path, maxLines: 2),
            ),
            IconButton(
              onPressed: () {
                ref.read(analysisControllerProvider(options).notifier).removePremovePath(path);
              },
              icon: const Icon(CupertinoIcons.delete, size: 20),
              tooltip: context.l10n.delete,
            ),
          ],
        ),
      ),
    );
  }
}

class const _Variation({
  required final ViewNode startingNode,
  required final UsiPath path,
  required final int maxLines,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notation = ref.watch(moveNotationProvider);
    final branches = startingNode.branchesOn(path).toList(growable: false);
    final parents = [startingNode, ...branches];

    return Text(
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14),
      overflow: TextOverflow.ellipsis,
      branches
          .mapIndexed((i, branch) {
            final position = parents[i].position;
            return '${position.moveNumber}. ${moveText(notation, position, branch.playedMove.move)}';
          })
          .join(' '),
    );
  }
}
