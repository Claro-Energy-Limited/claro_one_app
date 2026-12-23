// The tokens the app compiles are the bundle's, byte for byte.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/generate.dart';

void main() {
  test('every generated copy equals its source in bundle/', () {
    for (final MapEntry(key: from, value: to) in copies.entries) {
      expect(
        File(to).readAsBytesSync(),
        File(from).readAsBytesSync(),
        reason: '$to is stale or edited: run dart run tool/generate.dart',
      );
    }
  });
}
