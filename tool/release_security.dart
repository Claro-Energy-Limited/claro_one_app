// The release-build security rules (crm-v2 spec 20261222-1719 section 5.5,
// task N6; sources in docs/harness/README.md). Pure: the text of a manifest,
// an Info.plist or a built library goes in, named problems come out.
// tool/check.dart reads the files and runs the tools.
import 'dart:convert';

/// One XML element. Android attributes are keyed `android:<name>`.
class Node {
  new(this.tag);

  final String tag;
  final Map<String, String> attributes = {};
  final List<Node> children = [];

  Iterable<Node> named(String name) => children.where((c) => c.tag == name);
}

const _androidNs = 'http://schemas.android.com/apk/res/android:';

/// The tree that `aapt2 dump xmltree` prints (XmlPrinter in AOSP's
/// tools/aapt2/Debug.cpp): `E: tag (line=2)` and
/// `A: <namespace>:name(0x01010280)=false`, children indented further.
Node parseDump(String dump) {
  final root = Node('');
  final open = <(int, Node)>[(-1, root)];
  final element = RegExp(r'^( *)E: (\S+) \(line=\d+\)');
  final attribute = RegExp(r'^ *A: ([^=(]+)(?:\(0x[0-9a-f]+\))?=(.*)$');
  final quoted = RegExp(r'^"(.*?)"(?: \(Raw: ".*)?$');
  for (final line in const LineSplitter().convert(dump)) {
    final e = element.firstMatch(line);
    if (e != null) {
      final depth = e[1]!.length;
      while (open.last.$1 >= depth) {
        open.removeLast();
      }
      final node = Node(e[2]!);
      open.last.$2.children.add(node);
      open.add((depth, node));
      continue;
    }
    final a = attribute.firstMatch(line);
    if (a == null) continue;
    final name = a[1]!.replaceFirst(_androidNs, 'android:');
    open.last.$2.attributes[name] = quoted.firstMatch(a[2]!)?[1] ?? a[2]!;
  }
  return root;
}

/// The tree of a source XML file: enough for Android's manifest and rules.
Node parseXml(String xml) {
  final root = Node('');
  final open = [root];
  final tag = RegExp(
    r'<(/?)([A-Za-z][\w.:-]*)'
    r'''((?:\s+[\w.:-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(/?)>''',
  );
  final attribute = RegExp(r'''([\w.:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
  for (final m in tag.allMatches(_withoutComments(xml))) {
    if (m[1] == '/') {
      if (open.length > 1) open.removeLast();
      continue;
    }
    final node = Node(m[2]!);
    for (final a in attribute.allMatches(m[3]!)) {
      node.attributes[a[1]!] = a[2] ?? a[3]!;
    }
    open.last.children.add(node);
    if (m[4] != '/') open.add(node);
  }
  return root;
}

String _withoutComments(String xml) =>
    xml.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

const _components = {
  'activity',
  'activity-alias',
  'service',
  'receiver',
  'provider',
};

/// The app's one entry, which other apps (the home screen) must start.
const _launchers = {'.MainActivity', 'com.claroenergy.claroone.MainActivity'};

/// The rules file the main manifest must name, and the only one checked in
/// android/.
const rulesReference = '@xml/data_extraction_rules';

/// `android:dataExtractionRules` of `<application>`, or null.
String? extractionRulesOf(Node document) => [
  for (final m in document.named('manifest'))
    for (final a in m.named('application'))
      ?a.attributes['android:dataExtractionRules'],
].firstOrNull;

const _locked = [
  'allowBackup',
  'dataExtractionRules',
  'fullBackupContent',
  'usesCleartextTraffic',
  'networkSecurityConfig',
];

/// Backup and clear text are decided in the main manifest alone: an overlay
/// of any build type may not name other rules, nor tell the merger to drop or
/// replace these settings.
List<String> overlayProblems(Node document, {required String where}) {
  final problems = <String>[];
  void visit(Node node) {
    for (final MapEntry(:key, :value) in node.attributes.entries) {
      if (key == 'android:dataExtractionRules' ||
          key == 'android:fullBackupContent') {
        problems.add(
          '$where: backup on? Only the main manifest may set $key. Remove it.',
        );
      }
      if (key == 'tools:remove' || key == 'tools:replace') {
        for (final name in _locked.where(
          (n) => value.split(',').any((v) => v.trim() == 'android:$n'),
        )) {
          problems.add(
            '$where: $key names $name, which only the main manifest decides. '
            'Remove it.',
          );
        }
      }
    }
    node.children.forEach(visit);
  }

  visit(document);
  return problems;
}

/// What is wrong in a manifest. [whole] is true for the main manifest and a
/// built APK's merged one, which must say backup and clear text are off; a
/// source overlay only must not turn them on. Anything but "false" counts as
/// on, so an unreadable value fails.
List<String> manifestProblems(
  Node document, {
  required String where,
  required bool whole,
}) {
  final apps = [
    for (final m in document.named('manifest')) ...m.named('application'),
  ];
  if (apps.isEmpty) {
    return [if (whole) '$where: no <application> found to check.'];
  }
  final problems = <String>[];
  for (final app in apps) {
    final a = app.attributes;
    bool on(String name) => a[name] != null && a[name] != 'false';
    bool notOff(String name) => whole ? a[name] != 'false' : on(name);
    if (on('android:debuggable')) {
      problems.add('$where: debuggable. Remove android:debuggable.');
    }
    if (notOff('android:allowBackup')) {
      problems.add(
        '$where: backup on. Set android:allowBackup="false" on <application>.',
      );
    }
    if (whole && a['android:dataExtractionRules'] == null) {
      problems.add(
        '$where: backup on for device transfer (Android 12+). Set '
        'android:dataExtractionRules="@xml/data_extraction_rules".',
      );
    }
    if (notOff('android:usesCleartextTraffic')) {
      problems.add(
        '$where: clear-text traffic on. Set '
        'android:usesCleartextTraffic="false" on <application>.',
      );
    }
    if (a['android:networkSecurityConfig'] != null) {
      problems.add(
        '$where: clear-text traffic cannot be ruled out: a '
        'networkSecurityConfig overrides usesCleartextTraffic. Remove it, or '
        'teach tool/release_security.dart to read it.',
      );
    }
    for (final c in app.children.where((c) => _components.contains(c.tag))) {
      if (_isMainActivity(c)) {
        final filters = c.named('intent-filter').toList();
        if (!filters.every(_isLauncherFilter)) {
          problems.add(
            '$where: MainActivity has a new way into the app: review it and '
            'teach this check (tool/release_security.dart).',
          );
          continue;
        }
        if (filters.isNotEmpty) continue;
      }
      if (!_exported(c) || _guarded(c, app)) continue;
      problems.add(
        '$where: exported ${c.tag} ${c.attributes['android:name']} without a '
        'permission. Set android:exported="false" or require a permission.',
      );
    }
  }
  return problems;
}

/// Without `android:exported`, an intent filter exports an activity, service
/// or receiver; a provider is private.
bool _exported(Node c) {
  final said = c.attributes['android:exported'];
  if (said != null) return said != 'false';
  return c.tag != 'provider' && c.named('intent-filter').isNotEmpty;
}

/// A provider must be guarded by its own permission. Android also lets it
/// inherit `<application android:permission>`; this check does not count that,
/// so that each open provider says what guards it.
bool _guarded(Node c, Node app) {
  bool has(Node n, String name) =>
      (n.attributes['android:$name'] ?? '').isNotEmpty;
  if (has(c, 'permission')) return true;
  if (c.tag != 'provider') return has(app, 'permission');
  return has(c, 'readPermission') && has(c, 'writePermission');
}

bool _isMainActivity(Node c) =>
    c.tag == 'activity' && _launchers.contains(c.attributes['android:name']);

/// MAIN and LAUNCHER, and nothing else.
bool _isLauncherFilter(Node filter) {
  final said = {
    for (final n in filter.children) '${n.tag} ${n.attributes['android:name']}',
  };
  return said.length == 2 &&
      said.contains('action android.intent.action.MAIN') &&
      said.contains('category android.intent.category.LAUNCHER');
}

/// Every place Auto Backup can copy from.
const backupDomains = [
  'root',
  'file',
  'database',
  'sharedpref',
  'external',
  'device_root',
  'device_file',
  'device_database',
  'device_sharedpref',
];

/// The Android 12+ rules must leave nothing to copy, to the cloud or to
/// another device: a section left out copies everything.
List<String> extractionRulesProblems(Node document, {required String where}) {
  final rules = [...document.named('data-extraction-rules')];
  final sections = [for (final r in rules) ...r.children];
  final problems = <String>[];
  for (final name in ['cloud-backup', 'device-transfer']) {
    final section = sections.where((s) => s.tag == name).toList();
    final excluded = {
      for (final s in section)
        for (final e in s.named('exclude'))
          if (e.attributes['path'] == '.') e.attributes['domain'],
    };
    final missing = backupDomains.where((d) => !excluded.contains(d));
    if (missing.isNotEmpty) {
      problems.add('$where: backup on: <$name> keeps ${missing.join(', ')}.');
    }
  }
  if (sections.any(
    (s) => s.tag == 'cross-platform-transfer' || s.named('include').isNotEmpty,
  )) {
    problems.add('$where: backup on: it includes or transfers app data.');
  }
  return problems;
}

/// The files `aapt2 dump resources` lists for a reference such as
/// `@0x7f120001`, one for each configuration.
List<String> resourceFiles(String resources, String reference) {
  final id = reference.replaceFirst('@', '');
  final files = <String>[];
  var inside = false;
  for (final line in const LineSplitter().convert(resources)) {
    final head = line.trimLeft();
    if (head.startsWith('resource ') || head.startsWith('type ')) {
      inside = head.startsWith('resource $id ');
    } else if (inside) {
      final file = RegExp(r'\(file\) (\S+)').firstMatch(head)?[1];
      if (file != null) files.add(file);
    }
  }
  return files;
}

/// A Gradle script that makes a build type debuggable.
List<String> gradleProblems(String script, {required String where}) => [
  if (RegExp(r'\b(isDebuggable|debuggable)\s*[= ]\s*true').hasMatch(script))
    '$where: debuggable. Remove isDebuggable = true.',
];

/// App Transport Security: the keys that allow any server, clear text, local
/// hosts, old TLS or no forward secrecy, each with the only value let through.
/// Apple's documentation does not list the `NSThirdParty...` spellings; they
/// are refused all the same.
List<String> plistProblems(String plist, {required String where}) {
  if (!plist.contains('<plist')) {
    return ['$where: not an XML property list, so it cannot be checked.'];
  }
  const off = r'<false\s*/>';
  const keys = {
    r'NSAllowsArbitraryLoads\w*': ('arbitrary loads', off),
    'NSAllowsLocalNetworking': ('clear text to local hosts', off),
    r'NS\w*ExceptionAllowsInsecureHTTPLoads': ('insecure loads', off),
    r'NS\w*ExceptionRequiresForwardSecrecy': (
      'no forward secrecy',
      r'<true\s*/>',
    ),
    r'NS\w*ExceptionMinimumTLSVersion': (
      'TLS below 1.2',
      r'<string>TLSv1\.[23]</string>',
    ),
  };
  final text = _withoutComments(plist);
  return [
    for (final MapEntry(:key, value: (what, allowed)) in keys.entries)
      for (final m in RegExp(
        '<key>\\s*($key)\\s*</key>(?!\\s*$allowed)',
      ).allMatches(text))
        '$where: $what: ${m[1]}. Remove it.',
  ];
}

/// A class of the app whose name obfuscation must hide. A release build keeps
/// class names, also with --split-debug-info, unless it has --obfuscate.
const obfuscationMarker = 'ClaroOneApp';

/// The symbol file --split-debug-info writes for each ABI.
const symbolFiles = {
  'armeabi-v7a': 'app.android-arm.symbols',
  'arm64-v8a': 'app.android-arm64.symbols',
  'x86_64': 'app.android-x64.symbols',
};

/// The marker must still be a class of the app, or its absence proves nothing.
List<String> markerProblems(String mainDart) {
  if (RegExp('class $obfuscationMarker\\b').hasMatch(mainDart)) return [];
  const problem =
      'lib/main.dart: no class $obfuscationMarker, so obfuscation cannot be '
      'proven. Name the new class in tool/release_security.dart.';
  return [problem];
}

/// The evidence for one `libapp.so` of a built APK: its bytes, and the names
/// of the files --split-debug-info wrote.
List<String> obfuscationProblems({
  required String where,
  required String abi,
  required List<int> library,
  required Set<String> symbols,
}) {
  final problems = <String>[];
  if (library.isEmpty) {
    problems.add('$where: code obfuscated? libapp.so is empty.');
  }
  if (latin1.decode(library).contains(obfuscationMarker)) {
    problems.add(
      '$where: code not obfuscated: $obfuscationMarker is readable in '
      'lib/$abi/libapp.so. Build with --obfuscate.',
    );
  }
  final file = symbolFiles[abi];
  if (file == null || !symbols.contains(file)) {
    problems.add(
      '$where: code not obfuscated: no symbol file for $abi. Build with '
      '--split-debug-info=build/symbols.',
    );
  }
  return problems;
}
