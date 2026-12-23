import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads every font the app bundles, as a phone does; without this a test
/// draws all text in its own block font.
Future<void> loadBundledFonts() async {
  final manifest = await rootBundle.loadString('FontManifest.json');
  for (final family in jsonDecode(manifest) as List<dynamic>) {
    final entry = family as Map<String, dynamic>;
    final loader = FontLoader(entry['family'] as String);
    for (final font in entry['fonts'] as List<dynamic>) {
      loader.addFont(
        rootBundle.load((font as Map<String, dynamic>)['asset'] as String),
      );
    }
    await loader.load();
  }
}
