import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The delegates the app uses, built by hand as the Flutter 3.50 material_ui
/// migration requires: the generated list pulls in deprecated copies that miss
/// non-English languages
/// (https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
/// The app and the Widgetbook catalogue both read this one list.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// The languages the app speaks (en, hi, mr, te), one list for the app and the
/// catalogue.
const List<Locale> appSupportedLocales = AppLocalizations.supportedLocales;
