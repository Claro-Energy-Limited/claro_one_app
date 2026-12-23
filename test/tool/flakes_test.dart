// A test file that fails and then passes alone is flaky: named, not hidden
// (crm-v2 spec 20261222-1719 section 5.12, v2's rule).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show recordFlaky;
import '../../tool/flakes.dart';
import 'seeded_folder.dart';

/// A JSON report: one suite per file, failing where [failing] says.
String report(
  Map<String, bool> failing, {
  bool? done = false,
  String root = '/repo',
}) {
  final lines = <Map<String, Object?>>[];
  var id = 0;
  for (final MapEntry(key: path, value: fails) in failing.entries) {
    id += 1;
    lines.addAll([
      {
        'type': 'suite',
        'suite': {'id': id, 'path': '$root/$path'},
      },
      {
        'type': 'testStart',
        'test': {'id': id + 100, 'suiteID': id, 'name': 'case $id'},
      },
      {
        'type': 'testDone',
        'testID': id + 100,
        'result': fails ? 'failure' : 'success',
      },
    ]);
  }
  lines.add({'type': 'done', 'success': done});
  return lines.map(jsonEncode).join('\n');
}

/// Settles a run in which the files of [failing] ran, each file holding
/// [code].
Future<Settled> run(
  Map<String, bool> failing, {
  bool passes = true,
  bool? done = false,
  String code = '',
  List<String>? reran,
  List<String> extra = const [],
}) {
  final root = seedFolder({for (final path in failing.keys) path: code}).path;
  return settle(
    report: [report(failing, done: done, root: root), ...extra].join('\n'),
    root: root,
    rerun: (path) async {
      reran?.add(path);
      return passes;
    },
  );
}

const plain = 'test/ui/a_test.dart';

void main() {
  test('a file that passes alone is flaky, and only it is re-run', () async {
    final reran = <String>[];
    final settled = await run({
      plain: true,
      'test/ui/b_test.dart': false,
    }, reran: reran);
    expect(reran, [plain]);
    expect(settled.ok, isTrue);
    expect(settled.flaky.single.path, plain);
    expect(settled.flaky.single.first, 'case 1');
  });

  test('a file that fails again is a real failure', () async {
    final settled = await run({plain: true}, passes: false);
    expect(settled.ok, isFalse);
    expect(settled.flaky, isEmpty);
    expect(settled.note, contains('failed again'));
  });

  test('tests of each allowed folder are re-run', () async {
    for (final path in [
      'test/ui/start/widgets/start_screen_test.dart',
      'test/utils/async_test.dart',
      'test/config/environment_test.dart',
      'test/tool/trace_test.dart',
    ]) {
      expect((await run({path: true})).ok, isTrue, reason: path);
    }
  });

  test('a test of any other folder is never re-run', () async {
    const local = 'test/data/services/local';
    for (final path in [
      '$local/synced_store/migrations_test.dart',
      '$local/synced_store/synced_store_database_test.dart',
      '$local/schema_v3_to_v4_test.dart',
      'test/data/services/api/idempotency_key_test.dart',
      'test/data/services/api/retry_test.dart',
      'test/data/services/api/timeout_test.dart',
      'test/data/repositories/sites/sites_repository_test.dart',
      'test/domain/models/inventory/expected_line_test.dart',
      'test/main_test.dart',
      'test/other/a_test.dart',
    ]) {
      final reran = <String>[];
      final settled = await run({plain: true, path: true}, reran: reran);
      expect(settled.ok, isFalse, reason: path);
      expect(reran, isEmpty);
      expect(settled.note, contains('$path (not under test/ui/'));
    }
  });

  test('a name about order or time is never re-run anywhere', () async {
    for (final path in [
      'test/ui/outbox/list_test.dart',
      'test/ui/sync_badge_test.dart',
      'test/ui/syncing_test.dart',
      'test/ui/migration_test.dart',
      'test/ui/migrations/a_test.dart',
      'test/ui/schema_test.dart',
      'test/ui/start/start_timing_test.dart',
      'test/ui/timeout_test.dart',
      'test/utils/retry_test.dart',
      'test/utils/idempotency_key_test.dart',
      'test/utils/race_test.dart',
      'test/utils/concurrency_test.dart',
    ]) {
      final reran = <String>[];
      final settled = await run({path: true}, reran: reran);
      expect(settled.ok, isFalse, reason: path);
      expect(reran, isEmpty);
      expect(settled.note, contains('$path (its name says'));
    }
  });

  test('code that waits, races or opens a database is never re-run', () async {
    for (final use in [
      'fakeAsync',
      'Timer',
      'Stopwatch',
      'Future.wait',
      'NativeDatabase',
      'DatabaseConnection',
    ]) {
      final reran = <String>[];
      final settled = await run(
        {plain: true},
        code: 'void main() => $use();',
        reran: reran,
      );
      expect(settled.ok, isFalse, reason: use);
      expect(reran, isEmpty);
      expect(settled.note, contains('$plain (it uses $use)'));
    }
  });

  test('a file that cannot be read is never re-run', () {
    final root = seedFolder({}).path;
    expect(neverRerun(plain, root), 'its file cannot be read');
  });

  test('a run that did not finish is not re-run', () async {
    for (final settling in [
      () => run({plain: true}, done: null),
      () => run({}),
      () => run({plain: false}),
      // Killed while writing: the last line is cut off.
      () => run({plain: true}, extra: ['{"type":"testSta']),
    ]) {
      final settled = await settling();
      expect(settled.ok, isFalse);
      expect(settled.note, contains('did not finish'));
    }
  });

  test('a failure tied to no file stops the re-run', () async {
    final reran = <String>[];
    final settled = await run(
      {plain: true},
      reran: reran,
      extra: [
        jsonEncode({'type': 'error', 'testID': 999}),
      ],
    );
    expect(settled.ok, isFalse);
    expect(reran, isEmpty);
    expect(settled.note, contains('does not tie to a file'));
  });

  test('more failed files than chance explains are not re-run', () async {
    final many = {
      for (var i = 0; i <= maxReruns; i++) 'test/ui/t${i}_test.dart': true,
    };
    final reran = <String>[];
    expect((await run(many, reran: reran)).ok, isFalse);
    expect(reran, isEmpty);
  });

  test('a path that is not a plain test file is not re-run', () async {
    for (final path in ['test/ui/a & b_test.dart', 'test/../x_test.dart']) {
      final reran = <String>[];
      final settled = await settle(
        report: report({path: true}),
        root: '/repo',
        rerun: (p) async {
          reran.add(p);
          return true;
        },
      );
      expect(settled.note, contains('Not a test file'));
      expect(reran, isEmpty);
    }
  });

  test('an error after a pass also counts as a failure', () async {
    final settled = await run(
      {plain: false},
      extra: [
        jsonEncode({'type': 'error', 'testID': 101}),
      ],
    );
    expect(settled.flaky.single.path, plain);
  });

  group('a flaky test is recorded', () {
    const flaky = [(path: plain, first: 'case 1')];
    const line = 'FLAKY  $plain (failed in the run, passed alone): case 1';

    /// Records [flaky] in [root] and returns what was printed.
    List<String> record(
      Directory root, {
      String summary = '',
      Map<String, String> environment = const {},
    }) {
      final printed = <String>[];
      runZoned(
        () => recordFlaky(
          flaky,
          jsonl: '${root.path}/flaky.jsonl',
          summary: summary,
          environment: environment,
        ),
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, text) => printed.add(text),
        ),
      );
      return printed;
    }

    test('on GitHub: a warning, the run page and the artifact', () {
      final root = seedFolder({'summary.md': 'before\n'});
      final printed = record(
        root,
        summary: '${root.path}/summary.md',
        environment: {'CI': 'true'},
      );
      expect(printed, [
        '      $line',
        '::warning file=$plain::flaky: failed in the run, passed alone',
      ]);
      expect(
        File('${root.path}/summary.md').readAsStringSync(),
        'before\n- $line\n',
      );
      expect(
        File('${root.path}/flaky.jsonl').readAsStringSync(),
        '{"path":"$plain","first":"case 1"}\n',
      );
    });

    test('on a laptop: the output and the artifact, appended to', () {
      final root = seedFolder({'flaky.jsonl': 'earlier\n'});
      expect(record(root), ['      $line']);
      expect(
        File('${root.path}/flaky.jsonl').readAsStringSync(),
        'earlier\n{"path":"$plain","first":"case 1"}\n',
      );
    });
  });
}
