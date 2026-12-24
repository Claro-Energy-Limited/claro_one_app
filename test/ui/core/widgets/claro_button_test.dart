import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _reason = 'Fix the two items marked Not OK first.';

/// The colour [text] is drawn in.
Color _textColour(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

/// The colour of the button's box.
Color _fill(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            matching: find.byType(Material),
          )
          .first,
    )
    .color!;

void main() {
  var taps = 0;
  setUp(() => taps = 0);

  Widget button({
    String label = 'Save',
    ClaroButtonVariant variant = ClaroButtonVariant.primary,
    bool loading = false,
    String? reason,
  }) => ClaroButton(
    label: label,
    variant: variant,
    loading: loading,
    disabledReason: reason == null
        ? null
        : ClaroDisabledReason.shownHere(reason),
    onPressed: () => taps += 1,
  );

  for (final variant in ClaroButtonVariant.values) {
    testWidgets('${variant.name} shows its label and takes a tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, button(variant: variant));
      await tester.tap(find.text('Save'));

      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(ClaroButton)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSize(find.byType(ClaroButton)).height,
        greaterThanOrEqualTo(Space.tapTarget),
      );
      handle.dispose();
    });

    testAccessible('${variant.name} button', button(variant: variant));
    testAccessible(
      'running ${variant.name} button',
      button(variant: variant, loading: true),
    );
    testAccessible(
      'disabled ${variant.name} button',
      button(variant: variant, reason: _reason),
    );
  }

  testWidgets('running: ignores taps, keeps its size, says to wait', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, button());
    final size = tester.getSize(find.byType(FilledButton));

    await pumpInApp(tester, button(loading: true));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.tap(find.text('Save'), warnIfMissed: false);

    expect(taps, 0);
    expect(tester.getSize(find.byType(FilledButton)), size);
    final spinner = tester.getRect(find.byType(ClaroSpinner));
    expect(spinner.right, lessThan(tester.getRect(find.text('Save')).left));
    expect(
      spinner.left,
      greaterThanOrEqualTo(tester.getRect(find.byType(FilledButton)).left),
    );
    expect(
      tester.getSemantics(find.byType(ClaroButton)),
      isSemantics(
        label: 'Save',
        value: 'Please wait',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        isLiveRegion: true,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('disabled: shows why and reads it with the button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, button(reason: _reason));
    await tester.tap(find.text('Save'), warnIfMissed: false);

    expect(taps, 0);
    expect(find.text(_reason), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClaroButton)),
      isSemantics(
        label: 'Save',
        hint: _reason,
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('disabled by what the screen says: read, not drawn twice', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      ClaroButton(
        label: 'Save',
        disabledReason: ClaroDisabledReason.saidElsewhere(_reason),
        onPressed: () => taps += 1,
      ),
    );
    await tester.tap(find.text('Save'), warnIfMissed: false);

    expect(taps, 0);
    expect(find.text(_reason), findsNothing);
    expect(
      tester.getSemantics(find.byType(ClaroButton)),
      isSemantics(label: 'Save', hint: _reason, isEnabled: false),
    );
    handle.dispose();
  });

  test('an empty or blank reason is refused', () {
    for (final blank in ['', '   ', '\n']) {
      expect(() => ClaroDisabledReason.shownHere(blank), throwsAssertionError);
      expect(
        () => ClaroDisabledReason.saidElsewhere(blank),
        throwsAssertionError,
      );
    }
  });

  testWidgets('says it needs AppTheme under another theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClaroButton(label: 'Save', onPressed: () {}),
        ),
      ),
    );

    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (e) => e.message,
        'message',
        contains('ClaroButton needs AppTheme'),
      ),
    );
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('disabled text and its reason are readable, $mode', (
      tester,
    ) async {
      for (final variant in ClaroButtonVariant.values) {
        await pumpInApp(
          tester,
          button(variant: variant, reason: _reason),
          dark: dark,
        );
        await tester.pumpAndSettle();
        final screen = Theme.of(tester.element(find.byType(ClaroButton)))
            .scaffoldBackgroundColor;
        final fill = _fill(tester);
        final ghost = variant == ClaroButtonVariant.ghost;

        // A ghost stays without a box; the others differ from the screen.
        expect(fill.a, ghost ? 0 : 1, reason: variant.name);
        if (!ghost) expect(fill, isNot(screen), reason: variant.name);
        expectReadable(
          _textColour(tester, 'Save'),
          ghost ? screen : fill,
          what: '${variant.name} label',
        );
        expectReadable(
          _textColour(tester, _reason),
          screen,
          what: '${variant.name} reason',
        );
      }
    });

    testWidgets('a running button keeps its colours, $mode', (tester) async {
      for (final variant in ClaroButtonVariant.values) {
        await pumpInApp(tester, button(variant: variant), dark: dark);
        await tester.pumpAndSettle();
        final before = (_fill(tester), _textColour(tester, 'Save'));

        await pumpInApp(
          tester,
          button(variant: variant, loading: true),
          dark: dark,
        );
        await tester.pumpAndSettle();

        expect(
          (_fill(tester), _textColour(tester, 'Save')),
          before,
          reason: variant.name,
        );
      }
    });
  }

  testWidgets('fills a bar that stretches it, disabled or not', (tester) async {
    useSmallPhone(tester);
    for (final reason in [null, _reason]) {
      await pumpInApp(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [button(reason: reason)],
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).width, 360);
    }
  });

  testWidgets('a long Telugu label wraps at 360 dp and text 2.0', (
    tester,
  ) async {
    useSmallPhone(tester);
    final long = 'తెలంగాణ రాష్ట్ర ప్రాజెక్టు ' * 4;
    for (final (loading, reason) in [(true, null), (false, long)]) {
      await pumpInApp(
        tester,
        SingleChildScrollView(
          child: button(label: long, loading: loading, reason: reason),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThan(Space.tapTarget * 2),
      );
    }
  });
}
