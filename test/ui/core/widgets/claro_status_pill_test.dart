import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_status_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

Widget _every() => Wrap(
  spacing: Space.x2,
  children: [
    for (final tone in ClaroStatusTone.values)
      ClaroStatusPill(tone: tone, label: tone.name),
  ],
);

void main() {
  testWidgets('every tone says its word', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, _every());

    for (final tone in ClaroStatusTone.values) {
      expect(find.bySemanticsLabel(tone.name), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('a long word wraps at 360 dp and text 2.0', (tester) async {
    useSmallPhone(tester);
    await pumpInApp(
      tester,
      ClaroStatusPill(
        tone: ClaroStatusTone.strong,
        label: 'తెలంగాణ రాష్ట్ర ప్రాజెక్టు ' * 4,
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(ClaroStatusPill));
    expect(size.width, lessThanOrEqualTo(360));
    expect(size.height, greaterThan(Space.x8 * 2));
  });

  testAccessible('the status pills', _every());
}
