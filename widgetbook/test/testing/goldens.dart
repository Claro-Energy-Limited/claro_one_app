// The golden set (crm-v2 spec 20261222-1719, section 5.8), for every shared
// widget and screen. A story is a Widgetbook use-case, so it is written once
// and the catalogue and the picture show the same thing. Each is photographed
// at 360 px, light, English, text scale 1.0; a component's first story also in
// dark, at 411 px, at 600 px, in Telugu, in Hindi and at text scale 2.0.
// Images land in goldens/ beside the test. Text is drawn as blocks
// (alchemist's CI mode), so a golden proves layout, not letterforms. Pictures
// show animations off, so a spinner stands still. Rules and limit:
// docs/harness/README.md, Goldens.

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:claroone/ui/core/l10n/app_l10n.dart';
import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One picture's settings.
class GoldenCase {
  const new({
    this.suffix = '',
    this.brightness = Brightness.light,
    this.width = 360,
    this.language = 'en',
    this.textScale = 1,
  });

  /// Added to the file name; empty for the base picture.
  final String suffix;
  final Brightness brightness;
  final double width;
  final String language;
  final double textScale;
}

/// The base picture, taken of every story.
const baseCase = GoldenCase();

/// The six more, taken of the first story.
const variationCases = [
  GoldenCase(suffix: 'dark', brightness: Brightness.dark),
  GoldenCase(suffix: 'w411', width: 411),
  GoldenCase(suffix: 'w600', width: 600),
  GoldenCase(suffix: 'te', language: 'te'),
  GoldenCase(suffix: 'hi', language: 'hi'),
  GoldenCase(suffix: 'text2x', textScale: 2),
];

/// A screen's height at each width, a common phone or small tablet in dp.
double _screenHeight(double width) => switch (width) {
  360 => 640,
  411 => 891,
  _ => 960,
};

/// `ClaroStatusPill` or `DisabledWithReason` as a file name's part.
String _snake(String name) => name
    .replaceAllMapped(RegExp('(?<=.)[A-Z]'), (m) => '_${m[0]}')
    .toLowerCase();

/// The golden tests of [component]: its use-cases are the stories, the first
/// one first. A [screen] fills a phone; a widget is as tall as its content.
void goldenSet(WidgetbookComponent component, {bool screen = false}) {
  final config = AlchemistConfig(
    platformGoldensConfig: const PlatformGoldensConfig(enabled: false),
    ciGoldensConfig: CiGoldensConfig(
      filePathResolver: (fileName, _) => 'goldens/$fileName.png',
    ),
  );
  AlchemistConfig.runWithConfig(
    config: config,
    run: () {
      var first = true;
      for (final story in component.useCases) {
        for (final golden in [baseCase, if (first) ...variationCases]) {
          final file = [
            _snake(component.name),
            _snake(story.name),
            if (golden.suffix.isNotEmpty) golden.suffix,
          ].join('_');
          final height = screen ? _screenHeight(golden.width) : null;
          unawaited(
            goldenTest(
              file,
              fileName: file,
              textScaleFactor: golden.textScale,
              constraints: BoxConstraints(
                minWidth: golden.width,
                maxWidth: golden.width,
                minHeight: height ?? 0,
                maxHeight: height ?? double.infinity,
              ),
              builder: () => _InApp(
                golden: golden,
                child: Builder(builder: story.builder),
              ),
            ),
          );
        }
        first = false;
      }
    },
  );
}

/// The app's real theme and words around a story, so it wraps with the bundled
/// fonts' measures.
class _InApp extends StatelessWidget {
  const new({required this.golden, required this.child});

  final GoldenCase golden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = golden.brightness == Brightness.light
        ? AppTheme.light(fontPackage: 'claroone')
        : AppTheme.dark(fontPackage: 'claroone');
    return Localizations(
      locale: Locale(golden.language),
      delegates: appLocalizationsDelegates,
      child: Theme(
        data: theme,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Material(color: theme.scaffoldBackgroundColor, child: child),
        ),
      ),
    );
  }
}
