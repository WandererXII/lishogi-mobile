import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/node_annotations.dart';
import 'package:lichess_mobile/src/widgets/move_tree.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shogiground/shogiground.dart';

void main() {
  group('glyphsText', () {
    test('joins the symbols of the glyphs', () {
      expect(glyphsText([Glyph.interesting, Glyph.zugzwang]), '!?⨀');
    });

    test('is empty without glyphs', () {
      expect(glyphsText([]), '');
    });
  });

  group('makeAnnotation', () {
    test('uses only the first glyph', () {
      expect(
        makeAnnotation([Glyph.good, Glyph.blunder]),
        const Annotation(symbol: '!', color: Colors.lightGreen),
      );
    });

    test('returns null without glyphs', () {
      expect(makeAnnotation([]), isNull);
    });
  });
}
