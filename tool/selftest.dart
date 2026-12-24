// The hooks' self-test (crm-v2 spec 20261222-1645, B3): each hook stops its
// seeded defect. It copies this repo's files into a throwaway git repo,
// installs the hooks there, seeds one defect at a time and checks that the
// hook refuses it with the check's name. This repo is never touched.
//
//   dart run tool/selftest.dart            every seed
//   dart run tool/selftest.dart secrets    only the seeds of these checks
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// A defect, the hook that must stop it, and the check that must fail.
typedef Seed = ({
  String name,
  String hook,
  String check,
  // The import rule the output must name, for the imports seeds.
  String? rule,
  Map<String, String> files,
  bool committed,
});

// Built at run time and random, so this file holds no key-like text for
// gitleaks to find, and the token is not too regular for gitleaks to report
// (it skips low-entropy strings).
final String fakeToken = () {
  const letters =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final random = Random.secure();
  final body = List.generate(36, (_) => letters[random.nextInt(62)]).join();
  return 'ghp_$body';
}();

// The generic key rule skips a value holding one of its stop words ("list",
// "feed", ...), so a random generic key is missed now and then. These two are
// fixed instead: derived here, so no key-like text sits in this file, and
// checked once to be found, so they are found on every run.
// A key with no known prefix, which only the generic key rule finds.
final String fakeKey = base64Url
    .encode(sha512.convert(utf8.encode('claroone selftest key')).bytes)
    .replaceAll(RegExp('[^A-Za-z0-9]'), '')
    .substring(0, 40);

// Shaped like a sha256: allowed in bundle/MANIFEST.json (.gitleaks.toml),
// found anywhere else.
final String fakeHash = sha256
    .convert(utf8.encode('claroone selftest hash'))
    .toString();

/// Changes that must commit cleanly: each proves an allowance still works.
final List<Seed> passes = [
  (
    name: 'a flaky test, named',
    hook: 'pre-push',
    check: 'test',
    rule: null,
    files: {'test/utils/seeded_flaky_test.dart': flakyTest},
    committed: true,
  ),
  (
    name: 'a sha256 in the bundle manifest',
    hook: 'pre-commit',
    check: 'secrets',
    rule: null,
    files: {
      'bundle/MANIFEST.json':
          '{\n  "files": {\n    "contract/app-api.json": "$fakeHash"\n  }\n}\n',
    },
    committed: false,
  ),
];

/// A test that fails on its first run and passes on its second: it leaves a
/// marker behind.
const flakyTest =
    "import 'dart:io';\n\n"
    "import 'package:flutter_test/flutter_test.dart';\n\n"
    'void main() {\n'
    "  test('seeded flaky', () {\n"
    "    final marker = File('build/selftest-flaky-marker');\n"
    '    final ran = marker.existsSync();\n'
    '    marker.createSync(recursive: true);\n'
    '    expect(ran, isTrue);\n'
    '  });\n'
    '}\n';

const _startScreen = 'lib/ui/start/widgets/start_screen.dart';

/// What the output of a case must also say, by its name.
const says = {
  'backup on in the release build': 'backup on',
  'a flaky test, named': 'FLAKY  test/utils/seeded_flaky_test.dart',
  'a feature folder with no page': 'lib/ui/seeded: no architecture page',
  'a v2 piece with no answer': 'no answer for `selftest-new-agent`',
  // One named picture: off the runner a few others differ by themselves.
  'a screen one pixel off its golden':
      'changed: widgetbook/test/goldens/start_screen_default.png',
  'a golden test in the app tests': 'golden tests live in widgetbook/test',
  '601 more golden images': 'over the limit of 600',
};

final List<Seed> seeds = [
  (
    name: 'backup on in the release build',
    hook: 'pre-push',
    check: 'release-security',
    rule: null,
    files: {
      'android/app/src/release/AndroidManifest.xml':
          '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
          '  <application android:allowBackup="true"/>\n'
          '</manifest>\n',
    },
    committed: true,
  ),
  (
    name: 'a feature folder with no page',
    hook: 'pre-push',
    check: 'docs',
    rule: null,
    files: {'lib/ui/seeded/widgets/seeded_screen.dart': '// Seeded.\n'},
    committed: true,
  ),
  (
    name: 'a v2 piece with no answer',
    hook: 'pre-push',
    check: 'docs',
    rule: null,
    files: {
      'bundle/harness/v2-pieces.json': '{"agents": ["selftest-new-agent"]}\n',
    },
    committed: true,
  ),
  (
    name: 'an unformatted file',
    hook: 'pre-commit',
    check: 'format',
    rule: null,
    files: {'lib/seeded.dart': 'int   seeded( ) {return 1;}\n'},
    committed: false,
  ),
  (
    name: 'an analyzer warning',
    hook: 'pre-commit',
    check: 'analyze',
    rule: null,
    files: {
      'lib/seeded.dart':
          '/// Seeded.\nint seeded() {\n  final unused = 2;\n  return 1;\n}\n',
    },
    committed: false,
  ),
  (
    name: 'a colour literal in a screen',
    hook: 'pre-commit',
    check: 'literals',
    rule: null,
    files: {
      'lib/ui/seeded/seeded_screen.dart':
          "import 'dart:ui';\n\nconst seeded = Color(0xFF112233);\n",
    },
    committed: false,
  ),
  (
    name: 'a secret pattern',
    hook: 'pre-commit',
    check: 'secrets',
    rule: null,
    files: {'docs/seeded.txt': 'token: $fakeToken\n'},
    committed: false,
  ),
  (
    name: 'a key that is not a hash in the bundle manifest',
    hook: 'pre-commit',
    check: 'secrets',
    rule: null,
    files: {
      'bundle/MANIFEST.json':
          '{\n  "files": {\n    "app-api.json": "$fakeKey"\n  }\n}\n',
    },
    committed: false,
  ),
  (
    name: 'a hash outside the bundle manifest',
    hook: 'pre-commit',
    check: 'secrets',
    rule: null,
    files: {'docs/seeded.json': '{"app-api.json": "$fakeHash"}\n'},
    committed: false,
  ),
  (
    name: 'a failing test',
    hook: 'pre-push',
    check: 'test',
    rule: null,
    files: {
      'test/seeded_test.dart':
          "import 'package:flutter_test/flutter_test.dart';\n\n"
          "void main() {\n  test('seeded', () => expect(1, 2));\n}\n",
    },
    committed: true,
  ),
  (
    name: 'a screen one pixel off its golden',
    // No hook draws the pictures; CI's goldens job does.
    hook: 'ci',
    check: 'goldens',
    rule: null,
    files: {
      _startScreen: File(_startScreen)
          .readAsStringSync()
          .replaceFirst('height: Space.x2)', 'height: Space.x2 + 1)'),
    },
    committed: true,
  ),
  (
    name: '601 more golden images',
    hook: 'pre-push',
    check: 'goldens-limit',
    rule: null,
    files: {
      for (var i = 0; i < 601; i++) 'test/seeded/goldens/$i.png': 'seeded',
    },
    committed: true,
  ),
  (
    name: 'a golden test in the app tests',
    hook: 'pre-push',
    check: 'goldens-limit',
    rule: null,
    files: {
      'test/seeded/seeded_golden_test.dart':
          'void main() => matchesGoldenFile(1);\n',
    },
    committed: true,
  ),
  (
    name: 'an edit under bundle/',
    hook: 'pre-push',
    check: 'bundle',
    rule: null,
    // A name of its own, so the seed is a new file even where bundle/ exists.
    files: {'bundle/selftest-seed.txt': 'not from crm-v2\n'},
    committed: true,
  ),
  (
    name: 'a screen importing a service',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'ui-no-services',
    files: {
      'lib/ui/seeded/seeded_screen.dart':
          "import 'package:claroone/data/services/seeded_service.dart';\n",
      'lib/data/services/seeded_service.dart': '// Seeded.\n',
    },
    committed: false,
  ),
  (
    name: 'a screen importing dio',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'ui-no-services',
    files: {
      'lib/ui/seeded/seeded_screen.dart': "import 'package:dio/dio.dart';\n",
    },
    committed: false,
  ),
  (
    name: 'a screen importing a storage package',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'ui-no-services',
    files: {
      'lib/ui/seeded/seeded_screen.dart':
          "import 'package:shared_preferences/shared_preferences.dart';\n",
    },
    committed: false,
  ),
  (
    name: 'the data layer importing a screen',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'data-no-ui',
    files: {
      'lib/data/seeded_data.dart':
          "import 'package:claroone/ui/start/widgets/start_screen.dart';\n",
    },
    committed: false,
  ),
  (
    name: 'domain importing the data layer',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'domain-no-data-or-ui',
    files: {
      'lib/domain/seeded_domain.dart':
          "import 'package:claroone/data/seeded_data.dart';\n",
      'lib/data/seeded_data.dart': '// Seeded.\n',
    },
    committed: false,
  ),
  (
    name: 'a feature importing another feature',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'ui-no-cross-feature',
    files: {
      'lib/ui/seeded/seeded_screen.dart':
          "import 'package:claroone/ui/start/widgets/start_screen.dart';\n",
    },
    committed: false,
  ),
  (
    name: 'the API client used outside its service',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'api-client-only-in-api-service',
    files: {
      'lib/data/repositories/seeded_repository.dart': "import 'package:claroone/data/services/api/generated/seeded_client.dart';\n",
      'lib/data/services/api/generated/seeded_client.dart': '// Seeded.\n',
    },
    committed: false,
  ),
  (
    name: 'an import cycle',
    hook: 'pre-commit',
    check: 'imports',
    rule: 'no-cycles',
    files: {
      'lib/utils/seeded_a.dart': "import 'seeded_b.dart';\n",
      'lib/utils/seeded_b.dart': "import 'seeded_a.dart';\n",
    },
    committed: false,
  ),
];

Future<void> main(List<String> only) async {
  final temp = Directory.systemTemp.createTempSync('claroone-selftest-');
  var failed = 0;
  try {
    final repo = temp.path;
    _copyRepo(repo);
    _git(repo, ['init', '-q', '-b', 'main']);
    _git(repo, ['config', 'user.email', 'selftest@example.com']);
    _git(repo, ['config', 'user.name', 'selftest']);
    _git(repo, ['add', '-A']);
    _git(repo, ['commit', '-q', '--no-verify', '-m', 'base']);
    final base = _git(repo, ['rev-parse', 'HEAD']);
    _git(repo, ['config', 'core.hooksPath', '.githooks']);
    await _run(repo, 'flutter', ['pub', 'get']);

    // Each seed must be stopped by its check; each passing seed proves an
    // allowance still works, so it must commit cleanly (a deleted
    // .gitleaks.toml fails here).
    final cases = [
      for (final s in seeds) (seed: s, stops: true),
      for (final s in passes) (seed: s, stops: false),
    ];
    for (final (:seed, :stops) in cases.where(
      // `goldens` also runs its `goldens-limit` part's seeds.
      (c) =>
          only.isEmpty ||
          only.contains(c.seed.check.replaceFirst('-limit', '')) ||
          only.contains(c.seed.check),
    )) {
      for (final MapEntry(key: path, value: text) in seed.files.entries) {
        File('$repo/$path')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(text);
      }
      _git(repo, ['add', '-A']);
      final ProcessResult r;
      if (seed.hook == 'pre-commit') {
        // A commit hook checks the staged change: no CI base here, even in CI.
        r = await _run(
          repo,
          'git',
          ['commit', '-q', '-m', 'seeded'],
          env: {'CHECK_BASE': ''},
        );
      } else {
        _git(repo, ['commit', '-q', '--no-verify', '-m', 'seeded']);
        r = await _run(
          repo,
          seed.hook == 'ci' ? 'dart' : 'sh',
          seed.hook == 'ci'
              ? ['run', 'tool/check.dart', seed.check]
              : ['.githooks/pre-push'],
          // No GitHub run page: a seeded flake must not be listed on it.
          env: {'CHECK_BASE': base, 'GITHUB_STEP_SUMMARY': ''},
        );
      }
      final out = '${r.stdout}${r.stderr}';
      final named =
          (seed.rule == null || out.contains('rule ${seed.rule})')) &&
          out.contains(says[seed.name] ?? '');
      final ok = stops
          ? r.exitCode != 0 && out.contains('FAIL  ${seed.check}') && named
          : r.exitCode == 0 && named;
      final verb = stops ? 'stops' : 'lets pass';
      print('${ok ? 'PASS' : 'FAIL'}  ${seed.hook} $verb ${seed.name}');
      if (!ok) {
        failed += 1;
        print(out.split('\n').map((l) => '      $l').join('\n'));
      }
      _git(repo, ['reset', '-q', '--hard', base]);
      _git(repo, ['clean', '-q', '-fd']);
    }
  } finally {
    try {
      temp.deleteSync(recursive: true);
    } on FileSystemException {
      print('Could not remove ${temp.path}; remove it by hand.');
    }
  }
  exit(failed == 0 ? 0 : 1);
}

/// This repo's files as they are now (tracked and new, not ignored).
void _copyRepo(String to) {
  final list = _git('.', [
    'ls-files',
    '--cached',
    '--others',
    '--exclude-standard',
  ]);
  for (final path in list.split('\n').where((p) => p.isNotEmpty)) {
    final source = File(path);
    if (!source.existsSync()) continue;
    source.copySync(
      (File('$to/$path')..parent.createSync(recursive: true)).path,
    );
  }
}

String _git(String dir, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: dir);
  if (r.exitCode != 0) {
    throw ProcessException('git', args, '${r.stderr}', r.exitCode);
  }
  return '${r.stdout}'.trim();
}

Future<ProcessResult> _run(
  String dir,
  String command,
  List<String> args, {
  Map<String, String>? env,
}) => Process.run(
  command,
  args,
  workingDirectory: dir,
  environment: env,
  runInShell: Platform.isWindows,
);
