import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/theme/text_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The families that draw what the first one (Geist) has no letters for. An
/// app setting, not a token (crm-v2 ADR 20261222-1640).
const fontFallback = ['Noto Sans Devanagari', 'Noto Sans Telugu'];

/// The app's themes, light and dark, built from the contract bundle's tokens.
/// The app and the Widgetbook catalogue both read them from here, so a screen
/// looks the same in both.
///
/// `fontPackage` is for a package that shows the app's widgets (Widgetbook):
/// there the fonts are registered under this app's package name.
abstract final class AppTheme {
  static ThemeData light({String? fontPackage}) =>
      _theme(Brightness.light, ClaroPalette.light, fontPackage);

  static ThemeData dark({String? fontPackage}) =>
      _theme(Brightness.dark, ClaroPalette.dark, fontPackage);
}

const _control = BorderRadius.all(Radius.circular(ClaroRadius.control));
const _panel = BorderRadius.all(Radius.circular(ClaroRadius.panel));

ColorScheme _scheme(Brightness brightness, ClaroPalette p) => ColorScheme(
  brightness: brightness,
  primary: p.accent,
  onPrimary: p.onAccent,
  primaryContainer: p.accent,
  onPrimaryContainer: p.onAccent,
  secondary: p.inverse,
  onSecondary: p.fgInverse,
  secondaryContainer: p.subtle,
  onSecondaryContainer: p.fg,
  error: p.danger,
  onError: p.fgInverse,
  errorContainer: p.dangerSubtle,
  onErrorContainer: p.danger,
  surface: p.surface,
  onSurface: p.fg,
  onSurfaceVariant: p.fgMuted,
  surfaceContainerLowest: p.surface,
  surfaceContainerLow: p.surface,
  surfaceContainer: p.raised,
  surfaceContainerHigh: p.raised,
  surfaceContainerHighest: p.subtle,
  surfaceTint: p.surface,
  outline: p.control,
  outlineVariant: p.border,
  inverseSurface: p.inverse,
  onInverseSurface: p.fgInverse,
  inversePrimary: p.accent,
  scrim: p.overlay,
);

/// What every button shares: the tap target, the radius and the padding.
ButtonStyle _button({Color? foreground, BorderSide? side}) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(
    Size(Space.tapTarget, Space.tapTarget),
  ),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: Space.x4, vertical: Space.x2),
  ),
  shape: const WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: _control),
  ),
  // Disabled keeps Material's own faded look.
  foregroundColor: foreground == null
      ? null
      : WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? null : foreground,
        ),
  side: side == null ? null : WidgetStatePropertyAll(side),
);

OutlineInputBorder _input(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: _control,
      borderSide: BorderSide(color: color, width: width),
    );

ThemeData _theme(Brightness brightness, ClaroPalette p, String? fontPackage) {
  const panel = RoundedRectangleBorder(borderRadius: _panel);
  return ThemeData(
    brightness: brightness,
    colorScheme: _scheme(brightness, p),
    fontFamily: ClaroFont.sans,
    fontFamilyFallback: fontFallback,
    package: fontPackage,
    textTheme: claroTextTheme,
    extensions: [p],
    scaffoldBackgroundColor: p.ground,
    canvasColor: p.canvas,
    dividerColor: p.border,
    hoverColor: p.hover,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarThemeData(
      backgroundColor: p.surface,
      foregroundColor: p.fg,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: _panel,
        side: BorderSide(color: p.border),
      ),
    ),
    dialogTheme: DialogThemeData(shape: panel, barrierColor: p.overlay),
    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ClaroRadius.panel),
        ),
      ),
      modalBarrierColor: p.overlay,
    ),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: _control),
    ),
    filledButtonTheme: FilledButtonThemeData(style: _button()),
    elevatedButtonTheme: ElevatedButtonThemeData(style: _button()),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button(
        foreground: p.fg,
        side: BorderSide(color: p.borderStrong),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _button(foreground: p.accentText),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: _input(p.control),
      enabledBorder: _input(p.control),
      focusedBorder: _input(p.focus, 2),
      errorBorder: _input(p.danger),
      focusedErrorBorder: _input(p.danger, 2),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error)
              ? p.danger
              : states.contains(WidgetState.focused)
              ? p.accentText
              : p.fgMuted,
        ),
      ),
    ),
  );
}
