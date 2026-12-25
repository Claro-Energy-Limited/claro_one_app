import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_checkbox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _reason = 'Always on.';

void main() {
  final changes = <bool>[];
  setUp(changes.clear);

  Widget box({bool value = false, String? hint, String? reason}) =>
      ClaroCheckbox(
        label: 'Logistics',
        value: value,
        hint: hint,
        disabledReason: reason == null
            ? null
            : ClaroDisabledReason.shownHere(reason),
        onChanged: changes.add,
      );

  for (final value in [false, true]) {
    testWidgets('${value ? 'ticked' : 'not ticked'}: a tap anywhere on the '
        'row asks for the other', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, box(value: value, hint: 'With Inventory.'));

      await tester.tap(find.text('Logistics'));
      await tester.tap(find.text('With Inventory.'));
      await tester.tap(find.byType(Checkbox), warnIfMissed: false);

      expect(changes, [!value, !value, !value]);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, value);
      expect(
        tester.getSize(find.byType(ClaroCheckbox)).height,
        greaterThanOrEqualTo(Space.tapTarget),
      );
      expect(
        tester.getSemantics(find.byType(ClaroCheckbox)),
        isSemantics(
          label: 'Logistics\nWith Inventory.',
          hasCheckedState: true,
          isChecked: value,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('disabled: no tap, and the reason is shown and read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, box(value: true, reason: _reason));
    await tester.tap(find.text('Logistics'), warnIfMissed: false);

    expect(changes, isEmpty);
    expect(find.text(_reason), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroCheckbox)),
      isSemantics(
        label: 'Logistics',
        hint: _reason,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testDisabledReadable(
    box(value: true, hint: 'With Inventory.', reason: _reason),
    ['Logistics', 'With Inventory.', _reason],
    mark: (theme, states) => (
      theme.checkboxTheme.checkColor!.resolve(states)!,
      theme.checkboxTheme.fillColor!.resolve(states)!,
    ),
  );

  testWidgets('refuses a blank label or hint', (tester) async {
    for (final (label, hint) in [(' ', null), ('Logistics', ' ')]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Material(
            child: ClaroCheckbox(
              label: label,
              hint: hint,
              value: false,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    }
  });

  testWidgets('long words wrap at 360 dp and text 2.0', (tester) async {
    await expectFits(
      tester,
      ClaroCheckbox(
        label: longTelugu,
        value: true,
        hint: longHindi,
        disabledReason: ClaroDisabledReason.shownHere(longTelugu),
        onChanged: changes.add,
      ),
    );
  });

  testAccessible('an unticked checkbox', box());
  testAccessible('a ticked checkbox', box(value: true, hint: 'With it.'));
  testAccessible('a disabled checkbox', box(reason: _reason));
}
