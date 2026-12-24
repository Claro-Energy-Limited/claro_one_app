import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/pump.dart';

void main() {
  testWidgets('is read as Loading, in the phone language', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, const ClaroSpinner());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);

    await pumpInApp(tester, const ClaroSpinner(), language: 'te');
    expect(find.bySemanticsLabel('లోడ్ అవుతోంది'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('spins, and stands still when animations are off', (
    tester,
  ) async {
    await pumpInApp(tester, const ClaroSpinner(), animations: true);
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.hasRunningAnimations, isTrue);

    // The phone turns animations off while it spins.
    await pumpInApp(tester, const ClaroSpinner());
    expect(tester.hasRunningAnimations, isFalse);
  });

  testAccessible('the spinner', const ClaroSpinner());
}
