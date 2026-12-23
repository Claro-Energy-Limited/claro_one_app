import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light takes its colours from the light tokens', () {
    final theme = AppTheme.light();

    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, ClaroColorsLight.accent);
    expect(theme.colorScheme.onPrimary, ClaroColorsLight.onAccent);
    expect(theme.colorScheme.surface, ClaroColorsLight.surface);
    expect(theme.colorScheme.onSurface, ClaroColorsLight.fg);
    expect(theme.colorScheme.error, ClaroColorsLight.danger);
    expect(theme.scaffoldBackgroundColor, ClaroColorsLight.ground);
    expect(theme.extension<ClaroPalette>(), same(ClaroPalette.light));
  });

  test('dark takes its colours from the dark tokens', () {
    final theme = AppTheme.dark();

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, ClaroColorsDark.surface);
    expect(theme.colorScheme.onSurface, ClaroColorsDark.fg);
    expect(theme.scaffoldBackgroundColor, ClaroColorsDark.ground);
    expect(theme.extension<ClaroPalette>(), same(ClaroPalette.dark));
  });

  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    final name = theme.brightness.name;

    test('$name text has the token sizes and the three families', () {
      final body = theme.textTheme.bodyMedium!;

      expect(body.fontSize, ClaroText.body);
      expect(body.height, ClaroText.bodyLineHeight / ClaroText.body);
      expect(body.fontFamily, ClaroFont.sans);
      expect(body.fontFamilyFallback, [
        'Noto Sans Devanagari',
        'Noto Sans Telugu',
      ]);
      expect(theme.textTheme.headlineMedium!.fontSize, ClaroText.display);
      expect(theme.textTheme.bodyLarge!.fontSize, ClaroText.field);
    });

    test('$name buttons are at least 48 px, with the control radius', () {
      final style = theme.filledButtonTheme.style!;

      expect(style.minimumSize!.resolve({}), const Size(48, 48));
      expect(
        style.shape!.resolve({}),
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(ClaroRadius.control)),
        ),
      );
    });

    testWidgets('$name text and buttons are readable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                const Text('Body text'),
                FilledButton(onPressed: () {}, child: const Text('Filled')),
                OutlinedButton(onPressed: () {}, child: const Text('Outline')),
                TextButton(onPressed: () {}, child: const Text('Text')),
              ],
            ),
          ),
        ),
      );

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
