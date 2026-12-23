import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The palette lists the token colours by hand, so a colour crm-v2 adds to the
/// bundle must not go missing in the app: every colour of each token class is
/// a palette field of the same name, and nothing else is.
void main() {
  final tokens = File('lib/ui/core/theme/generated/claro_tokens.dart')
      .readAsStringSync();
  final palette = File('lib/ui/core/theme/palette.dart').readAsStringSync();

  for (final kind in ['Light', 'Dark']) {
    test('the $kind palette has every $kind token colour', () {
      final block = RegExp('class ClaroColors$kind \\{([^}]*)\\}')
          .firstMatch(tokens)![1]!;
      final colours = {
        for (final m in RegExp(r'static const Color (\w+) =').allMatches(block))
          m[1]!,
      };
      final mapped = {
        for (final m in RegExp(
          '(\\w+): ClaroColors$kind\\.(\\w+),',
        ).allMatches(palette))
          if (m[1] == m[2]) m[1]!,
      };

      expect(colours, isNotEmpty);
      expect(mapped, colours);
    });
  }
}
