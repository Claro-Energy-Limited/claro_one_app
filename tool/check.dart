// The app's checks, one definition each (crm-v2 spec 20261222-1645 §5.4,
// tasks B3 and B4). The git hooks (.githooks/) and GitHub
// (.github/workflows/ci.yml) both run them through this file, so a check
// means the same thing on a laptop and in CI.
//
//   dart run tool/check.dart <check> [<check> ...]
//   dart run tool/check.dart pre-commit | pre-push | all
//
// Each failure says what is wrong and what to do; exit 1 on any failure.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'flakes.dart';
import 'golden_rules.dart';
import 'import_rules.dart';
import 'literal_rules.dart';
import 'release_security.dart';

/// The coverage floor (spec §7): lines of the app's own code, generated files
/// left out. Lowering it needs the owner's approval, like any change here.
const coverageFloor = 90.0;

/// The Android release build per ABI at skeleton stage (spec §7), in bytes.
const int apkBudget = 25 * 1024 * 1024;

/// Folders whose Dart files are generated, never written by hand.
const generated = [
  'lib/ui/core/l10n/generated/',
  'lib/data/services/api/generated/',
  'lib/ui/core/theme/generated/',
];

typedef Check = Future<String?> Function();

final Map<String, Check> checks = {
  'format': format,
  'analyze': analyze,
  'imports': imports,
  'literals': literals,
  'secrets': secrets,
  'test': test,
  'goldens': goldens,
  'goldens-limit': goldensLimit,
  'l10n': l10n,
  'bundle': bundle,
  'drift': drift,
  'docs': docs,
  'spec': spec,
  'size': size,
  'release-security': releaseSecurity,
  'release-apk-security': releaseApkSecurity,
  'widgetbook': widgetbook,
  'widgetbook-quick': () => widgetbook(build: false),
};

const groups = {
  'pre-commit': ['format', 'analyze', 'imports', 'literals', 'secrets'],
  'pre-push': [
    'test',
    'goldens-limit',
    'l10n',
    'bundle',
    'drift',
    'docs',
    'release-security',
    'widgetbook-quick',
  ],
  'all': [
    'format',
    'analyze',
    'imports',
    'literals',
    'secrets',
    'test',
    'goldens-limit',
    'l10n',
    'bundle',
    'drift',
    'docs',
    'release-security',
    'widgetbook',
  ],
};

Future<void> main(List<String> args) async {
  final names = [
    for (final a in args) ...groups[a] ?? [a],
  ];
  final unknown = names.where((n) => !checks.containsKey(n)).toList();
  if (names.isEmpty || unknown.isNotEmpty) {
    final all = [...checks.keys, ...groups.keys].join('|');
    print('Usage: dart run tool/check.dart <$all> ...');
    if (unknown.isNotEmpty) print('Unknown: ${unknown.join(', ')}');
    exit(2);
  }
  var failed = 0;
  for (final name in names) {
    final clock = Stopwatch()..start();
    final problem = await checks[name]!();
    final took = (clock.elapsedMilliseconds / 1000).toStringAsFixed(1);
    if (problem == null) {
      print('PASS  $name (${took}s)');
    } else {
      failed += 1;
      final lines = problem.trimRight().split('\n').map((l) => '      $l');
      print('FAIL  $name (${took}s)\n${lines.join('\n')}');
    }
  }
  exit(failed == 0 ? 0 : 1);
}

/// Runs a command; returns its output when it fails, null when it passes.
Future<String?> run(
  String command,
  List<String> args, {
  String? hint,
  String? folder,
}) async {
  final r = await Process.run(
    command,
    args,
    workingDirectory: folder,
    runInShell: Platform.isWindows,
  );
  if (r.exitCode == 0) return null;
  return [
    r.stdout,
    r.stderr,
    ?hint,
  ].where((s) => '$s'.trim().isNotEmpty).join('\n');
}

String git(List<String> args) {
  final r = Process.runSync('git', args);
  if (r.exitCode != 0) {
    throw ProcessException('git', args, '${r.stderr}', r.exitCode);
  }
  return '${r.stdout}'.trim();
}

/// A path with forward slashes, the same on Windows and Linux.
String slashes(String path) => path.replaceAll(r'\', '/');

/// The base a branch is compared with: CI sets CHECK_BASE; unset or empty
/// means a local run.
String? get checkBase {
  final base = Platform.environment['CHECK_BASE'];
  return base == null || base.isEmpty ? null : base;
}

/// The files this branch changes against its base (CI: the pull request's
/// base; locally: origin/main).
List<String> changedFiles() {
  final base = checkBase ?? 'origin/main';
  try {
    final out = git(['diff', '--name-only', '$base...HEAD']);
    return out.split('\n').where((l) => l.isNotEmpty).toList();
  } on ProcessException {
    return [];
  }
}

Future<String?> format() => run('dart', [
  'format',
  '--output=none',
  '--set-exit-if-changed',
  '.',
], hint: 'Run: dart format .');

Future<String?> analyze() => run('flutter', [
  'analyze',
  '--fatal-infos',
  '--fatal-warnings',
], hint: 'Fix each issue above; the rules are in analysis_options.yaml.');

/// The layers stay apart: the rules are in tool/import_rules.yaml, the
/// reasons in docs/harness/import-rules.md.
Future<String?> imports() async {
  final rules = ImportRules.parse(File(rulesPath).readAsStringSync());
  final problems = findViolations(Directory('.'), rules);
  return problems.isEmpty ? null : problems.join('\n');
}

/// Colours, sizes, fonts and durations come from the theme: the rules are at
/// the top of tool/literal_rules.dart.
Future<String?> literals() async {
  final problems = findLiterals(Directory('.'));
  if (problems.isEmpty) return null;
  return '${problems.join('\n')}\nTake it from the theme '
      '(lib/ui/core/theme), e.g. Space.x2 or Theme.of(context).';
}

/// Secrets (gitleaks): the staged change before a commit, the branch's
/// commits in CI.
Future<String?> secrets() async {
  final which = await Process.run(Platform.isWindows ? 'where' : 'which', [
    'gitleaks',
  ], runInShell: Platform.isWindows);
  if (which.exitCode != 0) {
    return 'gitleaks is not installed. Install it (Windows: winget install '
        'Gitleaks.Gitleaks; macOS: brew install gitleaks; Linux: the release '
        'binary), then commit again.';
  }
  final base = checkBase;
  final scope = base == null
      ? ['--pre-commit', '--staged']
      : ['--log-opts=$base..HEAD'];
  return await run(
    'gitleaks',
    ['git', ...scope, '--redact', '--no-banner', '--exit-code', '1'],
    hint:
        'Remove the secret from the change; never commit a key, even a '
        'test one.',
  );
}

/// Unit and widget tests, with the coverage floor; golden tests are the
/// `goldens` check. A failed test file is re-run once, alone
/// (tool/flakes.dart).
Future<String?> test() async {
  const reportPath = 'build/test-results.json';
  final report = File(reportPath);
  report.parent.createSync(recursive: true);
  if (report.existsSync()) report.deleteSync();
  final failed = await run('flutter', [
    'test',
    '--coverage',
    '--exclude-tags',
    'golden',
    '--file-reporter',
    'json:$reportPath',
  ]);
  if (failed != null) {
    final settled = await settle(
      report: report.existsSync() ? report.readAsStringSync() : '',
      root: Directory.current.path,
      rerun: (path) async => await run('flutter', ['test', path]) == null,
    );
    if (!settled.ok) return '$failed\n${settled.note}';
    final env = Platform.environment;
    recordFlaky(
      settled.flaky,
      jsonl: 'build/flaky.jsonl',
      summary: env['GITHUB_STEP_SUMMARY'] ?? '',
      environment: env,
    );
  }
  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) return 'flutter test wrote no coverage/lcov.info';
  var found = 0;
  var hit = 0;
  String? file;
  for (final line in lcov.readAsLinesSync()) {
    if (line.startsWith('SF:')) file = slashes(line.substring(3));
    // Only lib/: tool/ code is tested too, but it is not the app.
    final mine =
        file != null &&
        file.startsWith('lib/') &&
        !generated.any(file.contains) &&
        !file.endsWith('.g.dart');
    if (!mine) continue;
    if (line.startsWith('LF:')) found += int.parse(line.substring(3));
    if (line.startsWith('LH:')) hit += int.parse(line.substring(3));
  }
  final percent = found == 0 ? 100.0 : hit * 100 / found;
  final shown = percent.toStringAsFixed(1);
  print('      coverage: $shown% of $found lines (floor $coverageFloor%)');
  if (percent < coverageFloor) {
    return 'Coverage $shown% is under the floor of $coverageFloor%. Add '
        'tests for the lines coverage/lcov.info shows as missed.';
  }
  return null;
}

/// What to do about a changed golden: on a laptop the diff images are on disk.
String _goldenAdvice(Map<String, String> environment) {
  const artifact = 'the golden-failures artifact';
  final diffs = environment['CI'] == 'true'
      ? artifact
      : 'widgetbook/test/failures/ here, and in CI $artifact';
  return 'Diff images: $diffs. Goldens are compared only on the pinned Linux '
      'runner; if the change is meant, commit the images of the '
      'goldens-from-runner artifact (docs/harness/README.md, Goldens).';
}

/// What holds on any machine: the images are within their limit
/// (tool/golden_rules.dart), and no golden test is outside widgetbook/.
/// Prints the count and size.
({String totals, List<String> problems}) _goldenRules(Directory root) {
  final sizes = [for (final file in goldenImages(root)) file.lengthSync()];
  final totals = goldenTotals(sizes);
  print('      $totals');
  final over = goldenLimitProblem(sizes);
  return (totals: totals, problems: [...misplacedGoldenTests(root), ?over]);
}

/// The part of the goldens checked before a push, without drawing them.
Future<String?> goldensLimit() async {
  final problems = _goldenRules(Directory.current).problems;
  return problems.isEmpty ? null : problems.join('\n');
}

/// The golden pictures, drawn and compared, then the rules above. Only the
/// pinned Linux runner's verdict counts: another system draws the edges of a
/// few shapes a pixel apart. A changed picture is named here, on GitHub's run
/// page and on the pull request; its diff images are in failures/.
Future<String?> goldens() async {
  final root = Directory.current;
  clearGoldenFailures(root);
  final failed =
      await run('flutter', ['pub', 'get'], folder: 'widgetbook') ??
      await run('flutter', ['test', '--tags', 'golden'], folder: 'widgetbook');
  final rules = _goldenRules(root);
  final changed = changedGoldens(root);
  reportGoldens(rules.totals, changed, Platform.environment);
  final problems = [
    ?failed,
    for (final path in changed) 'changed: $path',
    if (changed.isNotEmpty) _goldenAdvice(Platform.environment),
    ...rules.problems,
  ];
  return problems.isEmpty ? null : problems.join('\n');
}

/// On GitHub: the [totals] and each [changed] golden on the run page, and an
/// error on the pull request for each.
void reportGoldens(
  String totals,
  List<String> changed,
  Map<String, String> environment,
) {
  if (environment['CI'] == 'true') {
    for (final path in changed) {
      print('::error file=$path::golden changed: see artifact golden-failures');
    }
  }
  final summary = environment['GITHUB_STEP_SUMMARY'] ?? '';
  if (summary.isEmpty) return;
  File(summary).writeAsStringSync(
    [
      totals,
      if (changed.isNotEmpty) ...[
        '',
        'Changed goldens (diff images: artifact `golden-failures`):',
        for (final path in changed) '- `$path`',
      ],
      '',
    ].join('\n'),
    mode: FileMode.append,
  );
}

/// Names each flaky test: in this check's output, on GitHub's run page (the
/// [summary] file, empty off GitHub) and in [jsonl] (CI keeps it as an
/// artifact).
void recordFlaky(
  List<Failed> flaky, {
  required String jsonl,
  required String summary,
  required Map<String, String> environment,
}) {
  for (final (:path, :first) in flaky) {
    final line = 'FLAKY  $path (failed in the run, passed alone): $first';
    print('      $line');
    if (environment['CI'] == 'true') {
      print('::warning file=$path::flaky: failed in the run, passed alone');
    }
    if (summary.isNotEmpty) {
      File(summary).writeAsStringSync('- $line\n', mode: FileMode.append);
    }
    File(jsonl).writeAsStringSync(
      '${jsonEncode({'path': path, 'first': first})}\n',
      mode: FileMode.append,
    );
  }
}

/// Translations: the generated code is current, and no key is missing in
/// hi, te or mr.
Future<String?> l10n() async {
  final failed = await run('flutter', ['gen-l10n']);
  if (failed != null) return failed;
  final stale = git([
    'status',
    '--porcelain',
    '--',
    'lib/ui/core/l10n/generated',
  ]);
  if (stale.isNotEmpty) {
    return 'The generated translations were out of date:\n$stale\n'
        'Run flutter gen-l10n and commit the result.';
  }
  final report = File('build/untranslated_messages.json');
  if (report.existsSync()) {
    final missing =
        jsonDecode(report.readAsStringSync()) as Map<String, dynamic>;
    if (missing.values.any((v) => (v as List<dynamic>).isNotEmpty)) {
      return 'Keys missing a translation (every word ships in en, hi, te '
          'and mr):\n${jsonEncode(missing)}';
    }
  }
  return null;
}

const _manifestKeys = {'bundleVersion', 'crmV2Commit', 'files'};
final _sha256 = RegExp(r'^[0-9a-f]{64}$');

final _commit = RegExp(r'^[0-9a-f]{7,40}$');

/// The manifest holds only what crm-v2 writes (spec 20261222-1815): its three
/// names, a whole-number version, a commit id, and sha256 values under
/// `files`, as a JSON writer lays them out. .gitleaks.toml lets a 64-hex value
/// pass in this file, so no other value may hide here, not even under a
/// repeated name (which decoding would drop). Null when the shape is right.
String? manifestShape(String text) {
  const ask = '; ask the lead.';
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return 'bundle/MANIFEST.json is not JSON$ask';
  }
  if (decoded is! Map<String, dynamic>) {
    return 'bundle/MANIFEST.json is not a JSON object$ask';
  }
  if (text != '${const JsonEncoder.withIndent('  ').convert(decoded)}\n') {
    return 'bundle/MANIFEST.json is not laid out as crm-v2 writes it (a '
        'repeated name, or edited by hand)$ask';
  }
  final extra = decoded.keys.where((k) => !_manifestKeys.contains(k));
  if (extra.isNotEmpty) {
    return 'bundle/MANIFEST.json has names crm-v2 never writes: '
        '${extra.join(', ')}$ask';
  }
  final version = decoded['bundleVersion'];
  final commit = decoded['crmV2Commit'];
  if (version is! int || commit is! String || !_commit.hasMatch(commit)) {
    return 'bundle/MANIFEST.json needs a whole-number bundleVersion and a '
        'crmV2Commit of 7 to 40 lowercase hex characters$ask';
  }
  final files = decoded['files'];
  if (files is! Map<String, dynamic>) {
    return 'bundle/MANIFEST.json has no files list$ask';
  }
  final notHashes = files.entries.where(
    (e) => e.value is! String || !_sha256.hasMatch(e.value as String),
  );
  if (notHashes.isNotEmpty) {
    return 'bundle/MANIFEST.json lists values that are not sha256 hashes: '
        '${notHashes.map((e) => e.key).join(', ')}$ask';
  }
  return null;
}

/// `bundle/` comes from crm-v2 only: its files match MANIFEST.json, and only
/// crm-v2's bundle branch changes it.
Future<String?> bundle() async {
  final branch =
      Platform.environment['GITHUB_HEAD_REF'] ??
      git(['rev-parse', '--abbrev-ref', 'HEAD']);
  final touched = changedFiles().where((f) => f.startsWith('bundle/'));
  if (touched.isNotEmpty && branch != 'bundle/crm-v2') {
    return 'bundle/ is written only by crm-v2; ask the lead. This branch '
        'changes:\n${touched.join('\n')}';
  }
  final manifest = File('bundle/MANIFEST.json');
  if (!manifest.existsSync()) {
    if (Directory('bundle').existsSync()) {
      return 'bundle/ has no MANIFEST.json; ask the lead.';
    }
    print('      no bundle yet (it arrives from crm-v2, task A2)');
    return null;
  }
  final text = manifest.readAsStringSync();
  final shape = manifestShape(text);
  if (shape != null) return shape;
  final json = jsonDecode(text) as Map<String, dynamic>;
  final listed = (json['files'] as Map<String, dynamic>).cast<String, String>();
  final problems = <String>[];
  for (final MapEntry(key: path, value: hash) in listed.entries) {
    final file = File('bundle/$path');
    if (!file.existsSync()) {
      problems.add('missing: $path');
    } else if (sha256.convert(file.readAsBytesSync()).toString() != hash) {
      problems.add('changed: $path');
    }
  }
  final present = Directory('bundle')
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => slashes(f.path).substring('bundle/'.length))
      .where((p) => p != 'MANIFEST.json' && !listed.containsKey(p));
  problems.addAll(present.map((p) => 'not in MANIFEST.json: $p'));
  if (problems.isEmpty) return null;
  return 'bundle/ does not match MANIFEST.json; ask the lead:\n'
      '${problems.join('\n')}';
}

/// drift: a database needs saved schemas, which its migration tests (in
/// `flutter test`) read.
Future<String?> drift() async {
  final lib = Directory('lib');
  final databases = lib.existsSync()
      ? lib
            .listSync(recursive: true)
            .whereType<Directory>()
            .where((d) => slashes(d.path).endsWith('/database'))
      : const <Directory>[];
  if (databases.isEmpty) {
    print('      no database yet');
    return null;
  }
  if (!Directory('drift_schemas').existsSync()) {
    return 'There is a database but no drift_schemas/: run drift_dev schema '
        'dump and add migration tests.';
  }
  return null;
}

/// Whether the relative link [target] in the file [from] leads somewhere.
bool linkResolves(String from, String target) {
  final path = Uri.file(from).resolve(target).toFilePath();
  return File(path).existsSync() || Directory(path).existsSync();
}

/// A link to the web, or to a place in the same page, is not checked.
final _notAFile = RegExp('^([a-z]+:|#)');

const _architecture = 'docs/architecture';

/// The folders that hold a feature, `lib/ui/<feature>/`: each needs its own
/// architecture page. `ui/core` is shared. Data and domain folders are not
/// features: a feature's page draws what it uses.
List<String> featureFolders(Directory root) {
  final ui = Directory('${root.path}/lib/ui');
  if (!ui.existsSync()) return [];
  return [
    for (final child in ui.listSync().whereType<Directory>())
      if (slashes(child.path).split('/').last case final name
          when name != 'core' &&
              child
                  .listSync(recursive: true)
                  .any((f) => f.path.endsWith('.dart')))
        'lib/ui/$name',
  ]..sort();
}

/// The architecture is drawn (docs/architecture/, as crm-v2 draws its own):
/// a system page, a page per feature that it links, and no broken link.
List<String> architectureProblems(Directory root) {
  const index = '$_architecture/index.html';
  final problems = <String>[];
  final system = File('${root.path}/$index');
  final systemText = system.existsSync() ? system.readAsStringSync() : null;
  if (systemText == null) problems.add('$index: missing.');
  final pagesOfFeatures = <String>{};
  for (final folder in featureFolders(root)) {
    final page = 'features/${folder.split('/').last}.html';
    pagesOfFeatures.add('$_architecture/$page');
    final linked = RegExp(
      '\\bhref\\s*=\\s*["\'](\\./)?${RegExp.escape(page)}["\']',
    );
    if (!File('${root.path}/$_architecture/$page').existsSync()) {
      problems.add(
        '$folder: no architecture page. Draw it at $_architecture/$page.',
      );
    } else if (systemText != null && !linked.hasMatch(systemText)) {
      problems.add('$index: does not link $page.');
    }
  }
  final drawn = Directory('${root.path}/$_architecture');
  if (!drawn.existsSync()) return problems;
  final link = RegExp(r'\b(?:href|src)\s*=\s*"([^"]+)"');
  final pages = drawn
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.html'));
  for (final page in pages) {
    final name = slashes(page.path).substring(root.path.length + 1);
    if (name.startsWith('$_architecture/features/') &&
        !pagesOfFeatures.contains(name)) {
      problems.add(
        '$name: a page for a feature that no longer exists. Remove it and its '
        'links.',
      );
    }
    for (final m in link.allMatches(page.readAsStringSync())) {
      final target = m[1]!.split('#').first.split('?').first;
      if (target.isEmpty || _notAFile.hasMatch(m[1]!)) continue;
      if (!linkResolves(page.path, target)) {
        problems.add('$name: broken link ${m[1]}');
      }
    }
  }
  return problems;
}

const _piecesPath = 'bundle/harness/v2-pieces.json';
const _parityPath = 'docs/harness/parity.md';

/// Each piece of v2's harness that the bundle names has a line in the parity
/// list: its app counterpart in backticks, "planned, task N3", or "not
/// needed:" with the reason. Null while the bundle carries no list.
List<String>? parityProblems(Directory root) {
  final pieces = File('${root.path}/$_piecesPath');
  if (!pieces.existsSync()) return null;
  final Object? decoded;
  try {
    decoded = jsonDecode(pieces.readAsStringSync());
  } on FormatException {
    return ['$_piecesPath is not JSON; ask the lead.'];
  }
  if (decoded case final Map<String, dynamic> named
      when named.values.every(
        (v) => v is List && v.every((n) => n is String),
      )) {
    return _unanswered(root, named);
  }
  return ['$_piecesPath is not lists of names; ask the lead.'];
}

/// The [named] pieces that the parity list does not answer.
List<String> _unanswered(Directory root, Map<String, dynamic> named) {
  final list = File('${root.path}/$_parityPath');
  final row = RegExp(r'^\| `([^`]+)` \|([^|\n]*)\|', multiLine: true);
  final answer = RegExp(
    r'^(`[^`]+`|planned, tasks? [A-Z]+\d+|not needed: *[A-Za-z])',
  );
  final answered = {
    if (list.existsSync())
      for (final m in row.allMatches(list.readAsStringSync()))
        if (answer.hasMatch(m[2]!.trim())) m[1]!,
  };
  return [
    for (final MapEntry(key: kind, value: names) in named.entries)
      for (final name in names as List<dynamic>)
        if (!answered.contains(name))
          '$_parityPath: no answer for `$name` ($kind).',
  ];
}

/// Docs: specs and ADRs carry front matter, every relative link in a Markdown
/// file resolves, the architecture is drawn, and the parity list is complete.
Future<String?> docs() async {
  final problems = <String>[];
  final files = git(['ls-files', '*.md']).split('\n').where((f) => f != '');
  final link = RegExp(r'\]\(([^)\s]+)\)');
  final kept = RegExp(r'^docs/(specs|adr)/\d{8}-\d{4}-[a-z0-9-]+\.md$');
  final code = RegExp(r'```[\s\S]*?```');
  for (final path in files) {
    final text = File(path).readAsStringSync().replaceAll('\r\n', '\n');
    if (kept.hasMatch(path)) {
      final front = RegExp(r'^---\n([\s\S]*?)\n---\n').firstMatch(text);
      for (final key in ['title', 'status', 'owner', 'reviewed']) {
        final has = RegExp('^$key:', multiLine: true);
        if (front == null || !has.hasMatch(front[1]!)) {
          problems.add('$path: front matter has no $key');
        }
      }
    }
    for (final m in link.allMatches(text.replaceAll(code, ''))) {
      final target = m[1]!.split('#').first;
      if (target.isEmpty || RegExp('^[a-z]+:').hasMatch(target)) continue;
      if (!linkResolves(path, target)) {
        problems.add('$path: broken link $target');
      }
    }
  }
  problems.addAll(architectureProblems(Directory.current));
  final parity = parityProblems(Directory.current);
  if (parity == null) {
    print('      no bundle yet, so no v2 pieces to answer (task A2)');
  }
  problems.addAll(parity ?? const []);
  return problems.isEmpty ? null : problems.join('\n');
}

/// The pull request names its spec: `spec <YYYYMMDD-HHMM>` in its title or
/// description, and the spec is in docs/specs/ (or, for the lead's harness
/// work, `crm-v2 spec <id>`). CI only: it reads PR_TITLE and PR_BODY.
Future<String?> spec() async {
  final env = Platform.environment;
  final text = '${env['PR_TITLE'] ?? ''}\n${env['PR_BODY'] ?? ''}';
  if (RegExp(r'crm-v2 spec \d{8}-\d{4}').hasMatch(text)) return null;
  final id = RegExp(r'\bspec (\d{8}-\d{4})\b').firstMatch(text)?[1];
  if (id == null) {
    return 'The pull request names no spec: add "spec <YYYYMMDD-HHMM>" to '
        'its title or description.';
  }
  final specs = Directory('docs/specs');
  final found =
      specs.existsSync() &&
      specs.listSync().any(
        (f) => slashes(f.path).split('/').last.startsWith('$id-'),
      );
  if (found) return null;
  return 'The pull request names spec $id, which is not in docs/specs/.';
}

/// The APKs of `flutter build apk --release`.
const apkFolder = 'build/app/outputs/flutter-apk';

List<File> releaseApks() {
  final dir = Directory(apkFolder);
  if (!dir.existsSync()) return [];
  return dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('-release.apk'))
      .toList();
}

/// The Android release build's size per ABI (after
/// `flutter build apk --split-per-abi`).
Future<String?> size() async {
  final apks = releaseApks();
  if (apks.isEmpty) {
    return 'No release APK in $apkFolder: run flutter build apk --release '
        '--split-per-abi first.';
  }
  final over = <String>[];
  for (final apk in apks) {
    final name = apk.uri.pathSegments.last;
    final mb = apk.lengthSync() / 1024 / 1024;
    print('      $name: ${mb.toStringAsFixed(1)} MB');
    if (apk.lengthSync() > apkBudget) over.add(name);
  }
  if (over.isEmpty) return null;
  return 'Over the ${apkBudget ~/ 1024 ~/ 1024} MB budget: ${over.join(', ')}';
}

/// Release-build security, the source side: android/ and ios/ as written
/// (tool/release_security.dart). It never reads an APK.
Future<String?> releaseSecurity() async {
  final problems = sourceSecurityProblems(Directory.current);
  return problems.isEmpty ? null : problems.join('\n');
}

/// Release-build security, the built side. CI only (the `android` job, after
/// the build): a laptop builds no release APK, and a left-over one says nothing
/// about the code being pushed.
Future<String?> releaseApkSecurity() async {
  final apks = releaseApks();
  if (apks.isEmpty) {
    return 'No release APK in $apkFolder to check. CI builds it first; on a '
        'laptop run release-security.';
  }
  final problems = await apkSecurityProblems(apks);
  return problems.isEmpty ? null : problems.join('\n');
}

/// The source side. Backup and clear text are locked in every build type's
/// folder; the other rules skip debug and profile, which are never released.
List<String> sourceSecurityProblems(Directory root) {
  const src = 'android/app/src';
  const main = '$src/main';
  const manifest = '$main/AndroidManifest.xml';
  const rules = '$main/res/xml/data_extraction_rules.xml';
  const gradle = 'android/app/build.gradle.kts';
  const plist = 'ios/Runner/Info.plist';
  final problems = <String>[];
  String? read(String path) {
    final file = File('${root.path}/$path');
    if (file.existsSync()) return file.readAsStringSync();
    problems.add('$path: missing.');
    return null;
  }

  if (read(manifest) case final text?) {
    final document = parseXml(text);
    problems.addAll(manifestProblems(document, where: manifest, whole: true));
    final named = extractionRulesOf(document);
    if (named != null && named != rulesReference) {
      problems.add(
        '$manifest: backup on? android:dataExtractionRules must be '
        '"$rulesReference", the file this check reads.',
      );
    }
  }
  final sources = Directory('${root.path}/$src');
  final files = sources.existsSync()
      ? [
          for (final f in sources.listSync(recursive: true).whereType<File>())
            slashes(f.path).substring(root.path.length + 1),
        ]
      : <String>[];
  for (final path in files..sort()) {
    final set = path.split('/')[3];
    if (path.endsWith('/data_extraction_rules.xml') && path != rules) {
      problems.add(
        '$path: backup on? A second copy of the rules replaces the checked '
        'one. Remove it.',
      );
    }
    if (set == 'main' || path != '$src/$set/AndroidManifest.xml') continue;
    final document = parseXml(File('${root.path}/$path').readAsStringSync());
    problems.addAll(overlayProblems(document, where: path));
    if (set == 'debug' || set == 'profile') continue;
    problems.addAll(manifestProblems(document, where: path, whole: false));
  }
  if (read(rules) case final text?) {
    problems.addAll(extractionRulesProblems(parseXml(text), where: rules));
  }
  if (read(gradle) case final text?) {
    problems.addAll(gradleProblems(text, where: gradle));
  }
  if (read(plist) case final text?) {
    problems.addAll(plistProblems(text, where: plist));
  }
  if (read('lib/main.dart') case final text?) {
    problems.addAll(markerProblems(text));
  }
  return problems;
}

/// Runs a program; null when it is not there to run.
Future<ProcessResult?> tryRun(
  String program,
  List<String> args, {
  Encoding? stdoutEncoding = systemEncoding,
}) async {
  try {
    return await Process.run(program, args, stdoutEncoding: stdoutEncoding);
  } on ProcessException {
    return null;
  }
}

/// The built side: the merged manifest, which holds what every plug-in added,
/// and the backup rules it names, read with the newest `aapt2`; and each
/// libapp.so, read with `unzip`.
Future<List<String>> apkSecurityProblems(List<File> apks) async {
  final aapt2 = findAapt2(Platform.environment);
  if (aapt2 == null) {
    return ['No aapt2 under ANDROID_HOME/build-tools, so no APK was checked.'];
  }
  final version = await tryRun(aapt2, ['version']);
  if (version == null || await tryRun('unzip', ['-v']) == null) {
    return ['aapt2 or unzip cannot be run, so no APK was checked.'];
  }
  print('      $aapt2: ${'${version.stdout}${version.stderr}'.trim()}');
  final folder = Directory('build/symbols');
  final symbols = {
    if (folder.existsSync())
      for (final f in folder.listSync()) slashes(f.path).split('/').last,
  };
  final library = RegExp(r'^lib/([^/]+)/libapp\.so\r?$', multiLine: true);
  final problems = <String>[];
  for (final apk in apks) {
    final where = apk.uri.pathSegments.last;

    /// The output of `aapt2 dump ...` on this APK, or null and a problem.
    Future<String?> dump(List<String> what) async {
      final r = await Process.run(aapt2, ['dump', ...what, apk.path]);
      if (r.exitCode == 0) return '${r.stdout}';
      problems.add('$where: aapt2 dump ${what.join(' ')} failed:\n${r.stderr}');
      return null;
    }

    final manifest = await dump(['xmltree', '--file', 'AndroidManifest.xml']);
    if (manifest != null) {
      final document = parseDump(manifest);
      problems.addAll(manifestProblems(document, where: where, whole: true));
      final named = extractionRulesOf(document);
      final table = named == null ? null : await dump(['resources']);
      if (table != null) {
        final files = resourceFiles(table, named!);
        if (files.isEmpty) {
          problems.add('$where: backup on? No file found for rules $named.');
        }
        for (final file in files) {
          final tree = await dump(['xmltree', '--file', file]);
          if (tree == null) continue;
          problems.addAll(
            extractionRulesProblems(parseDump(tree), where: '$where $file'),
          );
        }
      }
    }
    final list = await Process.run('unzip', ['-Z1', apk.path]);
    final found = library.allMatches('${list.stdout}').toList();
    if (found.isEmpty) {
      problems.add('$where: code obfuscated? No lib/<abi>/libapp.so found.');
    }
    for (final m in found) {
      final bytes = await Process.run('unzip', [
        '-p',
        apk.path,
        m[0]!.trim(),
      ], stdoutEncoding: null);
      problems.addAll(
        obfuscationProblems(
          where: where,
          abi: m[1]!,
          library: bytes.stdout as List<int>,
          symbols: symbols,
        ),
      );
    }
  }
  return problems;
}

/// The newest build-tools' `aapt2` in the Android SDK, or null.
String? findAapt2(Map<String, String> environment) {
  final sdk = environment['ANDROID_HOME'] ?? environment['ANDROID_SDK_ROOT'];
  final tools = Directory('$sdk/build-tools');
  if (sdk == null || !tools.existsSync()) return null;
  int weight(String path) =>
      slashes(path)
          .split('/')
          .last
          .split(RegExp(r'\D+'))
          .take(3)
          .fold(0, (sum, part) => sum * 1000 + (int.tryParse(part) ?? 0));
  final versions = tools.listSync().whereType<Directory>().toList()
    ..sort((a, b) => weight(b.path).compareTo(weight(a.path)));
  final name = Platform.isWindows ? 'aapt2.exe' : 'aapt2';
  for (final version in versions) {
    final tool = File('${version.path}/$name');
    if (tool.existsSync()) return tool.path;
  }
  return null;
}

/// The web build's command, in one place. CI builds at `/`; preview.yml sets
/// PREVIEW_BASE_HREF, the catalogue's folder on GitHub Pages.
List<String> webBuild(Map<String, String> environment) {
  final href = environment['PREVIEW_BASE_HREF'] ?? '';
  return [
    ...['flutter', 'build', 'web', '--release'],
    ...['--base-href', if (href.isEmpty) '/' else href],
  ];
}

/// A build made for a preview is kept, to be published; any other is deleted
/// (it is large).
bool keepsWebBuild(Map<String, String> environment) =>
    (environment['PREVIEW_BASE_HREF'] ?? '').isNotEmpty;

/// The component catalogue (`widgetbook/`, its own package): its packages, the
/// strict analyzer, its tests (every use-case in every theme, language, text
/// scale and phone width), and a web build, the same as CI's `widgetbook` job.
/// [build] false skips the web build (the pre-push group). See [webBuild] and
/// [keepsWebBuild].
Future<String?> widgetbook({bool build = true}) async {
  final steps = [
    ['flutter', 'pub', 'get'],
    ['flutter', 'analyze', '--fatal-infos', '--fatal-warnings'],
    // The golden pictures are the `goldens` check, on its pinned runner.
    ['flutter', 'test', '--exclude-tags', 'golden'],
    if (build) webBuild(Platform.environment),
  ];
  try {
    for (final step in steps) {
      final failed = await run(
        step.first,
        step.sublist(1),
        folder: 'widgetbook',
      );
      if (failed != null) {
        return 'widgetbook: ${step.join(' ')} failed:\n$failed';
      }
    }
    return null;
  } finally {
    final output = Directory('widgetbook/build');
    final keep = build && keepsWebBuild(Platform.environment);
    if (!keep && output.existsSync()) output.deleteSync(recursive: true);
  }
}
