import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_input.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _error = 'Enter at least 2 characters.';

void main() {
  testWidgets('empty: shows its label and hint, and takes typing', (
    tester,
  ) async {
    final typed = <String>[];
    await pumpInApp(
      tester,
      ClaroInput(label: 'Village', hint: 'Its name', onChanged: typed.add),
    );
    expect(find.text('Village'), findsOneWidget);
    expect(find.text('Its name'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Rampur');

    expect(typed, ['Rampur']);
    expect(
      tester.getSize(find.byType(TextField)).height,
      greaterThanOrEqualTo(Space.tapTarget),
    );
  });

  testWidgets('shows a value, from the start or from a controller', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ClaroInput(label: 'Village', initialValue: 'Rampur'),
    );
    expect(find.text('Rampur'), findsOneWidget);

    final controller = TextEditingController(text: 'Sitapur');
    addTearDown(controller.dispose);
    await pumpInApp(
      tester,
      ClaroInput(
        key: const Key('controlled'),
        label: 'Village',
        controller: controller,
      ),
    );
    expect(find.text('Sitapur'), findsOneWidget);
  });

  test('refuses both a controller and a first value', () {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    expect(
      () => ClaroInput(
        label: 'Village',
        controller: controller,
        initialValue: 'x',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('TalkBack reads the label and, once, the error', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const ClaroInput(label: 'Village', initialValue: 'x', error: _error),
    );

    expect(find.text(_error), findsOneWidget);
    final node = tester.getSemantics(find.byType(ClaroInput));
    expect(
      node,
      isSemantics(
        isTextField: true,
        label: 'Village\n$_error',
        value: 'x',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    // Once in everything TalkBack is given.
    final data = node.getSemanticsData();
    final read = '${data.label} ${data.value} ${data.hint}';
    expect(_error.allMatches(read), hasLength(1));
    handle.dispose();
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('disabled: a subtle fill, readable text and an edge, $mode', (
      tester,
    ) async {
      await pumpInApp(
        tester,
        const ClaroInput(
          label: 'Village',
          initialValue: 'Rampur',
          enabled: false,
        ),
        dark: dark,
      );
      final context = tester.element(find.byType(ClaroInput));
      final theme = Theme.of(context);
      final palette = theme.extension<ClaroPalette>()!;
      final decoration = theme.inputDecorationTheme;
      final fill = WidgetStateProperty.resolveAs<Color>(decoration.fillColor!, {
        WidgetState.disabled,
      });
      final edge = decoration.disabledBorder! as OutlineInputBorder;

      expect(fill, palette.subtle);
      expect(edge.borderSide.color, palette.control);
      expectReadable(
        tester.widget<EditableText>(find.byType(EditableText)).style.color!,
        fill,
        what: 'disabled value',
      );
      expectReadable(
        tester
            .widget<RichText>(
              find.descendant(
                of: find.text('Village'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!,
        theme.scaffoldBackgroundColor,
        what: 'label',
      );
    });
  }

  testWidgets('disabled: read as disabled, and takes no typing', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final typed = <String>[];
    await pumpInApp(
      tester,
      ClaroInput(label: 'Village', enabled: false, onChanged: typed.add),
    );
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();

    expect(tester.testTextInput.isVisible, isFalse);
    expect(typed, isEmpty);
    expect(
      tester.getSemantics(find.byType(ClaroInput)),
      isSemantics(isTextField: true, hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('long Telugu words fit at 360 dp and text 2.0', (tester) async {
    useSmallPhone(tester);
    final long = 'తెలంగాణ రాష్ట్ర ప్రాజెక్టు ' * 4;
    await pumpInApp(
      tester,
      ClaroInput(label: long, initialValue: long, error: long),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ClaroInput)).width, 360);
  });

  testAccessible('an empty input', const ClaroInput(label: 'Village'));
  testAccessible(
    'a wrong input',
    const ClaroInput(label: 'Village', initialValue: 'x', error: _error),
  );
  testAccessible(
    'a disabled input',
    const ClaroInput(label: 'Village', enabled: false),
  );
}
