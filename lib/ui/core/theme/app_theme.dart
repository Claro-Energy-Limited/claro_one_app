import 'package:material_ui/material_ui.dart';

/// The app's themes, light and dark.
///
/// A placeholder: both are Material's defaults, which is what the app used
/// before this file existed. U2 (crm-v2 spec 20261222-1719) replaces the
/// bodies with the theme built from the contract bundle's tokens, so no
/// colour or size is defined here (docs/conventions.md). The app and the
/// Widgetbook catalogue both read their themes from here, so a screen looks
/// the same in both.
abstract final class AppTheme {
  static ThemeData light() => ThemeData(brightness: Brightness.light);

  static ThemeData dark() => ThemeData(brightness: Brightness.dark);
}
