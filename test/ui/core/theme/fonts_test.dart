// Every family the theme names is in pubspec.yaml, its files exist, and an
// OFL licence file sits beside each.
import 'dart:io';

import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// What is missing for [families] in the app under [root]; empty when fine.
List<String> fontProblems(Iterable<String> families, Directory root) {
  final pubspec =
      loadYaml(File('${root.path}/pubspec.yaml').readAsStringSync()) as YamlMap;
  final declared = {
    for (final f
        in (pubspec['flutter'] as YamlMap)['fonts'] as YamlList? ?? const [])
      (f as YamlMap)['family']: [
        for (final font in f['fonts'] as YamlList)
          '${(font as YamlMap)['asset']}',
      ],
  };
  final problems = <String>[];
  for (final family in families) {
    final assets = declared[family];
    if (assets == null) {
      problems.add('$family: no font in pubspec.yaml');
      continue;
    }
    for (final asset in assets) {
      final file = File('${root.path}/$asset');
      if (!file.existsSync()) problems.add('$family: no file $asset');
      if (!File('${file.parent.path}/OFL.txt').existsSync()) {
        problems.add('$family: no OFL.txt beside $asset');
      }
    }
  }
  return problems;
}

/// A seeded app whose pubspec declares `Seeded`, with [files] in it.
Directory seedApp(List<String> files) {
  final root = Directory.systemTemp.createTempSync('fonts-');
  addTearDown(() => root.deleteSync(recursive: true));
  File('${root.path}/pubspec.yaml').writeAsStringSync(
    'flutter:\n  fonts:\n    - family: Seeded\n      fonts:\n'
    '        - asset: fonts/seeded.ttf\n',
  );
  for (final path in files) {
    File('${root.path}/$path').createSync(recursive: true);
  }
  return root;
}

void main() {
  test('every family the theme names is bundled with its licence', () {
    final families = {
      for (final theme in [AppTheme.light(), AppTheme.dark()])
        for (final style in [
          theme.textTheme.bodyMedium!,
          theme.textTheme.titleLarge!,
        ]) ...[style.fontFamily!, ...style.fontFamilyFallback!],
    };

    expect(families, hasLength(3));
    expect(fontProblems(families, Directory('.')), isEmpty);
  });

  test('a font without a licence file is named', () {
    final root = seedApp(['fonts/seeded.ttf']);

    expect(fontProblems(['Seeded'], root), [
      'Seeded: no OFL.txt beside fonts/seeded.ttf',
    ]);
  });

  test('a missing file and an undeclared family are named', () {
    final root = seedApp(['fonts/OFL.txt']);

    expect(fontProblems(['Seeded', 'Other'], root), [
      'Seeded: no file fonts/seeded.ttf',
      'Other: no font in pubspec.yaml',
    ]);
  });
}
