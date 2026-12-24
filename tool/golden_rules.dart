// The golden images' limit, and which of them a failed run changed (crm-v2
// spec 20261222-1719, section 5.8). Run by `tool/check.dart goldens`.

import 'dart:io';

import 'literal_rules.dart';

/// The most golden images the repo may hold. Raising either limit needs the
/// owner's approval.
const goldenImageLimit = 600;

/// The most they may weigh together, in bytes.
const int goldenByteLimit = 30 * 1024 * 1024;

/// Where golden tests live.
const _testFolders = ['test', 'widgetbook/test'];

/// The files under [root]'s test folders whose folder is named [folder].
List<File> _filesIn(Directory root, String folder) => [
  for (final tests in _testFolders)
    if (Directory('${root.path}/$tests') case final dir when dir.existsSync())
      for (final file in dir.listSync(recursive: true).whereType<File>())
        if (file.uri.pathSegments.reversed.skip(1).first == folder) file,
];

/// Every golden image: a PNG in a `goldens/` folder.
List<File> goldenImages(Directory root) => [
  for (final file in _filesIn(root, 'goldens'))
    if (file.path.endsWith('.png')) file,
];

String _megabytes(int bytes) => (bytes / 1024 / 1024).toStringAsFixed(2);

/// The count and total size of images of these [sizes], with the limits.
String goldenTotals(List<int> sizes) {
  final bytes = sizes.fold(0, (sum, size) => sum + size);
  return '${sizes.length} golden images, ${_megabytes(bytes)} MB (limits '
      '$goldenImageLimit images, ${goldenByteLimit ~/ 1024 ~/ 1024} MB)';
}

/// What is over the limit for images of these [sizes]; null when within it.
String? goldenLimitProblem(List<int> sizes) {
  final bytes = sizes.fold(0, (sum, size) => sum + size);
  const mbLimit = goldenByteLimit ~/ 1024 ~/ 1024;
  final tooHeavy =
      'Golden images weigh ${_megabytes(bytes)} MB, over the limit of '
      '$mbLimit MB.';
  final over = [
    if (sizes.length > goldenImageLimit)
      '${sizes.length} golden images, over the limit of $goldenImageLimit.',
    if (bytes > goldenByteLimit) tooHeavy,
  ];
  if (over.isEmpty) return null;
  return '${over.join('\n')}\nPhotograph fewer stories, or ask the owner to '
      'raise the limit.';
}

/// The one file that may draw a picture: `goldenSet`, which the catalogue's
/// golden test calls, and whose tests carry the `golden` tag.
const _goldenSetFile = 'widgetbook/test/testing/goldens.dart';

/// Tests that take pictures by themselves. There must be none. In the app's
/// test/ a picture is never compared on the runner or updated from it; in
/// widgetbook/test an untagged one would run before a push, on a system that
/// draws it differently.
List<String> misplacedGoldenTests(Directory root) {
  final call = RegExp(r'\b(?:goldenTest|matchesGoldenFile)\s*\(');
  final problems = <String>[];
  for (final folder in _testFolders) {
    final tests = Directory('${root.path}/$folder');
    if (!tests.existsSync()) continue;
    for (final file in tests.listSync(recursive: true).whereType<File>()) {
      final path = file.path
          .substring(root.path.length + 1)
          .replaceAll(r'\', '/');
      if (!path.endsWith('.dart') ||
          path == _goldenSetFile ||
          !call.hasMatch(codeOnly(file.readAsStringSync()))) {
        continue;
      }
      problems.add(
        folder == 'test'
            ? 'golden tests live in widgetbook/test: $path'
            : 'only goldenSet draws pictures (add a use-case to the '
                  'catalogue): $path',
      );
    }
  }
  return problems..sort();
}

/// The goldens the last run found changed, as paths from [root]: Flutter
/// writes `failures/<name>_testImage.png` beside the `goldens/` folder.
List<String> changedGoldens(Directory root) {
  const suffix = '_testImage.png';
  return [
    for (final file in _filesIn(root, 'failures'))
      if (file.path.endsWith(suffix))
        file.path
            .replaceAll(r'\', '/')
            .substring(root.path.length + 1)
            .replaceFirst(RegExp(r'failures/(?=[^/]*$)'), 'goldens/')
            .replaceFirst(suffix, '.png'),
  ]..sort();
}

/// Removes an earlier run's diff images, so only this run's are named.
void clearGoldenFailures(Directory root) {
  for (final file in _filesIn(root, 'failures')) {
    file.deleteSync();
  }
}
