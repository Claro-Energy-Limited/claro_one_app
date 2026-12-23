import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:material_ui/material_ui.dart';

TextStyle _style(double size, double lineHeight, FontWeight weight) =>
    TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      // Added space between letters breaks Devanagari and Telugu shaping.
      letterSpacing: 0,
    );

const FontWeight _regular = ClaroText.weightRegular;
const FontWeight _medium = ClaroText.weightMedium;
const FontWeight _semibold = ClaroText.weightSemibold;

/// Material's fifteen text styles, in the token sizes. Family and colour come
/// from the theme.
final claroTextTheme = TextTheme(
  displayLarge: _display,
  displayMedium: _display,
  displaySmall: _headline,
  headlineLarge: _display,
  headlineMedium: _headline,
  headlineSmall: _style(
    ClaroText.titleLg,
    ClaroText.titleLgLineHeight,
    _semibold,
  ),
  titleLarge: _style(ClaroText.title, ClaroText.titleLineHeight, _semibold),
  titleMedium: _style(ClaroText.field, ClaroText.fieldLineHeight, _medium),
  titleSmall: _style(ClaroText.body, ClaroText.bodyLineHeight, _medium),
  // What a person types: 16, so it reads in the sun.
  bodyLarge: _style(ClaroText.field, ClaroText.fieldLineHeight, _regular),
  bodyMedium: _style(ClaroText.body, ClaroText.bodyLineHeight, _regular),
  bodySmall: _style(ClaroText.meta, ClaroText.metaLineHeight, _regular),
  labelLarge: _style(ClaroText.body, ClaroText.bodyLineHeight, _medium),
  labelMedium: _style(ClaroText.dense, ClaroText.denseLineHeight, _medium),
  labelSmall: _style(ClaroText.meta, ClaroText.metaLineHeight, _medium),
);

final TextStyle _display = _style(
  ClaroText.displayLg,
  ClaroText.displayLgLineHeight,
  _semibold,
);

final TextStyle _headline = _style(
  ClaroText.display,
  ClaroText.displayLineHeight,
  _semibold,
);
