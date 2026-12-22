// The hooks' self-test (crm-v2 spec 20261222-1645, B3): each hook stops its
// seeded defect. It copies this repo's files into a throwaway git repo,
// installs the hooks there, seeds one defect at a time and checks that the
// hook refuses it with the check's name. This repo is never touched.
//
//   dart run tool/selftest.dart            every seed
//   dart run tool/selftest.dart secrets    only the seeds of these checks
// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math';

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

final List<Seed> seeds = [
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
    name: 'a secret pattern',
    hook: 'pre-commit',
    check: 'secrets',
    rule: null,
    files: {'docs/seeded.txt': 'token: $fakeToken\n'},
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

    for (final seed in seeds.where(
      (s) => only.isEmpty || only.contains(s.check),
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
          'sh',
          ['.githooks/pre-push'],
          env: {'CHECK_BASE': base},
        );
      }
      final out = '${r.stdout}${r.stderr}';
      final named = seed.rule == null || out.contains('rule ${seed.rule})');
      final stopped =
          r.exitCode != 0 && out.contains('FAIL  ${seed.check}') && named;
      print('${stopped ? 'PASS' : 'FAIL'}  ${seed.hook} stops ${seed.name}');
      if (!stopped) {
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
