import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_segmented_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

final List<ClaroOption<String>> _ways = [
  ClaroOption(value: 'phone', label: 'Phone code'),
  ClaroOption(value: 'email', label: 'Email'),
];

void main() {
  final picked = <String>[];
  setUp(picked.clear);

  Widget control({String value = 'phone'}) => ClaroSegmentedControl(
    label: 'Sign in by',
    options: _ways,
    value: value,
    onChanged: picked.add,
  );

  for (final (value, chosen, other, asks) in [
    ('phone', 'Phone code', 'Email', 'email'),
    ('email', 'Email', 'Phone code', 'phone'),
  ]) {
    testWidgets('$chosen chosen: read as selected, in its group; only the '
        'other asks', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, control(value: value));

      expect(find.bySemanticsLabel('Sign in by'), findsOneWidget);
      for (final (label, selected) in [(chosen, true), (other, false)]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(
            label: label,
            isSelected: selected,
            isInMutuallyExclusiveGroup: true,
            isButton: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)).rect.height,
          greaterThanOrEqualTo(Space.tapTarget),
        );
      }
      await tester.tap(find.text(chosen));
      expect(picked, isEmpty);
      await tester.tap(find.text(other));
      expect(picked, [asks]);
      handle.dispose();
    });
  }

  test('refuses one or five choices, a hint and an unknown value', () {
    ClaroOption<int> option(int i, {String? hint}) =>
        ClaroOption(value: i, label: '$i', hint: hint);
    for (final (options, value) in [
      ([option(0)], 0),
      ([for (var i = 0; i < 5; i += 1) option(i)], 0),
      ([option(0), option(1, hint: 'x')], 0),
      ([option(0), option(1)], 7),
    ]) {
      expect(
        () => ClaroSegmentedControl(
          label: 'x',
          options: options,
          value: value,
          onChanged: (_) {},
        ),
        throwsAssertionError,
      );
    }
  });

  testWidgets('long words wrap at 360 dp and text 2.0', (tester) async {
    await expectFits(
      tester,
      ClaroSegmentedControl(
        label: 'x',
        options: [
          ClaroOption(value: 'a', label: longTelugu),
          ClaroOption(value: 'b', label: longHindi),
        ],
        value: 'a',
        onChanged: picked.add,
      ),
    );
    expect(tester.getSize(find.byType(SegmentedButton<String>)).width, 360);
  });

  testAccessible('a segmented control', control());
}
