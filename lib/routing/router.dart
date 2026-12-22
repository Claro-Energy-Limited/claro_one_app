import 'package:claroone/routing/routes.dart';
import 'package:claroone/ui/start/widgets/start_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The app's router (go_router, published by the Flutter team). One instance
/// for the app's life.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.start,
    routes: [
      GoRoute(path: Routes.start, builder: (_, _) => const StartScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
