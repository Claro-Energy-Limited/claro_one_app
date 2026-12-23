// Every feature folder has an architecture page, linked from the system page,
// and no link in a page is broken (crm-v2 spec 20261222-1719, N10).
import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show architectureProblems;
import 'seeded_folder.dart';

const index = 'docs/architecture/index.html';
const page = 'docs/architecture/features/start.html';

/// A drawn app with one feature, plus [files].
List<String> check(Map<String, String> files) => architectureProblems(
  seedFolder({
    'lib/ui/start/widgets/start_screen.dart': '',
    'lib/ui/core/theme/app_theme.dart': '',
    index: '<a href="features/start.html">Start</a>',
    page: '<a href="../index.html">System</a>',
    ...files,
  }),
);

void main() {
  test('a drawn app passes; only lib/ui/<feature> folders need a page', () {
    expect(
      check({
        'lib/domain/use_cases/submit.dart': '',
        'lib/domain/models/inventory/expected_line.dart': '',
        'lib/domain/visits/visit.dart': '',
        'lib/data/repositories/inventory/inventory_repository.dart': '',
      }),
      isEmpty,
    );
  });

  test('a feature folder with no page fails, named', () {
    const problem =
        'lib/ui/receipts: no architecture page. Draw it at '
        'docs/architecture/features/receipts.html.';
    expect(check({'lib/ui/receipts/thing.dart': ''}), [problem]);
  });

  test('a folder with no Dart file is not a feature', () {
    expect(check({'lib/ui/receipts/notes.txt': ''}), isEmpty);
  });

  test('a page the system page does not link fails', () {
    expect(check({index: '<p>nothing</p>'}), [
      '$index: does not link features/start.html.',
    ]);
  });

  test('single quotes and ./ link a page too', () {
    for (final link in [
      "<a href='features/start.html'>Start</a>",
      '<a href="./features/start.html">Start</a>',
    ]) {
      expect(check({index: link}), isEmpty, reason: link);
    }
  });

  test('a page whose feature is gone fails', () {
    const old = 'docs/architecture/features/receipts.html';
    const problem =
        '$old: a page for a feature that no longer exists. Remove it and its '
        'links.';
    expect(check({old: ''}), [problem]);
  });

  test('a missing system page fails', () {
    final root = seedFolder({'lib/ui/start/a.dart': '', page: ''});
    expect(architectureProblems(root), contains('$index: missing.'));
  });

  test('a broken link or src in a page fails, named', () {
    final links = [
      '<a href="../index.html#top">ok</a>',
      '<a href="https://example.com">ok</a><a href="#here">ok</a>',
      '<a href="gone.html">no</a><script src="../assets/no.js"></script>',
    ];
    final problems = check({page: links.join()});
    expect(problems, [
      '$page: broken link gone.html',
      '$page: broken link ../assets/no.js',
    ]);
  });
}
