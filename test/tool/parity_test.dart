// The parity list answers every v2 harness piece the bundle names (crm-v2
// spec 20261222-1719, N10). The pieces here are made up: the real list is
// crm-v2's and lives only in bundle/.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show parityProblems;
import 'seeded_folder.dart';

final String pieces = jsonEncode({
  'harnessFiles': ['guard.mjs', 'portable/'],
  'hooks': ['SessionStart:start.mjs'],
});

const answered =
    '| v2 piece | In the app |\n|---|---|\n'
    '| `guard.mjs` | planned, task N3 |\n'
    '| `portable/` | not needed: the bundle carries it |\n'
    '| `SessionStart:start.mjs` | `tool/start.dart` |\n';

List<String>? check(String? list, {String? v2}) => parityProblems(
  seedFolder({
    'bundle/harness/v2-pieces.json': ?v2,
    'docs/harness/parity.md': ?list,
  }),
);

void main() {
  test('no bundle yet: nothing to answer', () {
    expect(check(answered), isNull);
  });

  test('every name answered passes, CRLF or LF', () {
    expect(check(answered, v2: pieces), isEmpty);
    expect(check(answered.replaceAll('\n', '\r\n'), v2: pieces), isEmpty);
  });

  test('a piece with no line fails, named', () {
    final list = answered.replaceFirst('| `guard.mjs`', '| `old.mjs`');
    expect(check(list, v2: pieces), [
      'docs/harness/parity.md: no answer for `guard.mjs` (harnessFiles).',
    ]);
  });

  test('no list at all fails for every piece', () {
    expect(check(null, v2: pieces), hasLength(3));
  });

  test('only a counterpart, a planned task or a reason answers', () {
    for (final answer in [
      '',
      '-',
      '?',
      'TBD',
      'planned',
      'planned, task',
      'not needed',
      'Not needed.',
      'not needed:',
      'not needed: -',
    ]) {
      final list = answered.replaceFirst('planned, task N3', answer);
      expect(check(list, v2: pieces), [
        contains('`guard.mjs`'),
      ], reason: answer);
    }
  });

  test('a pieces list of another shape fails', () {
    for (final v2 in [
      'not json',
      '[]',
      '{"hooks": "one"}',
      '{"a": [1]}',
      '{"a": {}}',
    ]) {
      expect(check(answered, v2: v2), [contains('ask the lead')]);
    }
  });
}
