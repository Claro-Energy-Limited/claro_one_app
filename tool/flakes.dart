// The flaky-test rule, crm-v2's (scripts/harness/flakes.mjs; crm-v2 spec
// 20261222-1719 section 5.12): a failed test file is re-run once, alone.
// Passing alone it is FLAKY, not clean: named in the summary and fixed in the
// next task. Unknown means no: only tests under [rerunFolders] are re-run, and
// of those none that its name or its code marks as about order or time.
import 'dart:convert';
import 'dart:io';

/// More failed files than this is a broken change, not chance.
const maxReruns = 5;

/// The only folders whose tests may be re-run. All of test/data/ and
/// test/domain/ holds the person's work, so their failures are the signal.
const rerunFolders = ['test/ui/', 'test/utils/', 'test/config/', 'test/tool/'];

/// A folder name, or a word of a file name, for work where order or time is
/// what is tested.
final _signalName = RegExp(
  r'[/_.-](outbox|sync\w*|migrations?|schema|timing|timeout|retry|idempotency|'
  r'race|concurren\w*)(?=[/_.-]|$)',
);

/// Code that waits on time, runs things at once, or opens a database.
final _signalCode = RegExp(
  r'\b(fakeAsync|Timer|Stopwatch|Future\.wait|NativeDatabase|'
  r'DatabaseConnection)\b',
);

/// Why the test file [path] under [root] is never re-run, or null when it may
/// be.
String? neverRerun(String path, String root) {
  if (!rerunFolders.any(path.startsWith)) {
    return 'not under ${rerunFolders.join(', ')}';
  }
  final word = _signalName.firstMatch(path)?[1];
  if (word != null) return 'its name says "$word"';
  final file = File('$root/$path');
  if (!file.existsSync()) return 'its file cannot be read';
  final use = _signalCode.firstMatch(file.readAsStringSync())?[1];
  return use == null ? null : 'it uses $use';
}

/// A path handed to a shell, so nothing else is accepted.
final _plain = RegExp(r'^(?!.*\.\.)test/[A-Za-z0-9_./-]+_test\.dart$');

/// A failed file, and the first test that failed in it.
typedef Failed = ({String path, String first});

/// What became of a failed run: `flaky` passed alone; `note` says why it
/// still fails when `ok` is false.
typedef Settled = ({bool ok, List<Failed> flaky, String note});

Settled _refuse(String note) => (ok: false, flaky: const [], note: note);

/// The failed files in a report, and how many failures it ties to no file.
typedef Failures = ({List<Failed> files, int unplaced});

/// The failures in a `flutter test --file-reporter json:...` report, or null
/// when the run did not reach its end.
Failures? failedFiles(String report, String root) {
  final base = '${root.replaceAll(r'\', '/')}/'.toLowerCase();
  final suites = <Object?, String>{};
  final tests = <Object?, ({Object? suite, String name})>{};
  final failed = <String, String>{};
  var unplaced = 0;
  var finished = false;
  for (final line in const LineSplitter().convert(report)) {
    if (!line.startsWith('{')) continue;
    final Map<String, dynamic> event;
    try {
      event = jsonDecode(line) as Map<String, dynamic>;
    } on FormatException {
      // A line cut off: the run was killed while writing it.
      return null;
    }
    switch (event['type']) {
      case 'suite':
        final suite = event['suite'] as Map<String, dynamic>;
        final path = '${suite['path']}'.replaceAll(r'\', '/');
        suites[suite['id']] = path.toLowerCase().startsWith(base)
            ? path.substring(base.length)
            : path;
      case 'testStart':
        final test = event['test'] as Map<String, dynamic>;
        tests[test['id']] = (suite: test['suiteID'], name: '${test['name']}');
      case 'testDone' || 'error':
        if (event['type'] == 'testDone' && event['result'] == 'success') {
          continue;
        }
        final test = tests[event['testID']];
        final path = suites[test?.suite];
        if (path == null) {
          unplaced += 1;
        } else {
          failed.putIfAbsent(path, () => test!.name);
        }
      case 'done':
        finished = event['success'] != null;
    }
  }
  if (!finished) return null;
  return (
    files: [
      for (final MapEntry(:key, :value) in failed.entries)
        (path: key, first: value),
    ],
    unplaced: unplaced,
  );
}

/// Decides a failed test run. [rerun] runs one file alone and answers whether
/// it passed.
Future<Settled> settle({
  required String report,
  required String root,
  required Future<bool> Function(String path) rerun,
}) async {
  final failures = failedFiles(report, root);
  if (failures != null && failures.unplaced > 0) {
    return _refuse(
      'There is a failure the report does not tie to a file: nothing is '
      're-run.',
    );
  }
  final failed = failures?.files;
  if (failed == null || failed.isEmpty) {
    return _refuse(
      'The run did not finish, or names no failed test file: nothing is '
      're-run.',
    );
  }
  final odd = failed.where((f) => !_plain.hasMatch(f.path));
  if (odd.isNotEmpty) {
    return _refuse('Not a test file of this repo: ${odd.first.path}.');
  }
  final signal = [
    for (final (:path, first: _) in failed)
      if (neverRerun(path, root) case final why?) '$path ($why)',
  ];
  if (signal.isNotEmpty) {
    return _refuse('Never re-run: ${signal.join(', ')}.');
  }
  if (failed.length > maxReruns) {
    return _refuse(
      '${failed.length} test files failed, more than chance explains '
      '($maxReruns at most are re-run).',
    );
  }
  for (final file in failed) {
    if (!await rerun(file.path)) {
      return _refuse('${file.path} failed again alone: a real failure.');
    }
  }
  return (ok: true, flaky: failed, note: '');
}
