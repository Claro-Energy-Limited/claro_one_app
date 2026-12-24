// Builds the catalogue and renders every use-case under every value of every
// add-on (spec 20261222-1719 section 5.8, task U4): the app's widgets show in
// each theme, language, text scale and phone width, with no error thrown.
import 'dart:io';

import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone_widgetbook/catalogue.dart';
import 'package:claroone_widgetbook/widgetbook_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use-case and the path Widgetbook gives it.
typedef Entry = ({String path, WidgetbookUseCase useCase});

/// Every use-case in the catalogue, with its path (folder/component/use-case,
/// lower case, dashes for spaces).
List<Entry> useCases(List<WidgetbookNode> nodes, [String prefix = '']) {
  String slug(String name) => name.toLowerCase().replaceAll(' ', '-');
  return [
    for (final node in nodes) ...[
      if (node is WidgetbookUseCase)
        (path: '$prefix${slug(node.name)}', useCase: node)
      else
        ...useCases(node.children ?? const [], '$prefix${slug(node.name)}/'),
    ],
  ];
}

/// The settings of one render, one value per add-on.
typedef Setting = ({
  ViewportData viewport,
  WidgetbookTheme<ThemeData> theme,
  Locale locale,
  double textScale,
});

Setting base() => (
  viewport: viewports.first,
  theme: themes.first,
  locale: locales.first,
  textScale: textScales.first,
);

/// Each value of each add-on once (the others at their first value), then
/// the hardest corner: dark, the last language, text 2.0, the smallest phone.
List<Setting> settings() {
  final first = base();
  return [
    first,
    for (final v in viewports.skip(1))
      (
        viewport: v,
        theme: first.theme,
        locale: first.locale,
        textScale: first.textScale,
      ),
    for (final t in themes.skip(1))
      (
        viewport: first.viewport,
        theme: t,
        locale: first.locale,
        textScale: first.textScale,
      ),
    for (final l in locales.skip(1))
      (
        viewport: first.viewport,
        theme: first.theme,
        locale: l,
        textScale: first.textScale,
      ),
    for (final s in textScales.skip(1))
      (
        viewport: first.viewport,
        theme: first.theme,
        locale: first.locale,
        textScale: s,
      ),
    (
      viewport: viewports.first,
      theme: themes.last,
      locale: locales.last,
      textScale: textScales.last,
    ),
  ];
}

/// The address that opens [entry] alone, with [setting] chosen in each add-on.
String route(Entry entry, Setting setting) {
  String group(String field, String value) =>
      FieldCodec.encodeQueryGroup({field: value});
  return Uri(
    path: '/',
    queryParameters: {
      'path': entry.path,
      'preview': '',
      'viewport': group('name', setting.viewport.name),
      'theme': group('name', setting.theme.name),
      'locale': group('name', languageName(setting.locale)),
      'text-scale': group('factor', setting.textScale.toStringAsFixed(2)),
    },
  ).toString();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final entries = useCases(directories);

  test('the catalogue has the start screen and every use-case is named', () {
    expect(entries.map((e) => e.path), contains('screens/startscreen/default'));
    final names = entries.map((e) => e.path).toList();
    expect(names.toSet().length, names.length, reason: 'a path repeats');
  });

  test('the add-ons offer what the spec asks for', () {
    expect(viewports.map((v) => v.width), [360, 411, 600]);
    expect(themes.map((t) => t.name), ['Light', 'Dark']);
    expect(locales.map((l) => l.languageCode).toSet(), {
      'en',
      'hi',
      'te',
      'mr',
    });
    expect(textScales, [1.0, 2.0]);
    expect(buildAddons().map((a) => a.groupName), [
      'viewport',
      'theme',
      'locale',
      'text-scale',
    ]);
  });

  test('the themes name fonts that this package bundles', () async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    for (final theme in themes) {
      final style = theme.data.textTheme.bodyMedium!;
      for (final family in [style.fontFamily!, ...style.fontFamilyFallback!]) {
        expect(manifest, contains('"family":"$family"'), reason: theme.name);
      }
    }
  });

  test('the Flutter version is pinned the same as the root app', () {
    String pin(String path) {
      final text = File(path).readAsStringSync();
      final m = RegExp(
        r'^  flutter: (\d\S*)\s*$',
        multiLine: true,
      ).firstMatch(text);
      expect(m, isNotNull, reason: '$path has no `flutter: <version>` pin');
      return m![1]!;
    }

    expect(
      pin('pubspec.yaml'),
      pin('../pubspec.yaml'),
      reason:
          'widgetbook/pubspec.yaml must pin the same Flutter as the '
          "app's pubspec.yaml (CI installs the app's pin): change both.",
    );
  });

  group('the naming convention U7 reads', () {
    final sources = {
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          // Comments are left out: they talk about these constructors too.
          f.path: f.readAsStringSync().replaceAll(RegExp('//.*'), ''),
    };
    final node = RegExp(r'Widgetbook(Component|UseCase|Folder)\(');
    final literal = RegExp(
      r"Widgetbook(Component|UseCase|Folder)\(\s*name:\s*'([A-Z][A-Za-z0-9 ]*)'",
    );

    test('every component, use-case and folder name is a literal', () {
      for (final MapEntry(key: path, value: text) in sources.entries) {
        expect(
          literal.allMatches(text).length,
          node.allMatches(text).length,
          reason:
              '$path: every name must be a plain string literal in '
              'PascalCase, e.g. WidgetbookUseCase(name: '
              "'DisabledWithReason'): U7 reads them.",
        );
      }
    });

    test('every component written in lib/ is listed in directories', () {
      final listed = {
        for (final e in entries)
          e.path.split('/')[e.path.split('/').length - 2],
      };
      final written = {
        for (final text in sources.values)
          for (final m in RegExp(
            r"WidgetbookComponent\(\s*name:\s*'([^']+)'",
          ).allMatches(text))
            m[1]!.toLowerCase(),
      };
      expect(
        written.difference(listed),
        isEmpty,
        reason:
            'These components are written but not in `directories` '
            '(lib/catalogue.dart), so they never show.',
      );
    });
  });

  for (final entry in entries) {
    for (final setting in settings()) {
      final label =
          '${entry.path}: ${setting.viewport.name}, ${setting.theme.name}, '
          '${setting.locale.languageCode}, text ${setting.textScale}';
      testWidgets(label, (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 1400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // A spinner or a skeleton never settles; with animations off it
        // stands still.
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );

        // The innermost add-on hands the test the use-case's own context.
        BuildContext? inside;
        await tester.pumpWidget(
          WidgetbookApp(onUseCaseContext: (c) => inside = c),
        );
        // Open the use-case with the add-ons set, the way the platform tells
        // the router a new address (as in a browser).
        final message = const JSONMethodCodec().encodeMethodCall(
          MethodCall('pushRouteInformation', {
            'location': route(entry, setting),
            'state': null,
          }),
        );
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/navigation',
          message,
          (_) {},
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(inside, isNotNull, reason: 'the use-case did not build');
        final context = inside!;
        expect(
          Theme.of(context).brightness,
          setting.theme.data.brightness,
          reason: 'theme',
        );
        expect(
          Localizations.localeOf(context).languageCode,
          setting.locale.languageCode,
          reason: 'language',
        );
        expect(
          MediaQuery.textScalerOf(context).scale(10),
          10 * setting.textScale,
          reason: 'text scale',
        );
        expect(
          MediaQuery.sizeOf(context).width,
          setting.viewport.width,
          reason: 'phone width',
        );
        // What the app's shell gives every screen (the review's probe: a
        // toast or dialog use-case needs these from `material_ui`).
        expect(ScaffoldMessenger.maybeOf(context), isNotNull);
        expect(Navigator.maybeOf(context), isNotNull);
        expect(
          Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          ),
          isNotNull,
        );
        // The use-case's own words come from the app's real translations.
        expect(AppLocalizations.of(context).appTitle, isNotEmpty);
      });
    }
  }
}
