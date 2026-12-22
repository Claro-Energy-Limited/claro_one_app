import 'package:claroone/config/environment.dart';
import 'package:claroone/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// What every entry point (`main_dev.dart`, `main_uat.dart`, `main_prod.dart`)
/// runs: the app starts on the start screen, set to the environment it was
/// given.
void main() {
  for (final environment in Environment.values) {
    testWidgets('bootstrap starts the app against ${environment.name}', (
      tester,
    ) async {
      bootstrap(environment);
      await tester.pumpAndSettle();

      expect(find.byType(ClaroOneApp), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ClaroOneApp)),
      );
      expect(container.read(environmentProvider), environment);
    });
  }
}
