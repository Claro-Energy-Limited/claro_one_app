import 'package:claroone/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('an Ok carries its value', () {
      const result = Result<int>.ok(3);

      expect(result, isA<Ok<int>>());
      expect(switch (result) {
        Ok(:final value) => value,
        Error() => -1,
      }, 3);
    });

    test('an Error carries its cause and never a value', () {
      final cause = Exception('network down');
      final result = Result<int>.error(cause);

      expect(result, isA<Error<int>>());
      expect(switch (result) {
        Ok() => null,
        Error(:final error) => error,
      }, same(cause));
    });

    test('says what it holds, for logs and test failures', () {
      expect(const Result<int>.ok(3).toString(), 'Result<int>.ok(3)');
      expect(
        Result<int>.error(Exception('network down')).toString(),
        'Result<int>.error(Exception: network down)',
      );
    });
  });
}
