import 'package:claroone/ui/core/l10n/app_l10n.dart';
import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:claroone_widgetbook/catalogue.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The catalogue's themes: the app's own (`AppTheme`), so a widget looks here
/// as it does in the app. The app's fonts reach this package under its name.
final themes = <WidgetbookTheme<ThemeData>>[
  WidgetbookTheme(
    name: 'Light',
    data: AppTheme.light(fontPackage: 'claroone'),
  ),
  WidgetbookTheme(
    name: 'Dark',
    data: AppTheme.dark(fontPackage: 'claroone'),
  ),
];

/// The app's real languages (`lib/ui/core/l10n/app_l10n.dart`, the same list
/// `ClaroOneApp` reads; the delegates come from there too).
const List<Locale> locales = appSupportedLocales;

/// Each language in its own name, so a person picks Telugu by reading Telugu.
String languageName(Locale locale) =>
    const {
      'en': 'English',
      'hi': 'हिन्दी',
      'te': 'తెలుగు',
      'mr': 'मराठी',
    }[locale.languageCode] ??
    locale.toLanguageTag();

/// [LocalizationAddon] lists languages by code and offers no label option, so
/// this one only changes the label.
class NamedLocalizationAddon extends LocalizationAddon {
  new()
    : super(
        locales: locales,
        localizationsDelegates: appLocalizationsDelegates,
      );

  @override
  List<Field> get fields => [
    ObjectDropdownField<Locale>(
      name: 'name',
      values: locales,
      initialValue: locales.first,
      labelBuilder: languageName,
    ),
  ];
}

/// The text scales a field user may have: normal, and the largest the app
/// must still lay out (spec 20261222-1719 section 5.8).
const textScales = [1.0, 2.0];

/// The phone widths the app is checked at, in logical pixels: a small phone,
/// the common phone, and a large phone or small tablet.
const viewports = [
  ViewportData(
    name: '360 px',
    width: 360,
    height: 800,
    pixelRatio: 3,
    platform: TargetPlatform.android,
  ),
  ViewportData(
    name: '411 px',
    width: 411,
    height: 891,
    pixelRatio: 2.625,
    platform: TargetPlatform.android,
  ),
  ViewportData(
    name: '600 px',
    width: 600,
    height: 960,
    pixelRatio: 2,
    platform: TargetPlatform.android,
  ),
];

/// The four add-ons (spec 20261222-1719 section 5.8). The viewport comes
/// first because Widgetbook applies add-ons in order. [onUseCaseContext], used
/// by tests, adds a last add-on that reports the use-case's own context.
List<WidgetbookAddon> buildAddons({
  void Function(BuildContext context)? onUseCaseContext,
}) => [
  ViewportAddon(viewports),
  // The generic add-on, not `MaterialThemeAddon`: that one takes Flutter's
  // old `ThemeData`, and the app uses the one from `material_ui`.
  ThemeAddon<ThemeData>(
    themes: themes,
    themeBuilder: (context, theme, child) => Theme(
      data: theme,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: DefaultTextStyle(
          style: theme.textTheme.bodyMedium!,
          child: child,
        ),
      ),
    ),
  ),
  NamedLocalizationAddon(),
  // min 1, max 2, one division: the slider has exactly two stops, 1.0 and 2.0.
  TextScaleAddon(min: textScales.first, max: textScales.last, divisions: 1),
  if (onUseCaseContext != null)
    BuilderAddon(
      name: 'Use-case context',
      builder: (context, child) => Builder(
        builder: (inner) {
          onUseCaseContext(inner);
          return child;
        },
      ),
    ),
];

/// Wraps every use-case in `material_ui`'s `MaterialApp`, as the app does, so
/// `ScaffoldMessenger`, `Navigator` and the theme are the ones the app's
/// widgets read. Widgetbook's default builder uses Flutter's old `MaterialApp`,
/// so this must be passed to `Widgetbook.material` as `appBuilder`.
Widget appBuilder(BuildContext context, Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Material(child: child),
  );
}

/// The Claro One component catalogue: every screen and shared widget, in
/// every use-case, theme, language, text scale and phone width.
class WidgetbookApp extends StatelessWidget {
  const new({super.key, this.onUseCaseContext});

  /// For tests: called with the context inside every add-on.
  final void Function(BuildContext context)? onUseCaseContext;

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: directories,
      appBuilder: appBuilder,
      addons: buildAddons(onUseCaseContext: onUseCaseContext),
    );
  }
}
