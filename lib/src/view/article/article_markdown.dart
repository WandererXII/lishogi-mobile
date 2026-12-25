import 'dart:math' as math;

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';

/// The body of an article, understood as the site does (`Markdown.scala` in lishogi).
class const ArticleMarkdown({
  required final String data,

  /// The width available, which no image exceeds.
  required final double maxWidth,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MarkdownBody(
      data: tameMarkdown(data),
      extensionSet: _extensionSet,
      softLineBreak: true,
      fitContent: false,
      listItemCrossAxisAlignment: .start,
      styleSheet: _styleSheet(context),
      imageBuilder: (uri, title, alt) =>
          _ArticleImage(uri: uri, alt: alt ?? '', maxWidth: maxWidth),
      onTapLink: (text, href, title) {
        if (articleLink(href) case final link?) {
          ref.read(appLinksServiceProvider).onLinkifyOpen(context, link);
        }
      },
    );
  }

  static MarkdownStyleSheet _styleSheet(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final text = theme.textTheme.bodyLarge!.copyWith(fontSize: 17.0, height: 1.6);
    final codeBackground = colorScheme.surfaceContainerHighest;
    TextStyle heading(double fontSize) =>
        text.copyWith(fontSize: fontSize, height: 1.3, fontWeight: FontWeight.bold);

    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: text,
      a: Styles.linkStyle(context),
      h1: heading(26.0),
      h2: heading(23.0),
      h3: heading(20.0),
      h4: heading(18.0),
      h5: heading(17.0),
      h6: heading(17.0),
      h1Padding: const EdgeInsets.only(top: 20.0),
      h2Padding: const EdgeInsets.only(top: 20.0),
      h3Padding: const EdgeInsets.only(top: 12.0),
      h4Padding: const EdgeInsets.only(top: 12.0),
      blockSpacing: 12.0,
      listBullet: text,
      listIndent: 28.0,
      blockquote: text.copyWith(color: colorScheme.onSurfaceVariant),
      blockquotePadding: const EdgeInsets.fromLTRB(16.0, 4.0, 8.0, 4.0),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: colorScheme.outlineVariant, width: 4.0)),
      ),
      code: text.copyWith(
        fontFamily: 'monospace',
        fontSize: 15.0,
        height: 1.5,
        backgroundColor: codeBackground,
      ),
      codeblockPadding: const EdgeInsets.all(12.0),
      codeblockDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: const BorderRadius.all(Radius.circular(8.0)),
      ),
      tableHead: text.copyWith(fontSize: 15.0, height: 1.4, fontWeight: FontWeight.bold),
      tableBody: text.copyWith(fontSize: 15.0, height: 1.4),
      tableHeadAlign: TextAlign.left,
      tableBorder: TableBorder.all(color: colorScheme.outlineVariant),
      tableCellsPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      tableColumnWidth: const _CellColumnWidth(),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
    );
  }
}

/// An image of an article: as large as it is, but not wider than the screen.
class const _ArticleImage({
  required final Uri uri,
  required final String alt,
  required final double maxWidth,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final url = lichessUri('/').resolveUri(uri);
    final fallback = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisSize: .min,
        spacing: 8.0,
        children: [
          Icon(Icons.broken_image_outlined, color: ColorScheme.of(context).onSurfaceVariant),
          if (alt.isNotEmpty)
            Flexible(
              child: Text(alt, style: TextStyle(color: ColorScheme.of(context).onSurfaceVariant)),
            ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: url.isScheme('https') || url.isScheme('http')
          ? HttpNetworkImageWidget(
              url.toString(),
              semanticLabel: alt.isNotEmpty ? alt : null,
              cacheWidth: (maxWidth * MediaQuery.devicePixelRatioOf(context)).round(),
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}

/// As wide as the content of the column, but a long text wraps instead of making one long line.
///
/// It has to be an [IntrinsicColumnWidth]: only then does [MarkdownBody] let the table scroll
/// sideways.
class const _CellColumnWidth() extends IntrinsicColumnWidth {
  static const _maxWidth = 240.0;

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      math.min(super.minIntrinsicWidth(cells, containerWidth), _maxWidth);

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      math.min(super.maxIntrinsicWidth(cells, containerWidth), _maxWidth);
}

/// What the link [href] of an article opens, null if nothing: a link to a part of the page, or one
/// that is not for the web.
LinkableElement? articleLink(String? href) {
  // Browsers ignore spaces and control characters around, and inside, the scheme.
  final url = href?.replaceAll(RegExp(r'[\x00-\x20]'), '') ?? '';
  if (url.isEmpty || url.startsWith('#')) return null;

  final parsed = Uri.tryParse(url);
  if (parsed == null) return null;
  final base = lichessUri('/');
  final uri = base.resolveUri(parsed);

  if (uri.isScheme('mailto')) return UrlElement(uri.toString());
  if (!uri.isScheme('http') && !uri.isScheme('https') || uri.host.isEmpty) return null;

  if (uri.host == base.host && uri.port == base.port) {
    if (uri.pathSegments case ['@', final username]) return UserTagElement('@$username');
  }
  return UrlElement(_withoutTracking(uri).toString());
}

final _trackingParameter = RegExp(
  r'^(?:amp;)?(?:utm_\w+|gclid|gclsrc|_ga)(?:=.*)?$',
  caseSensitive: false,
);

Uri _withoutTracking(Uri uri) {
  if (!uri.hasQuery) return uri;
  final parameters = uri.query.split('&');
  final kept = parameters.where((parameter) => !_trackingParameter.hasMatch(parameter)).toList();
  if (kept.length == parameters.length) return uri;
  // `Uri.replace` cannot remove the query.
  final [address, ...] = uri.toString().split('?');
  return Uri.parse(
    [
      address,
      if (kept.isNotEmpty) '?${kept.join('&')}',
      if (uri.hasFragment) '#${uri.fragment}',
    ].join(),
  );
}

/// Limits what would nest too deep, as the site does before it reads the markdown.
@visibleForTesting
String tameMarkdown(String text) => text
    .replaceAll(RegExp('_{6,}'), '___')
    .split('\n')
    .map(
      (line) => '>'.allMatches(line).length > 15
          ? line.replaceAll('>', '').trim()
          : line.replaceFirst(RegExp(r'^\s*(?:>\s*){5,}'), '> ' * 5),
    )
    .join('\n');

/// The site has the tables, strikethrough and autolinks of GitHub, but not its task lists nor its
/// footnotes.
final _extensionSet = md.ExtensionSet(
  const [md.FencedCodeBlockSyntax(), md.TableSyntax(), _NoSpecialBlockSyntax()],
  [_MentionSyntax(), md.InlineHtmlSyntax(), _StrikethroughSyntax(), md.AutolinkExtensionSyntax()],
);

/// Reads html blocks and indented code as text: the site shows html as it is written, and only has
/// code between fences.
class const _NoSpecialBlockSyntax() extends md.ParagraphSyntax {
  @override
  bool canParse(md.BlockParser parser) =>
      parser.current.content.trim().isNotEmpty &&
      (const md.HtmlBlockSyntax().canParse(parser) || const md.CodeBlockSyntax().canParse(parser));
}

/// Needs two tildes: a single one is often a range, as in `10~20`.
class _StrikethroughSyntax() extends md.DelimiterSyntax {
  this
    : super(
        '~+',
        requiresDelimiterRun: true,
        allowIntraWord: true,
        startCharacter: 0x7E,
        tags: [md.DelimiterTag('del', 2)],
      );
}

/// A link to the profile of `@user`.
class _MentionSyntax() extends md.InlineSyntax {
  // The lookahead with its back reference takes the whole name or nothing, like `{2,30}+` in Java.
  this : super(r'(?<![\w@#/])@(?=([\w-]{2,30}))\1(?![@\w-]|\.\w)', startCharacter: 0x40);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.text('a', match[0]!)..attributes['href'] = '/@/${match[1]}');
    return true;
  }
}
