import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_radio_group.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

List<ClaroOption<String>> _options({String? hint}) => [
  ClaroOption(value: 'states', label: 'Whole states', hint: hint),
  ClaroOption(value: 'projects', label: 'Chosen projects'),
];

void main() {
  final picked = <String>[];
  setUp(picked.clear);

  Widget group({String? value = 'states', String? hint}) => ClaroRadioGroup(
    label: 'Can see',
    options: _options(hint: hint),
    value: value,
    onChanged: picked.add,
  );

  testWidgets('a tap on another choice asks for it, on the chosen one not', (
    tester,
  ) async {
    await pumpInApp(tester, group(hint: 'New ones too.'));

    await tester.tap(find.text('Whole states'));
    await tester.tap(find.text('New ones too.'));
    expect(picked, isEmpty);
    await tester.tap(find.text('Chosen projects'));
    expect(picked, ['projects']);
  });

  testWidgets('TalkBack: the group, then each choice and whether chosen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, group(hint: 'New ones too.'));

    expect(find.bySemanticsLabel('Can see'), findsOneWidget);
    for (final (label, chosen) in [
      ('Whole states\nNew ones too.', true),
      ('Chosen projects', false),
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          hasCheckedState: true,
          isChecked: chosen,
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    }
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.role == SemanticsRole.radioGroup,
      ),
      findsOneWidget,
    );
    for (final row in find.byType(InkWell).evaluate()) {
      expect(row.size!.height, greaterThanOrEqualTo(Space.tapTarget));
    }
    handle.dispose();
  });

  testWidgets('nothing chosen: no choice is checked', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, group(value: null));

    for (final label in ['Whole states', 'Chosen projects']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
    }
    await tester.tap(find.text('Whole states'));
    expect(picked, ['states']);
    handle.dispose();
  });

  test('refuses one choice, a repeated value, an unknown value and blanks', () {
    final one = ClaroOption(value: 'a', label: 'A');
    for (final (options, value) in [
      ([one], null),
      ([one, one], null),
      (_options(), 'gone'),
    ]) {
      expect(
        () => ClaroRadioGroup(
          label: 'x',
          options: options,
          value: value,
          onChanged: picked.add,
        ),
        throwsAssertionError,
      );
    }
    expect(() => ClaroOption(value: 'a', label: ' '), throwsAssertionError);
    expect(
      () => ClaroOption(value: 'a', label: 'A', hint: ''),
      throwsAssertionError,
    );
    expect(
      () => ClaroRadioGroup(
        label: ' ',
        options: _options(),
        value: null,
        onChanged: picked.add,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('long words wrap at 360 dp and text 2.0', (tester) async {
    await expectFits(
      tester,
      ClaroRadioGroup(
        label: longHindi,
        options: [
          ClaroOption(value: 'a', label: longTelugu, hint: longHindi),
          ClaroOption(value: 'b', label: longHindi),
        ],
        value: 'a',
        onChanged: picked.add,
      ),
    );
  });

  testAccessible('a radio group', group(hint: 'New ones too.'));
  testAccessible('a radio group with nothing chosen', group(value: null));
}
