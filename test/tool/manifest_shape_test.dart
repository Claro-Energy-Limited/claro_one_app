// The bundle manifest holds only what crm-v2 writes (crm-v2 spec
// 20261222-1719): .gitleaks.toml lets a 64-hex value pass in this file, so the
// bundle check refuses any other name, value or layout.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show manifestShape;

void main() {
  final hash = sha256.convert(utf8.encode('a bundle file')).toString();
  String laid(Map<String, Object?> json) =>
      '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  Map<String, Object?> manifest({Map<String, Object?>? files}) => {
    'bundleVersion': 1,
    'crmV2Commit': '41d990c',
    'files': files ?? {'contract/app-api.json': hash},
  };

  test('the manifest crm-v2 writes passes', () {
    expect(manifestShape(laid(manifest())), isNull);
  });

  test('a name crm-v2 never writes fails, named', () {
    final json = manifest()..['signingKey'] = hash;
    expect(manifestShape(laid(json)), contains('signingKey'));
  });

  test('a files value that is not 64 lowercase hex fails, named', () {
    for (final value in <Object>[
      hash.toUpperCase(),
      hash.substring(1),
      'x$hash',
      1,
    ]) {
      final json = manifest(files: {'contract/app-api.json': value});
      expect(manifestShape(laid(json)), contains('contract/app-api.json'));
    }
  });

  test('no files list fails', () {
    final json = manifest()..remove('files');
    expect(manifestShape(laid(json)), contains('no files list'));
  });

  test('a version or commit id of the wrong form fails', () {
    for (final (name, value) in [
      ('bundleVersion', '1'),
      ('crmV2Commit', 'main'),
      ('crmV2Commit', '41D990C'),
    ]) {
      final json = manifest()..[name] = value;
      expect(manifestShape(laid(json)), contains('crmV2Commit'));
    }
  });

  test('a repeated name, which decoding would drop, fails', () {
    // The first "files" would hide its value from the hash check.
    final text = laid(manifest()).replaceFirst(
      '"files": {',
      '"files": {"a-api.json": "$hash"},\n  "files": {',
    );
    expect(manifestShape(text), contains('laid out'));
  });

  test('text that is not a JSON object fails', () {
    expect(manifestShape('not json'), contains('not JSON'));
    expect(manifestShape('[]\n'), contains('not a JSON object'));
  });
}
