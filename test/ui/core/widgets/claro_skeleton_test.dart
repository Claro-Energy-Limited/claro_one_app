import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

const _skeleton = ClaroSkeleton(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClaroSkeletonBlock(width: 200, height: Space.x6),
      ClaroSkeletonBlock(),
      Text('hidden'),
    ],
  ),
);

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(ClaroSkeleton),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('draws its blocks and is read once, as Loading', (tester) async {
    useSmallPhone(tester);
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, _skeleton);

    final blocks = find.byType(ClaroSkeletonBlock);
    expect(tester.getSize(blocks.first), const Size(200, Space.x6));
    expect(tester.getSize(blocks.last), const Size(360, Space.x8));
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.bySemanticsLabel('hidden'), findsNothing);
    handle.dispose();
  });

  testWidgets('pulses, and rests when animations are off', (tester) async {
    await pumpInApp(tester, _skeleton, animations: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(_opacity(tester), closeTo(0.5, 0.01));

    await pumpInApp(tester, _skeleton);
    expect(_opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testAccessible('the skeleton', _skeleton);
}
