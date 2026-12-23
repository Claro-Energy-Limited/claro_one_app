import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/literal_rules.dart';

/// The problems in one screen holding [source].
List<String> inScreen(String source) => literalProblems(source);

void main() {
  const refused = {
    'a hex colour': 'final c = Color(0xFF112233);',
    'an ARGB colour': 'final c = Color.fromARGB(255, 1, 2, 3);',
    'a Material colour': 'final c = Colors.red;',
    'a padding': 'const p = EdgeInsets.all(8);',
    'a one-sided padding': 'const p = EdgeInsets.only(left: 12.5);',
    'a padding over lines':
        'const p = EdgeInsets.symmetric(\n  horizontal: 16,\n);',
    'a gap': 'const g = SizedBox(height: 8);',
    'a square': 'const g = SizedBox.square(dimension: 24);',
    'an icon size': 'const i = Icon(null, size: 24);',
    'a font size': 'const s = TextStyle(fontSize: 14);',
    'a font': "const s = TextStyle(fontFamily: 'Roboto');",
    'a radius': 'final r = BorderRadius.circular(8);',
    'a corner': 'const r = Radius.circular(4);',
    'a duration': 'const d = Duration(milliseconds: 200);',
    'arithmetic': 'final p = EdgeInsets.all(Space.x2 * 3);',
    'a fallback': 'final p = EdgeInsets.all(gap ?? 8);',
    'a number beside a child':
        'final g = SizedBox(height: 8, child: Text(s, maxLines: 2));',
    'a faded colour': 'final c = p.accent.withValues(alpha: 0.12);',
    'an opacity': 'final c = p.accent.withOpacity(0.5);',
    'an alpha': 'final c = p.accent.withAlpha(30);',
    'an alpha after a call': 'final c = palette(context).fg.withAlpha(30);',
    'a mixed colour': 'final c = Color.lerp(a, b, 0.3);',
    'an HSL colour': 'final c = HSLColor.fromAHSL(1, 0, 0.5, 0.5);',
    'an HSV colour': 'final c = HSVColor.fromAHSV(1, 0, 0.5, 0.5);',
    "Material's durations": 'final d = Durations.medium2;',
    "Material's theme duration": 'final d = kThemeAnimationDuration;',
    'motion milliseconds':
        'final d = Duration(milliseconds: ClaroMotion.fadeIn.milliseconds);',
    'a font weight': 'const s = TextStyle(fontWeight: FontWeight.w700);',
  };

  for (final MapEntry(key: what, value: source) in refused.entries) {
    test('refuses $what', () {
      expect(inScreen(source), isNotEmpty);
    });
  }

  const allowed = {
    'ordinary numbers': 'final n = items.length + 1;\nconst retries = 3;',
    'theme values': 'const p = EdgeInsets.all(Space.x2);',
    'zero': 'const p = EdgeInsets.only(top: 0);\nconst d = Duration.zero;',
    'an index or a comparison':
        'final p = EdgeInsets.all(sizes[1]);\n'
        'final q = EdgeInsets.all(count > 1 ? a : b);',
    'a flex and a line count': "const t = Text('a', maxLines: 2);",
    'a token colour': 'final c = Theme.of(context).colorScheme.primary;',
    'comments': '// Colors.red, EdgeInsets.all(8)\n/* Duration(seconds: 1) */',
    'words in a string': "const s = 'Colors.red and width: 8 // not code';",
    'a ternary': 'final w = wide ? width : 3;',
    'a flex inside a gap':
        'final g = SizedBox(height: Space.tapTarget, '
        'child: Row(children: [Expanded(flex: 2, child: a)]));',
    'a callback inside a gap':
        'final g = SizedBox(width: double.infinity, child: FilledButton( '
        'onPressed: () => vm.select(index + 1), child: t));',
    'a line count inside a gap':
        'final g = SizedBox.expand(child: Text(s, maxLines: 2));',
    'an opacity inside a gap':
        'final g = SizedBox(width: Space.x8, '
        'child: Opacity(opacity: 0.5, child: a));',
    'a radius inside a padding':
        'final p = EdgeInsets.all(radii[2]);\n'
        'final q = EdgeInsets.all((gap ?? Space.x2));',
    'a token mix': 'final c = Color.lerp(a, b, t);',
    'a token weight':
        'const s = TextStyle(fontWeight: ClaroText.weightMedium);',
    'a transparent fill': 'const m = Material(color: Colors.transparent);',
    'a theme duration':
        'final d = ClaroMotion.fadeIn.durationFor(context);\n'
        'final e = ClaroMotion.fadeIn.easing;',
  };

  for (final MapEntry(key: what, value: source) in allowed.entries) {
    test('allows $what', () {
      expect(inScreen(source), isEmpty);
    });
  }

  test('a view model may hold a debounce, a screen may not', () {
    const debounce =
        'const wait = Duration(milliseconds: 300);\n'
        'final d = Durations.short1;';

    expect(literalProblems(debounce, motion: false), isEmpty);
    expect(literalProblems(debounce), hasLength(2));
    expect(
      literalProblems('final c = Colors.red;', motion: false),
      isNotEmpty,
      reason: 'a view model still takes its colours from the theme',
    );
  });

  test('a view model folder is checked without motion', () {
    final root = Directory.systemTemp.createTempSync('literals-');
    addTearDown(() => root.deleteSync(recursive: true));
    for (final path in [
      'lib/ui/search/view_models/search_view_model.dart',
      'lib/ui/search/widgets/search_screen.dart',
    ]) {
      File('${root.path}/$path')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('const d = Duration(milliseconds: 300);\n');
    }

    const screen = 'lib/ui/search/widgets/search_screen.dart';
    expect(findLiterals(root), [
      '$screen:1 motion: Duration(...) with a number',
    ]);
  });

  test('names the file and line, and leaves the theme folder alone', () {
    final root = Directory.systemTemp.createTempSync('literals-');
    addTearDown(() => root.deleteSync(recursive: true));
    for (final path in [
      'lib/ui/start/a.dart',
      'lib/ui/core/theme/b.dart',
      'lib/data/c.dart',
    ]) {
      File('${root.path}/$path')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync("const s = '''\n''';\nfinal c = Colors.red;\n");
    }

    final found = findLiterals(root);

    expect(found, hasLength(1));
    expect(found.single, startsWith('lib/ui/start/a.dart:3 '));
  });

  test("the app's own screens have none", () {
    expect(findLiterals(Directory('.')), isEmpty);
  });
}
