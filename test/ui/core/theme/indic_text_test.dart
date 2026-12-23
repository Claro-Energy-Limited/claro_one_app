// Hindi (and so Marathi) and Telugu draw from the fonts in the app, with no
// network. A string set in the theme must take exactly the space it takes in
// its bundled family alone, and not the space of the test's block font.
import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fonts.dart';

double widthOf(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  setUpAll(loadBundledFonts);

  // One word each, with no space or punctuation: Geist draws those, and the
  // width must come from the script's family alone.
  const samples = {
    'Noto Sans Devanagari': 'स्थापना',
    'Noto Sans Telugu': 'త్వరలో',
  };

  for (final MapEntry(key: family, value: words) in samples.entries) {
    testWidgets('$family draws its script in the theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: Text(words)),
        ),
      );
      final style = DefaultTextStyle.of(tester.element(find.text(words))).style;

      expect(style.fontFamilyFallback, contains(family));
      final alone = TextStyle(
        fontFamily: family,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        letterSpacing: style.letterSpacing,
      );
      final drawn = widthOf(words, style);
      expect(drawn, closeTo(widthOf(words, alone), 0.5));
      final blocks = alone.copyWith(fontFamily: 'not bundled');
      expect((drawn - widthOf(words, blocks)).abs(), greaterThan(10));
    });
  }
}
