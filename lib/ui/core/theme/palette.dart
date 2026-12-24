import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// How strong a spinner's full ring is beside its moving arc, as on the web.
const double spinnerTrackAlpha = 0.3;

/// Every colour of the Claro look, light or dark. Material's `ColorScheme` is
/// built from it; a widget reads what Material has no name for (advice, ai,
/// ground ...) with `Theme.of(context).extension<ClaroPalette>()!`.
@immutable
class ClaroPalette extends ThemeExtension<ClaroPalette> {
  const new({
    required this.canvas,
    required this.surface,
    required this.ground,
    required this.subtle,
    required this.raised,
    required this.skeleton,
    required this.hover,
    required this.border,
    required this.borderStrong,
    required this.control,
    required this.fg,
    required this.fgMuted,
    required this.fgSubtle,
    required this.inverse,
    required this.fgInverse,
    required this.accent,
    required this.accentHover,
    required this.accentText,
    required this.onAccent,
    required this.focus,
    required this.danger,
    required this.dangerSubtle,
    required this.advice,
    required this.adviceSubtle,
    required this.ai,
    required this.overlay,
  });

  static const light = ClaroPalette(
    canvas: ClaroColorsLight.canvas,
    surface: ClaroColorsLight.surface,
    ground: ClaroColorsLight.ground,
    subtle: ClaroColorsLight.subtle,
    raised: ClaroColorsLight.raised,
    skeleton: ClaroColorsLight.skeleton,
    hover: ClaroColorsLight.hover,
    border: ClaroColorsLight.border,
    borderStrong: ClaroColorsLight.borderStrong,
    control: ClaroColorsLight.control,
    fg: ClaroColorsLight.fg,
    fgMuted: ClaroColorsLight.fgMuted,
    fgSubtle: ClaroColorsLight.fgSubtle,
    inverse: ClaroColorsLight.inverse,
    fgInverse: ClaroColorsLight.fgInverse,
    accent: ClaroColorsLight.accent,
    accentHover: ClaroColorsLight.accentHover,
    accentText: ClaroColorsLight.accentText,
    onAccent: ClaroColorsLight.onAccent,
    focus: ClaroColorsLight.focus,
    danger: ClaroColorsLight.danger,
    dangerSubtle: ClaroColorsLight.dangerSubtle,
    advice: ClaroColorsLight.advice,
    adviceSubtle: ClaroColorsLight.adviceSubtle,
    ai: ClaroColorsLight.ai,
    overlay: ClaroColorsLight.overlay,
  );

  static const dark = ClaroPalette(
    canvas: ClaroColorsDark.canvas,
    surface: ClaroColorsDark.surface,
    ground: ClaroColorsDark.ground,
    subtle: ClaroColorsDark.subtle,
    raised: ClaroColorsDark.raised,
    skeleton: ClaroColorsDark.skeleton,
    hover: ClaroColorsDark.hover,
    border: ClaroColorsDark.border,
    borderStrong: ClaroColorsDark.borderStrong,
    control: ClaroColorsDark.control,
    fg: ClaroColorsDark.fg,
    fgMuted: ClaroColorsDark.fgMuted,
    fgSubtle: ClaroColorsDark.fgSubtle,
    inverse: ClaroColorsDark.inverse,
    fgInverse: ClaroColorsDark.fgInverse,
    accent: ClaroColorsDark.accent,
    accentHover: ClaroColorsDark.accentHover,
    accentText: ClaroColorsDark.accentText,
    onAccent: ClaroColorsDark.onAccent,
    focus: ClaroColorsDark.focus,
    danger: ClaroColorsDark.danger,
    dangerSubtle: ClaroColorsDark.dangerSubtle,
    advice: ClaroColorsDark.advice,
    adviceSubtle: ClaroColorsDark.adviceSubtle,
    ai: ClaroColorsDark.ai,
    overlay: ClaroColorsDark.overlay,
  );

  final Color canvas;
  final Color surface;
  final Color ground;
  final Color subtle;
  final Color raised;
  final Color skeleton;
  final Color hover;
  final Color border;
  final Color borderStrong;
  final Color control;
  final Color fg;
  final Color fgMuted;
  final Color fgSubtle;
  final Color inverse;
  final Color fgInverse;
  final Color accent;
  final Color accentHover;
  final Color accentText;
  final Color onAccent;
  final Color focus;
  final Color danger;
  final Color dangerSubtle;
  final Color advice;
  final Color adviceSubtle;
  final Color ai;
  final Color overlay;

  /// There are two palettes, both from the tokens; nothing builds a third.
  @override
  ClaroPalette copyWith() => this;

  @override
  ClaroPalette lerp(ClaroPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
