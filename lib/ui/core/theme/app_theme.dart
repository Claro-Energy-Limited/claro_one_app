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

/// What every button shares (tap target, radius, padding) and its colours in
/// every state: the one home for how a button looks. Disabled, it turns grey
/// but stays readable in the sun (Material's faded text is under 4.5 to 1); a
/// [ghost] one stays without a box.
ButtonStyle _button(
  ClaroPalette p, {
  required Color background,
  required Color foreground,
  Color edge = Colors.transparent,
  bool ghost = false,
}) {
  WidgetStateProperty<T> whenDisabled<T>(T disabled, T otherwise) =>
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabled : otherwise,
      );
  return ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(Space.tapTarget, Space.tapTarget),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: Space.x4, vertical: Space.x2),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: _control),
    ),
    // The skeleton grey: the lightest one that still differs from the screen.
    backgroundColor: whenDisabled(
      ghost ? Colors.transparent : p.skeleton,
      background,
    ),
    foregroundColor: whenDisabled(p.fgMuted, foreground),
    side: whenDisabled(
      BorderSide(color: ghost ? Colors.transparent : p.borderStrong),
      BorderSide(color: edge),
    ),
  );
}

/// The button for what removes or closes something. Material has no button
/// theme for it, so a widget asks here.
ButtonStyle destructiveButtonStyle(ClaroPalette p) =>
    _button(p, background: p.surface, foreground: p.danger, edge: p.danger);

/// A checkbox: the web's inverse box with a tick when ticked, an edge when not.
CheckboxThemeData _checkbox(ClaroPalette p) => CheckboxThemeData(
  fillColor: WidgetStateProperty.resolveWith((states) {
    final disabled = states.contains(WidgetState.disabled);
    if (states.contains(WidgetState.selected)) {
      return disabled ? p.fgMuted : p.inverse;
    }
    return disabled ? p.subtle : p.surface;
  }),
  checkColor: WidgetStatePropertyAll(p.fgInverse),
  side: WidgetStateBorderSide.resolveWith(
    (states) => BorderSide(
      width: 2,
      color: states.contains(WidgetState.selected)
          ? Colors.transparent
          : p.control,
    ),
  ),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ClaroRadius.control / 2)),
  ),
);

/// A radio: an edge, filled with the text's colour when chosen.
RadioThemeData _radio(ClaroPalette p) => RadioThemeData(
  fillColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? p.fg : p.control,
  ),
);

/// A switch: red when on. Off, its track and thumb keep an edge that shows in
/// the sun. Disabled, it turns grey.
SwitchThemeData _switch(ClaroPalette p) {
  WidgetStateProperty<Color> colour({
    required Color on,
    required Color off,
    required Color disabledOn,
    required Color disabledOff,
  }) => WidgetStateProperty.resolveWith((states) {
    final selected = states.contains(WidgetState.selected);
    if (states.contains(WidgetState.disabled)) {
      return selected ? disabledOn : disabledOff;
    }
    return selected ? on : off;
  });
  return SwitchThemeData(
    trackColor: colour(
      on: p.accent,
      off: p.surface,
      disabledOn: p.fgMuted,
      disabledOff: p.subtle,
    ),
    thumbColor: colour(
      on: p.onAccent,
      off: p.control,
      disabledOn: p.surface,
      disabledOff: p.borderStrong,
    ),
    trackOutlineColor: colour(
      on: Colors.transparent,
      off: p.control,
      disabledOn: Colors.transparent,
      disabledOff: p.borderStrong,
    ),
  );
}

/// A segmented control: the choice is filled with the inverse colour, which
/// reads in the sun where a raised white on grey does not.
SegmentedButtonThemeData _segmented(ClaroPalette p) => SegmentedButtonThemeData(
  style: ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? p.inverse : p.surface,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? p.fgInverse : p.fg,
    ),
    side: WidgetStatePropertyAll(BorderSide(color: p.control)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: _control),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: Space.x2, vertical: Space.x3),
    ),
  ),
);

OutlineInputBorder _input(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: _control,
      borderSide: BorderSide(color: color, width: width),
    );

ThemeData _theme(Brightness brightness, ClaroPalette p, String? fontPackage) {
  const panel = RoundedRectangleBorder(borderRadius: _panel);
  final primary = _button(p, background: p.accent, foreground: p.onAccent);
  final secondary = _button(
    p,
    background: p.surface,
    foreground: p.fg,
    edge: p.borderStrong,
  );
  final ghost = _button(
    p,
    background: Colors.transparent,
    foreground: p.fg,
    ghost: true,
  );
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
    checkboxTheme: _checkbox(p),
    radioTheme: _radio(p),
    switchTheme: _switch(p),
    segmentedButtonTheme: _segmented(p),
    filledButtonTheme: FilledButtonThemeData(style: primary),
    elevatedButtonTheme: ElevatedButtonThemeData(style: secondary),
    outlinedButtonTheme: OutlinedButtonThemeData(style: secondary),
    textButtonTheme: TextButtonThemeData(style: ghost),
    // As the web's field: the surface's fill, subtle when disabled, and the
    // control edge in both, which is all that shows where an empty field is.
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? p.subtle : p.surface,
      ),
      disabledBorder: _input(p.control),
      hintStyle: TextStyle(color: p.fgSubtle),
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
