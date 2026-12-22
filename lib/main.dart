import 'package:claroone/config/environment.dart';
import 'package:claroone/routing/router.dart';
import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the app against [environment]. Called only by `main_dev.dart`,
/// `main_uat.dart` and `main_prod.dart`.
void bootstrap(Environment environment) {
  runApp(
    ProviderScope(
      overrides: [environmentProvider.overrideWithValue(environment)],
      child: const ClaroOneApp(),
    ),
  );
}

/// The app: its router, its languages and its theme.
///
/// The theme is Material's default until the Claro tokens arrive in the
/// contract bundle (crm-v2 spec 20261222-1645, task A1): no colour or size is
/// defined in the app itself (docs/conventions.md).
class ClaroOneApp extends ConsumerWidget {
  const new({super.key, this.locale});

  /// Forces a language (tests, and later the person's own choice). Null follows
  /// the phone's language.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      // Built by hand, as the Flutter 3.50 material_ui migration requires: the
      // generated list pulls in deprecated copies that miss non-English
      // languages
      // (https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
