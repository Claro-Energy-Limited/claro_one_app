import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A temp folder holding [files], removed after the test.
Directory seedFolder(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('claroone-check-');
  addTearDown(() => root.deleteSync(recursive: true));
  for (final MapEntry(key: path, value: text) in files.entries) {
    File('${root.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }
  return root;
}
