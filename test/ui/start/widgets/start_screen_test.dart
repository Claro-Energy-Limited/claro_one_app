import 'package:claroone/config/environment.dart';
import 'package:claroone/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The start screen, in every language the field reads (R24): the words come
/// from the ARB files, never from code.
void main() {
  const expected = <String, String>{
    'en': 'Sign-in is coming soon.',
    'hi': 'साइन-इन जल्द आ रहा है।',
    'te': 'సైన్-ఇన్ త్వరలో వస్తుంది.',
    'mr': 'साइन-इन लवकरच येत आहे.',
  };

  for (final MapEntry(key: language, value: words) in expected.entries) {
    testWidgets('shows the start screen in $language', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [environmentProvider.overrideWithValue(Environment.dev)],
          child: ClaroOneApp(locale: Locale(language)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Claro One'), findsOneWidget);
      expect(find.text(words), findsOneWidget);
    });
  }

  testWidgets('meets the Android and iOS tap-target and label guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [environmentProvider.overrideWithValue(Environment.dev)],
        child: const ClaroOneApp(locale: Locale('en')),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
