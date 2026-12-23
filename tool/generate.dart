// Writes the app's generated copies of what v2 sends in bundle/
// (docs/conventions.md). lib/ cannot import a file outside itself, so the
// tokens are copied byte for byte; a test fails when a copy differs.
//
//   dart run tool/generate.dart

import 'dart:io';

/// Each file of the bundle, and where the app compiles it from.
const copies = {
  'bundle/tokens/claro_tokens.dart':
      'lib/ui/core/theme/generated/claro_tokens.dart',
};

void main() {
  for (final MapEntry(key: from, value: to) in copies.entries) {
    File(to).parent.createSync(recursive: true);
    File(from).copySync(to);
  }
}
