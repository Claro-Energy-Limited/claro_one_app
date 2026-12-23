import 'package:claroone/config/environment.dart';
import 'package:claroone/routing/router.dart';
import 'package:claroone/ui/core/l10n/app_l10n.dart';
import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/app_theme.dart';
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
/// The theme comes from [AppTheme], built from the contract bundle's tokens: no
/// colour or size is defined in the app itself (docs/conventions.md). Light or
/// dark follows the phone's own setting (the owner, 2026-12-23).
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
      theme: AppTheme.light(),
      // No themeMode: its default, ThemeMode.system, follows the phone.
      darkTheme: AppTheme.dark(),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
    );
  }
}
