import 'package:claroone/config/environment.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'reading the environment before an entry point sets it fails loudly',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        () => container.read(environmentProvider),
        throwsA(
          isA<Object>().having(
            (e) => e.toString(),
            'message',
            contains('set by the entry point'),
          ),
        ),
      );
    },
  );
}
