import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_steps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _names = ['Name', 'Place', 'Uses'];

void main() {
  final back = <int>[];
  setUp(back.clear);

  Widget steps({int current = 0, bool goesBack = true}) => ClaroSteps(
    label: 'Steps',
    names: _names,
    current: current,
    onBackTo: goesBack ? back.add : null,
  );

  for (var current = 0; current < _names.length; current += 1) {
    testWidgets('at step ${current + 1}: its name shows; done ones have a tick '
        'and go back, later ones do not', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, steps(current: current));

      expect(find.text(_names[current]), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNWidgets(current));
      expect(find.bySemanticsLabel('Steps'), findsOneWidget);
      for (var i = 0; i < _names.length; i += 1) {
        final done = i < current;
        final node = tester.getSemantics(find.bySemanticsLabel(_names[i]));
        expect(
          node,
          isSemantics(
            label: _names[i],
            value: 'Step ${i + 1} of 3${done ? ', Done' : ''}',
            isSelected: i == current,
            isButton: done,
            hasTapAction: done,
          ),
        );
        if (done) {
          expect(node.rect.width, greaterThanOrEqualTo(Space.tapTarget));
          expect(node.rect.height, greaterThanOrEqualTo(Space.tapTarget));
        }
      }
      for (var i = current + 1; i < _names.length; i += 1) {
        await tester.tap(find.text('${i + 1}'), warnIfMissed: false);
      }
      expect(back, isEmpty);
      if (current > 0) {
        await tester.tap(find.byIcon(Icons.check).first);
        expect(back, [0]);
      }
      handle.dispose();
    });
  }

  testWidgets('without a way back, nothing is tappable', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, steps(current: 2, goesBack: false));

    expect(find.byType(InkWell), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Name')),
      isSemantics(value: 'Step 1 of 3, Done', hasTapAction: false),
    );
    handle.dispose();
  });

  test('refuses one or seven steps, a blank name and a step outside them', () {
    for (final (names, current) in [
      (['a'], 0),
      (List.filled(7, 'a'), 0),
      (['a', ' '], 0),
      (['a', 'b'], 2),
    ]) {
      expect(
        () => ClaroSteps(label: 'x', names: names, current: current),
        throwsAssertionError,
      );
    }
  });

  testWidgets('six long steps fit at 360 dp and text 2.0', (tester) async {
    await expectFits(
      tester,
      Padding(
        padding: const EdgeInsets.all(Space.x4),
        child: ClaroSteps(
          label: 'x',
          names: List.filled(6, longTelugu),
          current: 5,
          onBackTo: back.add,
        ),
      ),
    );
    expect(tester.getSize(find.text(longTelugu)).width, lessThanOrEqualTo(328));
  });

  testAccessible('steps at the first', steps());
  testAccessible('steps in the middle', steps(current: 1));
  testAccessible('read-only steps', steps(current: 2, goesBack: false));
}
