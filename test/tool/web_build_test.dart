import 'package:flutter_test/flutter_test.dart';

import '../../tool/check.dart' show keepsWebBuild, webBuild;

void main() {
  const preview = {'PREVIEW_BASE_HREF': '/claro_one_app/pr-7/'};

  test('CI and a laptop build at the root and keep nothing', () {
    for (final environment in [
      <String, String>{},
      {'PREVIEW_BASE_HREF': ''},
    ]) {
      expect(webBuild(environment).join(' '), endsWith('--base-href /'));
      expect(keepsWebBuild(environment), isFalse);
    }
  });

  test('a preview builds for its folder and keeps the build', () {
    expect(
      webBuild(preview).join(' '),
      'flutter build web --release --base-href /claro_one_app/pr-7/',
    );
    expect(keepsWebBuild(preview), isTrue);
  });
}
