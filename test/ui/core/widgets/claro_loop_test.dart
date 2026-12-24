import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/widgets/claro_loop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/pump.dart';

void main() {
  double? value;
  Widget loop(ClaroAnimation animation) => ClaroLoop(
    animation: animation,
    builder: (context, turns) => AnimatedBuilder(
      animation: turns,
      builder: (context, child) {
        value = turns.value;
        return const SizedBox.shrink();
      },
    ),
  );

  testWidgets('a new animation takes its own duration', (tester) async {
    const quarter = Duration(milliseconds: 400);

    await pumpInApp(tester, loop(ClaroMotion.spin), animations: true);
    await tester.pump();
    await tester.pump(quarter);
    expect(value, closeTo(400 / ClaroMotion.spin.milliseconds, 0.01));

    await pumpInApp(tester, loop(ClaroMotion.pulse), animations: true);
    final start = value!;
    await tester.pump();
    await tester.pump(quarter);
    expect(
      (value! - start) % 1,
      closeTo(400 / ClaroMotion.pulse.milliseconds, 0.01),
    );
  });

  testWidgets('refuses an animation that does not repeat', (tester) async {
    await pumpInApp(tester, loop(ClaroMotion.fadeIn));

    expect(tester.takeException(), isAssertionError);
  });
}
