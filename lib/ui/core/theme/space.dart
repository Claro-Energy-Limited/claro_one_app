import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';

/// The gaps and paddings a screen may use: steps of the token grid. A screen
/// writes `Space.x2`, never a number (tool/check.dart literals).
abstract final class Space {
  static const double x1 = ClaroSpacing.base;
  static const double x2 = ClaroSpacing.base * 2;
  static const double x3 = ClaroSpacing.base * 3;
  static const double x4 = ClaroSpacing.base * 4;
  static const double x6 = ClaroSpacing.base * 6;
  static const double x8 = ClaroSpacing.base * 8;

  /// The smallest tap target on both platforms (AGENTS.md section 6): Android's
  /// 48 dp, which also covers Apple's 44 pt. A fixed floor, not a step of the
  /// grid, so a change to the web's spacing never moves it.
  static const double tapTarget = 48;
}
