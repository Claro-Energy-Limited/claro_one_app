import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/golden_rules.dart';
import 'seeded_folder.dart';

void main() {
  test('600 images pass, 601 fail', () {
    expect(goldenLimitProblem(List.filled(600, 1)), isNull);
    expect(
      goldenLimitProblem(List.filled(601, 1)),
      contains('601 golden images, over the limit of 600'),
    );
  });

  test('30 MB passes, one byte more fails', () {
    expect(goldenLimitProblem([goldenByteLimit]), isNull);
    expect(
      goldenLimitProblem([goldenByteLimit, 1]),
      contains('over the limit of 30 MB'),
    );
  });

  test('the totals are the count and the size', () {
    expect(
      goldenTotals([1024 * 1024, 512 * 1024]),
      startsWith('2 golden images, 1.50 MB'),
    );
  });

  test('only the PNGs in goldens folders are counted', () {
    final root = seedFolder({
      'test/a/goldens/one.png': 'x',
      'widgetbook/test/goldens/two.png': 'x',
      'test/a/failures/one_testImage.png': 'x',
      'test/a/goldens/notes.txt': 'x',
      'assets/three.png': 'x',
    });

    expect([
      for (final f in goldenImages(root)) f.uri.pathSegments.last,
    ], unorderedEquals(['one.png', 'two.png']));
  });

  test('a failed run names each changed golden, and is cleared', () {
    final root = seedFolder({
      'test/a/failures/one_dark_testImage.png': 'x',
      'test/a/failures/one_dark_masterImage.png': 'x',
      'test/b/goldens/two.png': 'x',
    });

    expect(changedGoldens(root), ['test/a/goldens/one_dark.png']);

    clearGoldenFailures(root);
    expect(changedGoldens(root), isEmpty);
    expect(Directory('${root.path}/test/b/goldens').listSync(), hasLength(1));
  });

  test('a golden test of its own is refused, in either test folder', () {
    final root = seedFolder({
      'test/a/one_golden_test.dart': "void main() => goldenTest('x');",
      'test/b_test.dart': 'final m = matchesGoldenFile(1);',
      'test/c_test.dart': "// goldenTest(\nfinal s = 'matchesGoldenFile(';",
      'widgetbook/test/d_test.dart': 'void main() => goldenTest();',
      'widgetbook/test/e_test.dart': 'final m = matchesGoldenFile(1);',
      'widgetbook/test/testing/goldens.dart': 'void f() => goldenTest();',
      'widgetbook/test/catalogue_golden_test.dart': 'void f() => goldenSet();',
    });

    const own =
        'only goldenSet draws pictures (add a use-case to the catalogue): ';
    expect(misplacedGoldenTests(root), [
      'golden tests live in widgetbook/test: test/a/one_golden_test.dart',
      'golden tests live in widgetbook/test: test/b_test.dart',
      '${own}widgetbook/test/d_test.dart',
      '${own}widgetbook/test/e_test.dart',
    ]);
  });
}
