import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:flutter/widgets.dart';

/// How a widget moves: `ClaroMotion.fadeIn.durationFor(context)` and
/// `ClaroMotion.fadeIn.easing`.
extension ClaroAnimationMotion on ClaroAnimation {
  /// Zero when the phone turns animations off. A repeating animation must
  /// then not be started: Flutter cannot repeat a zero duration.
  Duration durationFor(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : Duration(milliseconds: milliseconds);

  Cubic get easing {
    final (x1, y1, x2, y2) = curve;
    return Cubic(x1, y1, x2, y2);
  }
}
