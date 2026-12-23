import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The duration a widget gets for [ClaroMotion.fadeIn].
Future<Duration> fadeIn(
  WidgetTester tester, {
  required bool disableAnimations,
}) async {
  late Duration duration;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Builder(
        builder: (context) {
          duration = ClaroMotion.fadeIn.durationFor(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return duration;
}

void main() {
  testWidgets('a motion lasts what its token says', (tester) async {
    expect(
      await fadeIn(tester, disableAnimations: false),
      Duration(milliseconds: ClaroMotion.fadeIn.milliseconds),
    );
  });

  testWidgets('it is zero when the phone turns animations off', (tester) async {
    expect(await fadeIn(tester, disableAnimations: true), Duration.zero);
  });

  test("the curve is the token's", () {
    final (x1, y1, x2, y2) = ClaroEase.enter;

    final curve = ClaroMotion.fadeIn.easing;

    expect([curve.a, curve.b, curve.c, curve.d], [x1, y1, x2, y2]);
  });
}
