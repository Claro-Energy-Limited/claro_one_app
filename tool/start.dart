// One command from a fresh clone to "all checks green" (crm-v2 spec
// 20261222-1645, B3), on Windows, macOS and Linux:
//
//   dart run tool/start.dart
//
// It gets the packages, installs this repo's git hooks (.githooks/),
// generates the translations and runs every local check.
// ignore_for_file: avoid_print

import 'dart:io';

Future<void> main() async {
  final steps = <(String, String, List<String>)>[
    ('Packages', 'flutter', ['pub', 'get']),
    ('Git hooks', 'git', ['config', 'core.hooksPath', '.githooks']),
    ('Translations', 'flutter', ['gen-l10n']),
    ('All local checks', 'dart', ['run', 'tool/check.dart', 'all']),
  ];
  for (final (name, command, args) in steps) {
    print('\n== $name: $command ${args.join(' ')}');
    final p = await Process.start(
      command,
      args,
      runInShell: Platform.isWindows,
      mode: ProcessStartMode.inheritStdio,
    );
    if (await p.exitCode != 0) {
      print(
        '\n$name failed: fix what it says above, then run '
        'dart run tool/start.dart again.',
      );
      exit(1);
    }
  }
  print(
    '\nReady: every local check is green. The hooks run them again before '
    'each commit and push.',
  );
}
