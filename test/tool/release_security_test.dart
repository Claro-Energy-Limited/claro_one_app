// Release-build security (crm-v2 spec 20261222-1719 section 5.5, task N6):
// each item fails on its seeded defect, and the clean app passes.
//
// The dump fixture is written to the format of `aapt2 dump xmltree` as AOSP's
// tools/aapt2/Debug.cpp (XmlPrinter, on AOSP's main branch) prints it, not
// captured from a real APK: the first real proof is CI on the pull request.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show findAapt2, sourceSecurityProblems;
import '../../tool/release_security.dart';
import 'seeded_folder.dart';

const _ns = 'http://schemas.android.com/apk/res/android';

String _text(String name, String value) =>
    'A: $_ns:$name(0x01010003)="$value" (Raw: "$value")';

String _flag(String name, {required bool value}) =>
    'A: $_ns:$name(0x01010280)=$value';

/// A merged release manifest as the app, Flutter and AndroidX make it.
/// [application] adds or replaces lines of `<application>`; [components] adds
/// elements to it.
String dump({
  Map<String, String?> application = const {},
  String components = '',
}) {
  final flags = <String, String?>{
    'allowBackup': _flag('allowBackup', value: false),
    'usesCleartextTraffic': _flag('usesCleartextTraffic', value: false),
    'dataExtractionRules':
        'A: $_ns:dataExtractionRules(0x0101063e)=@0x7f0f0000',
    ...application,
  };
  return '''
N: android=$_ns (line=2)
  E: manifest (line=2)
    A: package="com.claroenergy.claroone" (Raw: "com.claroenergy.claroone")
      E: queries (line=40)
      E: application (line=49)
        ${_text('name', 'android.app.Application')}
        ${flags.values.nonNulls.join('\n        ')}
          E: activity (line=56)
            ${_text('name', 'com.claroenergy.claroone.MainActivity')}
            ${_flag('exported', value: true)}
              E: intent-filter (line=68)
                  E: action (line=69)
                    ${_text('name', 'android.intent.action.MAIN')}
                  E: category (line=71)
                    ${_text('name', 'android.intent.category.LAUNCHER')}
          E: meta-data (line=78)
            ${_text('name', 'flutterEmbedding')}
          E: provider (line=83)
            ${_text('name', 'androidx.startup.InitializationProvider')}
            ${_flag('exported', value: false)}
          E: receiver (line=92)
            ${_text('name', 'androidx.profileinstaller.ProfileInstallReceiver')}
            ${_text('permission', 'android.permission.DUMP')}
            ${_flag('exported', value: true)}
              E: intent-filter (line=99)
                  E: action (line=100)
                    ${_text('name', 'androidx.profileinstaller.action.INSTALL')}
$components''';
}

String component(
  String tag, {
  String name = 'x.Open',
  bool? exported = true,
  Map<String, String> extra = const {},
  bool filter = false,
}) => [
  '          E: $tag (line=120)',
  '            ${_text('name', name)}',
  if (exported != null) '            ${_flag('exported', value: exported)}',
  for (final MapEntry(:key, :value) in extra.entries)
    '            ${_text(key, value)}',
  if (filter) '              E: intent-filter (line=121)',
].join('\n');

List<String> problems(String text) =>
    manifestProblems(parseDump(text), where: 'app.apk', whole: true);

Matcher only(String words) =>
    allOf(hasLength(1), everyElement(contains(words)));

void main() {
  test('the clean merged manifest passes', () {
    expect(problems(dump()), isEmpty);
  });

  test('a debuggable build fails', () {
    final text = dump(
      application: {'debuggable': _flag('debuggable', value: true)},
    );
    expect(problems(text), only('debuggable'));
  });

  test('backup on fails, said or left to its default', () {
    for (final line in [_flag('allowBackup', value: true), null]) {
      final text = dump(application: {'allowBackup': line});
      expect(problems(text), only('backup on'));
    }
  });

  test('device transfer left on fails', () {
    final text = dump(application: {'dataExtractionRules': null});
    expect(problems(text), only('device transfer'));
  });

  test('clear text on fails: said, left out, or through a config', () {
    for (final application in <Map<String, String?>>[
      {'usesCleartextTraffic': _flag('usesCleartextTraffic', value: true)},
      {'usesCleartextTraffic': null},
      {
        'networkSecurityConfig':
            'A: $_ns:networkSecurityConfig(0x01010527)=@0x7f0f0001',
      },
    ]) {
      expect(
        problems(dump(application: application)),
        only('clear-text traffic'),
      );
    }
  });

  test('each kind of exported component without a permission fails', () {
    for (final tag in [
      'activity',
      'activity-alias',
      'service',
      'receiver',
      'provider',
    ]) {
      expect(
        problems(dump(components: component(tag))),
        only('exported $tag x.Open without a permission'),
      );
    }
    // Exported by its intent filter alone.
    final implied = component('service', exported: null, filter: true);
    expect(problems(dump(components: implied)), only('exported service'));
    // A second launcher is not the app's entry.
    final other = dump().replaceAll('claroone.MainActivity', 'other.Activity');
    expect(problems(other), only('exported activity'));
  });

  test('a provider is not guarded by the application permission', () {
    final guard = {
      'permission': 'A: $_ns:permission(0x01010006)="x.P" (Raw: "x.P")',
    };
    final open = component('provider');
    expect(
      problems(dump(application: guard, components: open)),
      only('exported provider'),
    );
    expect(
      problems(dump(application: guard, components: component('service'))),
      isEmpty,
    );
  });

  test('a second filter on MainActivity is a new way into the app', () {
    final link = dump().replaceFirst(
      '          E: meta-data',
      '              E: intent-filter (line=76)\n'
          '                  E: action (line=77)\n'
          '                    ${_text('name', 'android.intent.action.VIEW')}\n'
          '          E: meta-data',
    );
    expect(problems(link), only('a new way into the app'));
    final widened = dump().replaceFirst(
      '                  E: category (line=71)',
      '                  E: data (line=70)\n'
          '                    ${_text('scheme', 'claro')}\n'
          '                  E: category (line=71)',
    );
    expect(problems(widened), only('a new way into the app'));
  });

  test("the rules file is found in aapt2's resource table", () {
    // As `aapt2 dump resources` 2.20 printed another app's APK.
    const table = '''
  type xml id=12 entryCount=2
    resource 0x7f120000 xml/backup_rules
      () (file) res/xml/backup_rules.xml type=XML
    resource 0x7f120001 xml/data_extraction_rules
      () (file) res/9w.xml type=XML
      (v31) (file) res/Qk.xml type=XML
''';
    expect(resourceFiles(table, '@0x7f120001'), ['res/9w.xml', 'res/Qk.xml']);
    expect(resourceFiles(table, '@0x7f120009'), isEmpty);
  });

  test('a compiled rules file is judged as the source one is', () {
    String section(String name, Iterable<String> domains) => [
      '    E: $name (line=7)',
      for (final domain in domains) ...[
        '        E: exclude (line=8)',
        '          A: domain="$domain" (Raw: "$domain")',
        '          A: path="." (Raw: ".")',
      ],
    ].join('\n');
    List<String> judge(Iterable<String> moved) => extractionRulesProblems(
      parseDump(
        'E: data-extraction-rules (line=6)\n'
        '${section('cloud-backup', backupDomains)}\n'
        '${section('device-transfer', moved)}\n',
      ),
      where: 'app.apk',
    );
    expect(judge(backupDomains), isEmpty);
    expect(judge(backupDomains.skip(1)), only('<device-transfer> keeps root'));
  });

  test('private and permission-guarded components pass', () {
    final text = dump(
      components: [
        component('service', exported: false, filter: true),
        component('provider', exported: null, filter: true),
        component('receiver', extra: {'permission': 'x.P'}),
        component(
          'provider',
          extra: {'readPermission': 'x.R', 'writePermission': 'x.W'},
        ),
      ].join('\n'),
    );
    expect(problems(text), isEmpty);
    final half = component('provider', extra: {'readPermission': 'x.R'});
    expect(problems(dump(components: half)), only('exported provider'));
  });

  test('a dump with no application fails, never passes unread', () {
    expect(problems('something else'), only('no <application>'));
  });

  group('obfuscation', () {
    List<String> evidence(String library, Set<String> symbols) =>
        obfuscationProblems(
          where: 'app.apk',
          abi: 'arm64-v8a',
          library: library.codeUnits,
          symbols: symbols,
        );
    const symbols = {'app.android-arm64.symbols'};

    test('passes with the symbol file and the name hidden', () {
      expect(evidence('\u0000aB\u0000', symbols), isEmpty);
    });

    test('fails when the class name can be read', () {
      expect(
        evidence('\u0000ClaroOneApp\u0000', symbols),
        only('not obfuscated: ClaroOneApp is readable'),
      );
    });

    test('fails without the symbol file, or on an empty library', () {
      expect(evidence('aB', {}), only('no symbol file for arm64-v8a'));
      expect(evidence('', symbols), only('libapp.so is empty'));
    });

    test('the marker must still be a class of the app', () {
      final main = File('lib/main.dart').readAsStringSync();
      expect(markerProblems(main), isEmpty);
      expect(markerProblems('class Renamed {}'), only('cannot be proven'));
    });
  });

  group('android/ and ios/ as written', () {
    const manifest = 'android/app/src/main/AndroidManifest.xml';
    const rules = 'android/app/src/main/res/xml/data_extraction_rules.xml';
    const gradle = 'android/app/build.gradle.kts';
    const plist = 'ios/Runner/Info.plist';

    const openRules =
        '<data-extraction-rules><device-transfer/></data-extraction-rules>';

    /// This repo's own files, with [change] made to one of them.
    List<String> seeded([String? path, String Function(String)? change]) {
      final files = {
        for (final p in [manifest, rules, gradle, plist, 'lib/main.dart'])
          p: File(p).readAsStringSync(),
      };
      if (path != null) {
        final before = files[path] ?? '';
        files[path] = change!(before);
        expect(files[path], isNot(before), reason: 'the seed changed nothing');
      }
      return sourceSecurityProblems(seedFolder(files));
    }

    test('this repo passes', () {
      expect(seeded(), isEmpty);
    });

    test('each manifest defect fails, naming the item', () {
      for (final (from, to, words) in [
        ('allowBackup="false"', 'allowBackup="true"', 'backup on'),
        ('Traffic="false"', 'Traffic="true"', 'clear-text traffic'),
        (
          '<application',
          '<application android:debuggable="true"',
          'debuggable',
        ),
        (
          '</application>',
          '<activity android:name=".Open" android:exported="true"/>\n'
              '</application>',
          'exported activity .Open',
        ),
      ]) {
        expect(seeded(manifest, (t) => t.replaceFirst(from, to)), only(words));
      }
    });

    test('the main manifest may name only the checked rules file', () {
      expect(
        seeded(
          manifest,
          (t) =>
              t.replaceFirst('@xml/data_extraction_rules', '@xml/open_rules'),
        ),
        only('must be "@xml/data_extraction_rules"'),
      );
    });

    test('no overlay may loosen backup or clear text', () {
      for (final set in ['release', 'debug', 'profile', 'prod']) {
        for (final (line, words) in [
          ('android:dataExtractionRules="@xml/open_rules"', 'may set'),
          ('android:fullBackupContent="@xml/open_rules"', 'may set'),
          ('tools:remove="android:allowBackup"', 'allowBackup'),
          ('tools:replace="android:label, android:allowBackup"', 'allowBackup'),
          ('tools:remove="android:usesCleartextTraffic"', 'usesCleartext'),
          ('tools:replace="android:networkSecurityConfig"', 'networkSecurity'),
          ('tools:remove="android:dataExtractionRules"', 'dataExtraction'),
          ('tools:replace="android:fullBackupContent"', 'fullBackup'),
        ]) {
          expect(
            seeded(
              'android/app/src/$set/AndroidManifest.xml',
              (_) => '<manifest><application $line/></manifest>',
            ),
            only(words),
            reason: '$set $line',
          );
        }
      }
    });

    test('a second copy of the rules file fails', () {
      for (final path in [
        'android/app/src/release/res/xml/data_extraction_rules.xml',
        'android/app/src/main/res/xml-v31/data_extraction_rules.xml',
      ]) {
        expect(seeded(path, (_) => openRules), only('second copy'));
      }
    });

    test('a release overlay may not turn backup on; debug may', () {
      const overlay =
          '<manifest><application android:allowBackup="true"/></manifest>';
      expect(
        seeded('android/app/src/release/AndroidManifest.xml', (_) => overlay),
        only('backup on'),
      );
      expect(
        seeded('android/app/src/debug/AndroidManifest.xml', (_) => overlay),
        isEmpty,
      );
    });

    test('a domain left in the extraction rules fails', () {
      expect(
        seeded(
          rules,
          (t) => t.replaceFirst('<exclude domain="database" path="." />', ''),
        ),
        only('<cloud-backup> keeps database'),
      );
      expect(
        seeded(rules, (t) => t.replaceAll('device-transfer>', 'other>')),
        only('<device-transfer> keeps'),
      );
    });

    test('a debuggable Gradle build type fails', () {
      expect(
        seeded(
          gradle,
          (t) => t.replaceFirst('release {', 'release { isDebuggable = true'),
        ),
        only('debuggable'),
      );
    });

    test('arbitrary loads in Info.plist fail; false passes', () {
      String ats(String key, String value) =>
          '<dict><key>NSAppTransportSecurity</key><dict><key>$key</key>'
          '$value</dict>';
      List<String> withKey(String key, String value) =>
          seeded(plist, (t) => t.replaceFirst('<dict>', ats(key, value)));
      for (final (key, value) in [
        ('NSAllowsArbitraryLoads', '<true/>'),
        ('NSAllowsArbitraryLoadsInWebContent', '<true/>'),
        ('NSAllowsArbitraryLoadsForMedia', '<true/>'),
        ('NSAllowsLocalNetworking', '<true/>'),
        ('NSExceptionAllowsInsecureHTTPLoads', '<true/>'),
        ('NSThirdPartyExceptionAllowsInsecureHTTPLoads', '<true/>'),
        ('NSExceptionRequiresForwardSecrecy', '<false/>'),
        ('NSThirdPartyExceptionRequiresForwardSecrecy', '<false/>'),
        ('NSExceptionMinimumTLSVersion', '<string>TLSv1.0</string>'),
        ('NSThirdPartyExceptionMinimumTLSVersion', '<string>TLSv1.1</string>'),
      ]) {
        expect(withKey(key, value), only(': $key'), reason: key);
      }
      for (final (key, value) in [
        ('NSAllowsArbitraryLoads', '\n  <false/>'),
        ('NSAllowsLocalNetworking', '<false/>'),
        ('NSExceptionRequiresForwardSecrecy', '<true/>'),
        ('NSExceptionMinimumTLSVersion', '<string>TLSv1.2</string>'),
        ('NSExceptionMinimumTLSVersion', '<string>TLSv1.3</string>'),
      ]) {
        expect(withKey(key, value), isEmpty, reason: '$key $value');
      }
      expect(seeded(plist, (_) => 'bplist00'), only('cannot be checked'));
    });
  });

  test('aapt2 is taken from the newest build tools', () {
    final name = Platform.isWindows ? 'aapt2.exe' : 'aapt2';
    final sdk = seedFolder({
      'build-tools/9.0.0/$name': '',
      'build-tools/36.1.0/$name': '',
    });
    expect(findAapt2({'ANDROID_HOME': sdk.path}), contains('36.1.0'));
    expect(findAapt2({}), isNull);
  });
}
