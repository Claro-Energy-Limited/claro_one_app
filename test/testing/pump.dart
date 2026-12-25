import 'package:claroone/ui/core/l10n/app_l10n.dart';
import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [child] as the app would: its theme, words and a Material screen.
/// Animations are off (a loop never settles) unless [animations] is set.
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  bool animations = false,
  double textScale = 1,
  String language = 'en',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: Locale(language),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: !animations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: app!,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
  if (!animations) await tester.pumpAndSettle();
}

/// A phone 360 dp wide, for the length of the test.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Fails unless [text] on [background] is 4.5 to 1 or better (WCAG AA). For
/// what the contrast guideline skips: disabled controls.
void expectReadable(Color text, Color background, {required String what}) {
  expect((text.a, background.a), (1.0, 1.0), reason: '$what: opaque');
  final (a, b) = (text.computeLuminance(), background.computeLuminance());
  final ratio = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
  expect(ratio, greaterThanOrEqualTo(4.5), reason: what);
}

/// The colour [text] is drawn in.
Color textColour(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

/// [expectReadable] for each of [texts], drawn on [background].
void expectTextsReadable(
  WidgetTester tester,
  List<String> texts,
  Color background,
) {
  for (final text in texts) {
    expectReadable(textColour(tester, text), background, what: text);
  }
}

/// Light and dark: [texts] of the disabled [child] are readable on the screen,
/// and the two colours of its control's mark, which [mark] picks from the
/// theme, differ enough to see.
void testDisabledReadable(
  Widget child,
  List<String> texts, {
  required (Color, Color) Function(ThemeData, Set<WidgetState>) mark,
}) {
  for (final dark in [false, true]) {
    testWidgets('disabled is readable, ${dark ? 'dark' : 'light'}', (
      tester,
    ) async {
      await pumpInApp(tester, child, dark: dark);
      final theme = Theme.of(tester.element(find.byWidget(child)));

      expectTextsReadable(tester, texts, theme.scaffoldBackgroundColor);
      final (on, under) = mark(theme, {
        WidgetState.disabled,
        WidgetState.selected,
      });
      expectReadable(on, under, what: 'disabled mark');
    });
  }
}

/// Long Telugu words, the hard case for a layout.
final String longTelugu = 'తెలంగాణ రాష్ట్ర ప్రాజెక్టు ' * 4;

/// Long Hindi words.
final String longHindi = 'महाराष्ट्र सौर कृषि पंप योजना ' * 4;

/// Fails if [child] overflows on a 360 dp phone at text 2.0.
Future<void> expectFits(WidgetTester tester, Widget child) async {
  useSmallPhone(tester);
  await pumpInApp(tester, SingleChildScrollView(child: child), textScale: 2);
  expect(tester.takeException(), isNull);
}

/// Flutter's accessibility guidelines on what is shown: tap targets on both
/// platforms, labelled targets and text contrast.
Future<void> expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// [expectGuidelines] for [child], light and dark.
void testAccessible(String what, Widget child) {
  for (final dark in [false, true]) {
    testWidgets('$what meets the guidelines, ${dark ? 'dark' : 'light'}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, child, dark: dark);

      await expectGuidelines(tester);
      handle.dispose();
    });
  }
}
