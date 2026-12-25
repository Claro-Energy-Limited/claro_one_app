import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:claroone/ui/core/widgets/claro_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _reason = 'Always on.';

void main() {
  final changes = <bool>[];
  setUp(changes.clear);

  Widget toggle({
    bool value = false,
    bool busy = false,
    String? hint,
    String? reason,
  }) => ClaroSwitch(
    label: 'Inventory',
    value: value,
    busy: busy,
    hint: hint,
    disabledReason: reason == null
        ? null
        : ClaroDisabledReason.shownHere(reason),
    onChanged: changes.add,
  );

  for (final value in [false, true]) {
    testWidgets('${value ? 'on' : 'off'}: a tap anywhere on the row asks for '
        'the other', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, toggle(value: value));

      await tester.tap(find.text('Inventory'));
      await tester.tap(find.byType(Switch), warnIfMissed: false);

      expect(changes, [!value, !value]);
      expect(tester.widget<Switch>(find.byType(Switch)).value, value);
      expect(
        tester.getSize(find.byType(ClaroSwitch)).height,
        greaterThanOrEqualTo(Space.tapTarget),
      );
      expect(
        tester.getSemantics(find.byType(ClaroSwitch)),
        isSemantics(
          label: 'Inventory',
          hasToggledState: true,
          isToggled: value,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('busy: ignores taps, keeps its place, says to wait', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, toggle(value: true));
    final place = tester.getRect(find.byType(Switch));
    final label = tester.getRect(find.text('Inventory'));

    await pumpInApp(tester, toggle(value: true, busy: true));
    await tester.tap(find.text('Inventory'), warnIfMissed: false);
    await tester.tap(find.byType(Switch), warnIfMissed: false);

    expect(changes, isEmpty);
    expect(find.byType(ClaroSpinner), findsOneWidget);
    expect(tester.getRect(find.byType(Switch)), place);
    expect(tester.getRect(find.text('Inventory')), label);
    // Not greyed out: it is working, not unusable.
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNotNull);
    expect(
      tester.getSemantics(find.byType(ClaroSwitch)),
      isSemantics(
        label: 'Inventory',
        value: 'Please wait',
        isToggled: true,
        isEnabled: false,
        isLiveRegion: true,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('disabled: no tap, and the reason is shown and read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, toggle(value: true, reason: _reason));
    await tester.tap(find.text('Inventory'), warnIfMissed: false);

    expect(changes, isEmpty);
    expect(find.text(_reason), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroSwitch)),
      isSemantics(
        label: 'Inventory',
        hint: _reason,
        isToggled: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testDisabledReadable(
    toggle(value: true, hint: 'Its stock.', reason: _reason),
    ['Inventory', 'Its stock.', _reason],
    mark: (theme, states) => (
      theme.switchTheme.thumbColor!.resolve(states)!,
      theme.switchTheme.trackColor!.resolve(states)!,
    ),
  );

  testWidgets('long words wrap at 360 dp and text 2.0', (tester) async {
    await expectFits(
      tester,
      ClaroSwitch(
        label: longTelugu,
        value: true,
        busy: true,
        hint: longHindi,
        onChanged: changes.add,
      ),
    );
  });

  testAccessible('a switch that is off', toggle());
  testAccessible('a switch that is on', toggle(value: true));
  testAccessible('a busy switch', toggle(value: true, busy: true));
  testAccessible('a disabled switch', toggle(reason: _reason));
}
