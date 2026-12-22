// The import rules check (crm-v2 spec 20261222-1719 section 5.5, task N4):
// keeps the app's layers apart. The rules are in tool/import_rules.yaml; why
// this is a script and not a lint package is in docs/harness/import-rules.md.
// The CLI wiring is `dart run tool/check.dart imports`.

import 'dart:io';

import 'package:yaml/yaml.dart';

/// Where the rules live, from the repo root.
const rulesPath = 'tool/import_rules.yaml';

/// One import, export or part line of a Dart file.
typedef Directive = ({int line, String uri});

/// One broken rule: where, and what to do. [toString] is the plain-words line.
class Violation implements Comparable<Violation> {
  const new({
    required this.file,
    required this.line,
    required this.rule,
    required this.text,
  });

  final String file;
  final int line;
  final String rule;

  /// What happened and why it is not allowed, without the location.
  final String text;

  @override
  int compareTo(Violation other) {
    final byFile = file.compareTo(other.file);
    if (byFile != 0) return byFile;
    final byLine = line.compareTo(other.line);
    return byLine != 0 ? byLine : rule.compareTo(other.rule);
  }

  @override
  String toString() => '$file:$line $text ($rulesPath, rule $rule)';
}

/// The rules file, read and checked.
class ImportRules {
  const new _(this.ignore, this.rules);

  /// Reads the YAML text; throws [FormatException] naming what is wrong.
  factory parse(String text) {
    final doc = loadYaml(text);
    if (doc is! YamlMap || doc['rules'] is! YamlList) {
      throw const FormatException('$rulesPath needs a "rules:" list');
    }
    final ignore = [...?(doc['ignore'] as YamlList?)?.map((e) => '$e')];
    final rules = <Rule>[];
    for (final raw in doc['rules'] as YamlList) {
      if (raw is! YamlMap) {
        throw const FormatException('$rulesPath: every rule is a map');
      }
      rules.add(Rule._fromYaml(raw));
    }
    return ImportRules._(ignore.map(globToRegExp).toList(), rules);
  }

  /// Importers that are never checked (generated code).
  final List<RegExp> ignore;
  final List<Rule> rules;

  bool isIgnored(String file) => ignore.any((g) => g.hasMatch(file));
}

/// One entry of `rules:`.
class Rule {
  const new _({
    required this.id,
    required this.type,
    required this.why,
    required this.from,
    required this.to,
    required this.under,
    required this.shared,
    required this.optional,
  });

  factory _fromYaml(YamlMap m) {
    List<String> list(String key) => [
      ...?(m[key] as YamlList?)?.map((e) => '$e'),
    ];
    final id = m['id'];
    final type = m['type'];
    final why = m['why'];
    if (id is! String || type is! String || why is! String) {
      throw const FormatException('$rulesPath: a rule needs id, type, why');
    }
    final isOnly = type == 'only-importers';
    final rule = Rule._(
      id: id,
      type: type,
      why: why,
      from: list(isOnly ? 'importers' : 'from').map(globToRegExp).toList(),
      to: list(isOnly ? 'target' : 'to').map(globToRegExp).toList(),
      under: m['under'] is String ? '${m['under']}/' : '',
      shared: list('shared'),
      optional: m['optional'] == true,
    );
    final known = {'forbid', 'only-importers', 'features', 'cycles'};
    if (!known.contains(type)) {
      throw FormatException('$rulesPath: rule $id has unknown type "$type"');
    }
    final bad =
        (type == 'forbid' && (rule.from.isEmpty || rule.to.isEmpty)) ||
        (isOnly && (rule.from.isEmpty || rule.to.isEmpty)) ||
        (type == 'features' && rule.under.isEmpty);
    if (bad) {
      throw FormatException('$rulesPath: rule $id is missing a field');
    }
    return rule;
  }

  final String id;
  final String type;
  final String why;

  /// `from` (forbid) or `importers` (only-importers).
  final List<RegExp> from;

  /// `to` (forbid) or `target` (only-importers).
  final List<RegExp> to;

  /// The folder whose sub-folders are features, with a trailing slash.
  final String under;
  final List<String> shared;

  /// A layer not built yet: the rule may match no file until it is.
  final bool optional;

  bool _matchesFrom(String file) => from.any((g) => g.hasMatch(file));
  bool _matchesTo(String target) => to.any((g) => g.hasMatch(target));

  /// The feature a lib path belongs to, or null outside any feature.
  String? _feature(String path) {
    if (!path.startsWith(under)) return null;
    final parts = path.substring(under.length).split('/');
    return parts.length > 1 ? parts.first : null;
  }

  /// This rule's per-import violation for [file] importing [target], if any.
  String? broken(String file, String target) {
    switch (type) {
      case 'forbid':
        return _matchesFrom(file) && _matchesTo(target) ? why : null;
      case 'only-importers':
        return _matchesTo(target) && !_matchesFrom(file) ? why : null;
      case 'features':
        final mine = _feature(file);
        final theirs = _feature(target);
        final apart =
            mine != null &&
            theirs != null &&
            mine != theirs &&
            !shared.contains(theirs);
        return apart ? why : null;
    }
    return null;
  }
}

/// A glob as a regular expression: `*` stays in one folder, `**` goes deep,
/// and `**/` also matches no folder at all.
RegExp globToRegExp(String glob) {
  final out = StringBuffer('^');
  for (var i = 0; i < glob.length; i++) {
    final c = glob[i];
    if (c != '*') {
      out.write(RegExp.escape(c));
    } else if (glob.startsWith('**/', i)) {
      out.write('(?:.*/)?');
      i += 2;
    } else if (glob.startsWith('**', i)) {
      out.write('.*');
      i += 1;
    } else {
      out.write('[^/]*');
    }
  }
  return RegExp('$out\$');
}

final _blockComment = RegExp(r'/\*[\s\S]*?\*/');
final _lineComment = RegExp('//[^\n]*');
final _statement = RegExp(
  r'''^[ \t]*(?:import|export|part)[ \t]+(?=r?['"])[^;]*;''',
  multiLine: true,
);
final _quoted = RegExp(r'''r?(['"])(.*?)\1''');

/// Every import, export and `part` of a Dart source, with its line. The
/// `if (dart.library...)` URIs of a conditional import count too; `part of`
/// is the other half of a `part` and is left out. Comments are skipped.
List<Directive> parseDirectives(String source) {
  final bare = source
      .replaceAllMapped(
        _blockComment,
        (m) => '\n' * '\n'.allMatches(m[0]!).length,
      )
      .replaceAll(_lineComment, '');
  final found = <Directive>[];
  for (final statement in _statement.allMatches(bare)) {
    final line = '\n'.allMatches(bare.substring(0, statement.start)).length + 1;
    final text = statement[0]!;
    // The first quoted text is the URI; later ones are `if (...) 'uri'`.
    for (final m in _quoted.allMatches(text)) {
      found.add((line: line, uri: m[2]!));
    }
  }
  return found;
}

/// An import's target as the rules see it: a `lib/...` path for this app's
/// own files, or the original `package:` / `dart:` text for anything else.
String resolveImport({
  required String file,
  required String uri,
  required String package,
}) {
  if (uri.startsWith('package:$package/')) {
    return 'lib/${uri.substring('package:$package/'.length)}';
  }
  if (uri.contains(':')) return uri;
  final dir = file.substring(0, file.lastIndexOf('/') + 1);
  final resolved = Uri.parse('/$dir').resolve(uri).path;
  return resolved.substring(1);
}

/// The app's package name, from pubspec.yaml.
String packageName(String pubspec) {
  final name = (loadYaml(pubspec) as YamlMap)['name'];
  if (name is! String) throw const FormatException('pubspec.yaml has no name');
  return name;
}

/// Checks every Dart file under [root]/lib against [rules]; returns the
/// problems in file and line order, empty when the layers are apart.
List<Violation> findViolations(Directory root, ImportRules rules) {
  final package = packageName(
    File('${root.path}/pubspec.yaml').readAsStringSync(),
  );
  final lib = Directory('${root.path}/lib');
  final files = <String, List<({int line, String target})>>{};
  if (lib.existsSync()) {
    final prefix = _slashes(root.absolute.path);
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      final path = _slashes(f.absolute.path).substring(prefix.length + 1);
      if (!path.endsWith('.dart') || rules.isIgnored(path)) continue;
      files[path] = [
        for (final d in parseDirectives(f.readAsStringSync()))
          (
            line: d.line,
            target: resolveImport(file: path, uri: d.uri, package: package),
          ),
      ];
    }
  }
  final problems = <Violation>[];
  for (final MapEntry(key: file, value: imports) in files.entries) {
    for (final (:line, :target) in imports) {
      for (final rule in rules.rules) {
        final why = rule.broken(file, target);
        if (why == null) continue;
        problems.add(
          Violation(
            file: file,
            line: line,
            rule: rule.id,
            text: 'imports $target: $why',
          ),
        );
      }
    }
  }
  for (final rule in rules.rules.where((r) => r.type == 'forbid')) {
    if (rule.optional || files.keys.any(rule._matchesFrom)) continue;
    problems.add(
      Violation(
        file: rulesPath,
        line: 1,
        rule: rule.id,
        text:
            'rule ${rule.id} matches no files: was a folder renamed? '
            'update $rulesPath (or mark the rule optional: true while its '
            'layer is not built)',
      ),
    );
  }
  for (final rule in rules.rules.where((r) => r.type == 'cycles')) {
    problems.addAll(_cycles(files, rule));
  }
  return problems..sort();
}

String _slashes(String path) => path.replaceAll(r'\', '/');

/// One violation per group of files that import each other in a loop.
List<Violation> _cycles(
  Map<String, List<({int line, String target})>> files,
  Rule rule,
) {
  final edges = {
    for (final MapEntry(:key, :value) in files.entries)
      key: [
        for (final i in value)
          if (files.containsKey(i.target)) (line: i.line, to: i.target),
      ],
  };
  final problems = <Violation>[];
  for (final group in _loops(edges)) {
    final start = group.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    final route = _shortestWayBack(edges, start, group);
    final first = edges[start]!.firstWhere((e) => e.to == route[1]);
    problems.add(
      Violation(
        file: start,
        line: first.line,
        rule: rule.id,
        text: 'is part of an import cycle: ${route.join(' -> ')}: ${rule.why}',
      ),
    );
  }
  return problems;
}

/// The groups of files that can all reach each other (Tarjan), counting a
/// file that imports itself.
List<Set<String>> _loops(Map<String, List<({int line, String to})>> edges) {
  var counter = 0;
  final index = <String, int>{};
  final low = <String, int>{};
  final stack = <String>[];
  final onStack = <String>{};
  final groups = <Set<String>>[];

  void visit(String node) {
    index[node] = low[node] = counter++;
    stack.add(node);
    onStack.add(node);
    for (final e in edges[node]!) {
      if (!index.containsKey(e.to)) {
        visit(e.to);
        low[node] = _min(low[node]!, low[e.to]!);
      } else if (onStack.contains(e.to)) {
        low[node] = _min(low[node]!, index[e.to]!);
      }
    }
    if (low[node] != index[node]) return;
    final group = <String>{};
    String member;
    do {
      member = stack.removeLast();
      onStack.remove(member);
      group.add(member);
    } while (member != node);
    final selfLoop = edges[node]!.any((e) => e.to == node);
    if (group.length > 1 || selfLoop) groups.add(group);
  }

  for (final node in edges.keys.toList()..sort()) {
    if (!index.containsKey(node)) visit(node);
  }
  return groups;
}

int _min(int a, int b) => a < b ? a : b;

/// The shortest loop from [start] back to itself inside [group], as
/// `[start, ..., start]`.
List<String> _shortestWayBack(
  Map<String, List<({int line, String to})>> edges,
  String start,
  Set<String> group,
) {
  final came = <String, String>{};
  final queue = [start];
  while (queue.isNotEmpty) {
    final node = queue.removeAt(0);
    for (final e in edges[node]!.where((e) => group.contains(e.to))) {
      if (e.to == start) {
        final back = [node];
        while (back.last != start) {
          back.add(came[back.last]!);
        }
        return [...back.reversed, start];
      }
      if (came.containsKey(e.to)) continue;
      came[e.to] = node;
      queue.add(e.to);
    }
  }
  return [start, start];
}
