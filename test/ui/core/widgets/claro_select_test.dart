import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_select.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _reason = 'Choose a project first.';

final List<ClaroOption<String>> _states = [
  ClaroOption(value: '', label: 'Any state'),
  ClaroOption(value: 'tg', label: 'Telangana'),
  ClaroOption(value: 'mh', label: 'Maharashtra'),
];

void main() {
  final picked = <String>[];
  setUp(picked.clear);

  Widget select({String value = '', String? error, String? reason}) =>
      ClaroSelect(
        label: 'State',
        options: _states,
        value: value,
        error: error,
        disabledReason: reason == null
            ? null
            : ClaroDisabledReason.shownHere(reason),
        onChanged: picked.add,
      );

  /// The row of [label] in the open sheet.
  Finder inSheet(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  testWidgets('any state is a choice like another, shown from the start', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, select());

    expect(find.text('Any state'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroSelect<String>)),
      isSemantics(
        label: 'State',
        value: 'Any state',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSize(find.byType(InputDecorator)).height,
      greaterThanOrEqualTo(Space.tapTarget),
    );
    handle.dispose();
  });

  testWidgets('a tap opens the choices, the chosen one checked; picking '
      'another closes and asks for it', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, select(value: 'tg'));
    await tester.tap(find.text('Telangana'));
    await tester.pumpAndSettle();

    for (final (label, chosen) in [
      ('Any state', false),
      ('Telangana', true),
      ('Maharashtra', false),
    ]) {
      expect(
        tester.getSemantics(inSheet(label)),
        isSemantics(
          label: label,
          isChecked: chosen,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
    }
    await expectGuidelines(tester);
    await tester.tap(inSheet('Maharashtra'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(picked, ['mh']);
    handle.dispose();
  });

  testWidgets('picking the chosen one, or leaving, changes nothing', (
    tester,
  ) async {
    await pumpInApp(tester, select(value: 'tg'));
    await tester.tap(find.text('Telangana'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Telangana'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    await tester.tap(find.text('Telangana'));
    await tester.pumpAndSettle();
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(picked, isEmpty);
  });

  testWidgets('a long list scrolls to its end at 360 dp', (tester) async {
    useSmallPhone(tester);
    await pumpInApp(
      tester,
      ClaroSelect(
        label: 'State',
        options: [
          for (var i = 0; i < 36; i += 1)
            ClaroOption(value: i, label: 'State $i'),
        ],
        value: 0,
        onChanged: (v) => picked.add('$v'),
      ),
    );
    await tester.tap(find.text('State 0'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(inSheet('State 35'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('State 35'));
    await tester.pumpAndSettle();

    expect(picked, ['35']);
  });

  testWidgets('disabled: does not open, and the reason is shown and read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, select(reason: _reason));
    await tester.tap(find.text('Any state'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(_reason), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroSelect<String>)),
      isSemantics(
        label: 'State',
        value: 'Any state',
        hint: _reason,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('wrong: shows the error and reads it once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, select(error: 'Choose a state.'));

    expect(find.text('Choose a state.'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroSelect<String>)),
      isSemantics(
        label: 'State',
        hint: 'Choose a state.',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    handle.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('disabled text is readable, ${dark ? 'dark' : 'light'}', (
      tester,
    ) async {
      await pumpInApp(tester, select(reason: _reason), dark: dark);
      final theme = Theme.of(tester.element(find.byType(InputDecorator)));
      final fill = WidgetStateProperty.resolveAs<Color>(
        theme.inputDecorationTheme.fillColor!,
        {WidgetState.disabled},
      );

      expect(fill, theme.extension<ClaroPalette>()!.subtle);
      expectReadable(
        textColour(tester, 'Any state'),
        fill,
        what: 'disabled value',
      );
      expectTextsReadable(tester, [
        'State',
        _reason,
      ], theme.scaffoldBackgroundColor);
    });
  }

  test('refuses a value that is not among the choices', () {
    expect(() => select(value: 'xx'), throwsAssertionError);
    expect(() => select(error: ' '), throwsAssertionError);
  });

  testWidgets('long words wrap at 360 dp and text 2.0, shut and open', (
    tester,
  ) async {
    await expectFits(
      tester,
      ClaroSelect(
        label: longHindi,
        options: [
          ClaroOption(value: 'a', label: longTelugu),
          ClaroOption(value: 'b', label: longHindi),
        ],
        value: 'a',
        error: longHindi,
        onChanged: picked.add,
      ),
    );
    await tester.tap(find.text(longTelugu));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testAccessible('a select', select());
  testAccessible('a wrong select', select(error: 'Choose a state.'));
  testAccessible('a disabled select', select(reason: _reason));
}
