import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/view/article/article_cover.dart';
import 'package:lichess_mobile/src/view/article/article_markdown.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tool/mock_server/src/article_data.dart';
import '../../test_provider_scope.dart';

class _FakeAppLinksService(super.ref) extends AppLinksService {
  static final opened = <LinkableElement>[];

  @override
  Future<void> onLinkifyOpen(BuildContext context, LinkableElement link) async => opened.add(link);
}

/// All the pieces of text that are shown, with their style.
List<TextSpan> _spans(WidgetTester tester) {
  final spans = <TextSpan>[];
  for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
    widget.text.visitChildren((span) {
      if (span is TextSpan && span.text != null) spans.add(span);
      return true;
    });
  }
  return spans;
}

String _text(WidgetTester tester) =>
    tester.widgetList<RichText>(find.byType(RichText)).map((w) => w.text.toPlainText()).join('\n');

void _tapLink(WidgetTester tester, String text) {
  final span = _spans(tester).firstWhere((span) => span.text == text);
  (span.recognizer! as TapGestureRecognizer).onTap!();
}

void main() {
  setUp(_FakeAppLinksService.opened.clear);

  Future<void> pumpMarkdown(WidgetTester tester, String data, {Size? size}) async {
    final app = await makeTestProviderScopeApp(
      tester,
      surfaceSize: size ?? const Size(340, 700),
      overrides: {
        appLinksServiceProvider: appLinksServiceProvider.overrideWith(_FakeAppLinksService.new),
      },
      home: Scaffold(
        body: SingleChildScrollView(child: ArticleMarkdown(data: data, maxWidth: 340)),
      ),
    );
    await tester.pumpWidget(app);
    await tester.pump();
  }

  group('ArticleMarkdown', () {
    testWidgets('shows html as it is written', (tester) async {
      await pumpMarkdown(tester, '''
<div class="big">A <b>block</b></div>

And <kbd>inline</kbd>, a &amp; b

<!-- a comment -->''');

      expect(_text(tester), contains('<div class="big">A <b>block</b></div>'));
      expect(_text(tester), contains('And <kbd>inline</kbd>, a & b'));
      expect(_text(tester), contains('<!-- a comment -->'));
    });

    testWidgets('breaks lines where the text does, and has no indented code', (tester) async {
      await pumpMarkdown(tester, 'One\ntwo\n\n    three');

      expect(_text(tester), contains('One\ntwo'));
      final three = _spans(tester).firstWhere((span) => span.text!.contains('three'));
      expect(three.style?.fontFamily, isNot('monospace'));
    });

    testWidgets('strikes through between two tildes only', (tester) async {
      await pumpMarkdown(tester, '~~gone~~ and 10~20 or 30~40');

      expect(_text(tester), contains('gone and 10~20 or 30~40'));
      final struck = _spans(tester)
          .where((span) => span.style?.decoration == TextDecoration.lineThrough)
          .map((span) => span.text);
      expect(struck, ['gone']);
    });

    testWidgets('links mentions, addresses and pages', (tester) async {
      await pumpMarkdown(
        tester,
        'Hi @Kaede_1! See [this](/article/abc), https://example.com/@nobody and `@code`, '
        'not me@example.com or [here](#part) or [bad](javascript:alert(1)).',
      );

      for (final text in ['@Kaede_1', 'this', 'https://example.com/@nobody', 'here', 'bad']) {
        _tapLink(tester, text);
      }
      expect(_FakeAppLinksService.opened.map((link) => link.originText), [
        '@Kaede_1',
        'https://lishogi.org/article/abc',
        'https://example.com/@nobody',
      ]);
      final code = _spans(tester).firstWhere((span) => span.text == '@code');
      expect(code.recognizer, null);
    });

    testWidgets('scrolls a wide table and a long line of code sideways', (tester) async {
      await pumpMarkdown(tester, '''
| One | Two | Three | Four |
| --- | --- | --- | --- |
| ${'long text ' * 12} | ${'long text ' * 12} | c | d |

```
${'code ' * 60}
```''');

      expect(tester.takeException(), null);
      for (final text in ['Four', 'code']) {
        final scrollable = tester.state<ScrollableState>(
          find
              .ancestor(
                of: find.textContaining(text, findRichText: true).first,
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(scrollable.position.axis, Axis.horizontal);
        expect(scrollable.position.maxScrollExtent, greaterThan(0));
      }
    });

    testWidgets('shows the text of an image that cannot be loaded', (tester) async {
      await pumpMarkdown(tester, '![A diagram](data:image/png;base64,AAAA)');

      expect(find.text('A diagram'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('shows the article that has everything', (tester) async {
      for (final size in [const Size(320, 600), const Size(1000, 800)]) {
        await pumpMarkdown(
          tester,
          articleSeeds.first.translations['en']!.body.replaceAll('{origin}', 'https://lishogi.org'),
          size: size,
        );
        expect(tester.takeException(), null);
        expect(_text(tester), contains('Thank you for reading!'));
      }
    });
  });

  test('articleLink', () {
    String? open(String? href) => articleLink(href)?.originText;

    expect(open('/study/abc#3'), 'https://lishogi.org/study/abc#3');
    expect(open('study/abc'), 'https://lishogi.org/study/abc');
    expect(open('/@/Kaede'), '@Kaede');
    expect(open('https://lishogi.org/@/Kaede'), '@Kaede');
    expect(open('https://example.com/@/Kaede'), 'https://example.com/@/Kaede');
    expect(open('mailto:a@example.com'), 'mailto:a@example.com');
    expect(open('https://example.com/?utm_source=x&a=1&gclid=2#b'), 'https://example.com/?a=1#b');
    expect(open('https://example.com/?utm_source=x#b'), 'https://example.com/#b');

    for (final href in [
      null,
      '',
      '#part',
      'javascript:alert(1)',
      ' JavaScript:alert(1)',
      'java\nscript:alert(1)',
      'vbscript:x',
      'data:text/html,x',
      'file:///etc/hosts',
      'intent://x',
      'https://',
      'http://[',
    ]) {
      expect(open(href), null, reason: href);
    }
  });

  test('tameMarkdown limits the nesting', () {
    expect(tameMarkdown('a ${'_' * 40} b'), 'a ___ b');
    expect(tameMarkdown('> > > > > > > deep'), '> > > > > deep');
    expect(tameMarkdown('${'>' * 40} deep'), 'deep');
    expect(tameMarkdown('> a\n\nb > c'), '> a\n\nb > c');
  });

  test('articleGradient is the one of the site', () {
    // From the algorithm of Gradient.scala, computed apart.
    Color hsl(int h, int s, int l) =>
        HSLColor.fromAHSL(1, h.toDouble(), s / 100, l / 100).toColor();
    final gradient = articleGradient('mockArt3');
    expect(gradient.colors, [hsl(178, 68, 43), hsl(226, 53, 33), hsl(238, 45, 15)]);
    // 158 degrees.
    final end = gradient.end as Alignment;
    expect(end.x, closeTo(0.336, 0.001));
    expect(end.y, closeTo(1.477, 0.001));
    expect(gradient.begin, -end);
  });
}
