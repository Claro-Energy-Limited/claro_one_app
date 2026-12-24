import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_loop.dart';
import 'package:material_ui/material_ui.dart';

/// A small spinner for a button or an inline wait. TalkBack reads "Loading".
/// For something that loads a whole part of a screen, use `ClaroSkeleton`.
/// It stands still when the phone turns animations off.
class ClaroSpinner extends StatelessWidget {
  const new({super.key, this.color});

  /// The stroke's colour; by default the surrounding icons' colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final stroke =
        color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: AppLocalizations.of(context).claroLoading,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: Space.x4,
          child: ClaroLoop(
            animation: ClaroMotion.spin,
            builder: (context, turns) => RotationTransition(
              turns: turns,
              // A quarter arc on a faint ring, turned by the loop above.
              child: CircularProgressIndicator(
                value: 0.25,
                strokeWidth: Space.x1 / 2,
                color: stroke,
                backgroundColor: stroke.withValues(alpha: spinnerTrackAlpha),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
