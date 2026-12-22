import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/import_rules.dart';

/// A seeded app in a temp folder: [files] are written under it as given.
Directory seedApp(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('import-rules-');
  addTearDown(() => root.deleteSync(recursive: true));
  File('${root.path}/pubspec.yaml').writeAsStringSync('name: sample\n');
  for (final MapEntry(key: path, value: text) in files.entries) {
    File('${root.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }
  return root;
}

/// The app's real rules, so each test proves the file `main` is checked with.
ImportRules realRules() =>
    ImportRules.parse(File(rulesPath).readAsStringSync());

/// The real rules over [files]; a screen is always there, so that the rule
/// about screens has something to match, as it has in the real app.
List<String> check(Map<String, String> files) => findViolations(
  seedApp({'lib/ui/start/placeholder.dart': '', ...files}),
  realRules(),
).map((v) => '$v').toList();

void main() {
  group('the rules, one seeded import each', () {
    test('ui-no-services: a screen imports a service', () {
      final problems = check({
        'lib/ui/start/start_screen.dart':
            "import 'package:sample/data/services/api/client.dart';\n",
        'lib/data/services/api/client.dart': '',
      });

      expect(
        problems,
        contains(
          'lib/ui/start/start_screen.dart:1 imports '
          'lib/data/services/api/client.dart: screens may not call services, '
          'the network or storage packages; go through a repository '
          '(tool/import_rules.yaml, rule ui-no-services)',
        ),
      );
    });

    test('ui-no-services: a screen imports dio or drift', () {
      final problems = check({
        'lib/ui/start/a.dart': "import 'package:dio/dio.dart';\n",
        'lib/ui/start/b.dart': "import 'package:drift/drift.dart';\n",
      });

      expect(problems, hasLength(2));
      expect(
        problems[0],
        contains('lib/ui/start/a.dart:1 imports package:dio'),
      );
      expect(
        problems[1],
        contains('lib/ui/start/b.dart:1 imports package:drift'),
      );
      expect(problems, everyElement(contains('rule ui-no-services')));
    });

    test('ui-no-services: a screen imports any other storage or network '
        'package', () {
      const packages = [
        'package:http/http.dart',
        'package:drift_flutter/drift_flutter.dart',
        'package:sqlite3/sqlite3.dart',
        'package:sqflite/sqflite.dart',
        'package:shared_preferences/shared_preferences.dart',
        'package:flutter_secure_storage/flutter_secure_storage.dart',
      ];
      final problems = check({
        for (final (i, uri) in packages.indexed)
          'lib/ui/start/s$i.dart': "import '$uri';\n",
      });

      expect(problems, hasLength(packages.length));
      for (final (i, uri) in packages.indexed) {
        expect(problems[i], contains('lib/ui/start/s$i.dart:1 imports $uri'));
        expect(problems[i], contains('rule ui-no-services'));
      }
    });

    test('ui-no-services: packages that are not services stay allowed', () {
      final problems = check({
        'lib/ui/start/s.dart':
            "import 'package:connectivity_plus/connectivity_plus.dart';\n"
            "import 'package:http_parser/http_parser.dart';\n",
      });

      expect(problems, isEmpty);
    });

    test('data-no-ui: the data layer imports a screen', () {
      final problems = check({
        'lib/data/repositories/r.dart': "import '../../ui/start/s.dart';\n",
        'lib/ui/start/s.dart': '',
      });

      expect(problems, hasLength(1));
      expect(problems.single, contains('lib/data/repositories/r.dart:1'));
      expect(problems.single, contains('imports lib/ui/start/s.dart'));
      expect(problems.single, contains('rule data-no-ui'));
    });

    test('domain-no-data-or-ui: domain imports data and ui', () {
      final problems = check({
        'lib/domain/a.dart': "import 'package:sample/data/x.dart';\n",
        'lib/domain/b.dart': "import 'package:sample/ui/core/y.dart';\n",
        'lib/data/x.dart': '',
        'lib/ui/core/y.dart': '',
      });

      expect(problems, hasLength(2));
      expect(problems, everyElement(contains('rule domain-no-data-or-ui')));
    });

    test('ui-no-cross-feature: a feature imports another feature', () {
      final problems = check({
        'lib/ui/start/s.dart': "import '../orders/o.dart';\n",
        'lib/ui/orders/o.dart': '',
      });

      expect(problems, hasLength(1));
      expect(problems.single, contains('lib/ui/start/s.dart:1'));
      expect(problems.single, contains('rule ui-no-cross-feature'));
    });

    test('ui-no-cross-feature: a feature may use ui/core and itself', () {
      final problems = check({
        'lib/ui/start/s.dart':
            "import 'package:sample/ui/core/l10n/t.dart';\n"
            "import 'widgets/w.dart';\n",
        'lib/ui/start/widgets/w.dart': '',
        'lib/ui/core/l10n/t.dart': '',
      });

      expect(problems, isEmpty);
    });

    test('ui-no-cross-feature: ui/core may not import a feature', () {
      final problems = check({
        'lib/ui/core/c.dart': "import 'package:sample/ui/start/s.dart';\n",
        'lib/ui/start/s.dart': '',
      });

      expect(problems.single, contains('rule ui-no-cross-feature'));
    });

    test('api-client-only-in-api-service: another folder imports it', () {
      final problems = check({
        'lib/data/repositories/r.dart':
            "import 'package:sample/data/services/api/generated/api.dart';\n",
        'lib/data/services/api/generated/api.dart': '',
        'lib/data/services/api/api_service.dart':
            "import 'generated/api.dart';\n",
      });

      expect(problems, hasLength(1));
      expect(problems.single, contains('lib/data/repositories/r.dart:1'));
      expect(problems.single, contains('rule api-client-only-in-api-service'));
    });

    test('no-cycles: two files import each other', () {
      final problems = check({
        'lib/utils/a.dart': "import 'b.dart';\n",
        'lib/utils/b.dart': "\nimport 'a.dart';\n",
      });

      expect(
        problems.single,
        'lib/utils/a.dart:1 is part of an import cycle: '
        'lib/utils/a.dart -> lib/utils/b.dart -> lib/utils/a.dart: '
        'break the cycle by moving what both files need into a third '
        'file (tool/import_rules.yaml, rule no-cycles)',
      );
    });

    test('no-cycles: a longer loop and a file that imports itself', () {
      final problems = check({
        'lib/a.dart': "import 'b.dart';\n",
        'lib/b.dart': "import 'c.dart';\n",
        'lib/c.dart': "import 'a.dart';\nimport 'b.dart';\n",
        'lib/d.dart': "import 'd.dart';\n",
        'lib/e.dart': "import 'a.dart';\n",
      });

      expect(problems, hasLength(2));
      expect(
        problems[0],
        contains('lib/a.dart -> lib/b.dart -> lib/c.dart -> lib/a.dart'),
      );
      expect(problems[1], contains('lib/d.dart -> lib/d.dart'));
    });

    test('a tidy app passes', () {
      final problems = check({
        'lib/ui/start/s.dart':
            "import 'package:sample/data/repositories/r.dart';\n"
            "import 'package:sample/domain/m.dart';\n"
            "import 'package:flutter/widgets.dart';\n",
        'lib/data/repositories/r.dart':
            "import 'package:sample/data/services/api/api_service.dart';\n"
            "import 'package:sample/domain/m.dart';\n",
        'lib/data/services/api/api_service.dart':
            "import 'package:dio/dio.dart';\n"
            "import 'generated/api.dart';\n",
        'lib/data/services/api/generated/api.dart': '',
        'lib/domain/m.dart': "import 'dart:async';\n",
      });

      expect(problems, isEmpty);
    });

    test('generated code is not checked, even in a loop', () {
      final problems = check({
        'lib/ui/core/l10n/generated/x.dart': "import 'y.dart';\n",
        'lib/ui/core/l10n/generated/y.dart':
            "import 'package:sample/data/services/s.dart';\n"
            "import 'x.dart';\n",
        'lib/ui/a.g.dart': "import 'package:sample/data/services/s.dart';\n",
      });

      expect(problems, isEmpty);
    });
  });

  group('the real app', () {
    test('main passes its own rules', () {
      final problems = findViolations(Directory.current, realRules());

      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });

  group('parseDirectives', () {
    test('reads import, export and part, with their lines', () {
      const source = '''
import 'a.dart';
import "package:x/b.dart" as b show Thing;
export 'c.dart' hide Other;
part 'd.g.dart';
part of 'e.dart';
import r'raw.dart';
''';

      expect(parseDirectives(source), [
        (line: 1, uri: 'a.dart'),
        (line: 2, uri: 'package:x/b.dart'),
        (line: 3, uri: 'c.dart'),
        (line: 4, uri: 'd.g.dart'),
        (line: 6, uri: 'raw.dart'),
      ]);
    });

    test('reads a conditional import and one split over lines', () {
      const source = '''
import 'stub.dart'
    if (dart.library.io) 'io.dart'
    if (dart.library.js_interop) 'web.dart';
import
    'next.dart';
''';

      expect(parseDirectives(source), [
        (line: 1, uri: 'stub.dart'),
        (line: 1, uri: 'io.dart'),
        (line: 1, uri: 'web.dart'),
      ]);
    });

    test('skips comments, and keeps the lines right after them', () {
      const source = '''
// import 'line_comment.dart';
/* import 'block.dart';
import 'inside_block.dart'; */
import 'real.dart'; // import 'trailing.dart';
''';

      expect(parseDirectives(source), [(line: 4, uri: 'real.dart')]);
    });

    test('ignores the word import inside code', () {
      const source = '''
void main() {
  final text = 'import "not_a_directive.dart";';
  print(text);
}
''';

      expect(parseDirectives(source), isEmpty);
    });
  });

  group('resolveImport', () {
    String resolve(String file, String uri) =>
        resolveImport(file: file, uri: uri, package: 'sample');

    test('turns package and relative forms into lib paths', () {
      expect(
        resolve('lib/a/b.dart', 'package:sample/x/y.dart'),
        'lib/x/y.dart',
      );
      expect(resolve('lib/a/b.dart', 'c.dart'), 'lib/a/c.dart');
      expect(resolve('lib/a/b/c.dart', '../../x.dart'), 'lib/x.dart');
      expect(resolve('lib/a/b.dart', './d/e.dart'), 'lib/a/d/e.dart');
    });

    test('leaves other packages and dart: libraries as written', () {
      expect(
        resolve('lib/a.dart', 'package:dio/dio.dart'),
        'package:dio/dio.dart',
      );
      expect(resolve('lib/a.dart', 'dart:io'), 'dart:io');
    });
  });

  group('globToRegExp', () {
    test('star stays in one folder, double star goes deep', () {
      expect(globToRegExp('lib/ui/*').hasMatch('lib/ui/a.dart'), isTrue);
      expect(globToRegExp('lib/ui/*').hasMatch('lib/ui/a/b.dart'), isFalse);
      expect(globToRegExp('lib/ui/**').hasMatch('lib/ui/a/b.dart'), isTrue);
      expect(globToRegExp('**/*.g.dart').hasMatch('a.g.dart'), isTrue);
      expect(globToRegExp('**/*.g.dart').hasMatch('lib/x/a.g.dart'), isTrue);
      expect(globToRegExp('a.dart').hasMatch('abdart'), isFalse);
    });
  });

  group('ImportRules.parse', () {
    const head = 'rules:\n';

    test('says what is wrong with a bad file', () {
      void rejects(String yaml, String words) => expect(
        () => ImportRules.parse(yaml),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains(words),
          ),
        ),
      );

      rejects('nothing: 1\n', 'needs a "rules:" list');
      rejects('$head  - just text\n', 'every rule is a map');
      rejects('$head  - {id: a, type: forbid}\n', 'needs id, type, why');
      rejects('$head  - {id: a, type: nope, why: w}\n', 'unknown type');
      rejects('$head  - {id: a, type: forbid, why: w}\n', 'missing a field');
      rejects('$head  - {id: a, type: features, why: w}\n', 'missing a field');
    });

    test('a pubspec without a name is refused', () {
      expect(() => packageName('version: 1\n'), throwsFormatException);
    });
  });

  group('a rule that matches nothing', () {
    const forbid = '''
rules:
  - id: ui-no-services
    type: forbid
    from: [lib/ui/**]
    to: [package:dio/**]
    why: w
''';

    List<String> run(String yaml, Map<String, String> files) => findViolations(
      seedApp(files),
      ImportRules.parse(yaml),
    ).map((v) => '$v').toList();

    test('fails when its folder is gone, naming the rule', () {
      final problems = run(forbid, {'lib/screens/s.dart': ''});

      expect(problems, hasLength(1));
      expect(
        problems.single,
        contains(
          'rule ui-no-services matches no files: was a folder renamed? '
          'update tool/import_rules.yaml',
        ),
      );
    });

    test('passes while its folder has files', () {
      expect(run(forbid, {'lib/ui/s.dart': ''}), isEmpty);
    });

    test('an optional rule, for a layer not built yet, may match nothing', () {
      final optional = forbid.replaceFirst(
        'why: w',
        'why: w\n    optional: true',
      );

      expect(run(optional, {'lib/screens/s.dart': ''}), isEmpty);
    });

    test('an optional rule still works once its folder exists', () {
      final optional = forbid.replaceFirst(
        'why: w',
        'why: w\n    optional: true',
      );
      final problems = run(optional, {
        'lib/ui/s.dart': "import 'package:dio/dio.dart';\n",
      });

      expect(problems.single, contains('rule ui-no-services'));
    });

    test('an app with no lib/ at all fails the required rules', () {
      expect(run(forbid, {}), hasLength(1));
    });
  });
}
