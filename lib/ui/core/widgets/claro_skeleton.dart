import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/motion.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_loop.dart';
import 'package:material_ui/material_ui.dart';

/// What shows while a part of a screen loads: [child] lays out
/// `ClaroSkeletonBlock`s in the shape of what is coming. The blocks pulse
/// together (not when the phone turns animations off), and TalkBack reads
/// "Loading" once for the lot. Never put real content inside: it is hidden
/// from TalkBack.
class ClaroSkeleton extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  static final Animatable<double> _pulse = TweenSequence([
    for (final (begin, end) in [(1.0, 0.5), (0.5, 1.0)])
      TweenSequenceItem(
        tween: Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: ClaroMotion.pulse.easing)),
        weight: 1,
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).claroLoading,
      child: ExcludeSemantics(
        child: ClaroLoop(
          animation: ClaroMotion.pulse,
          builder: (context, value) =>
              FadeTransition(opacity: _pulse.animate(value), child: child),
        ),
      ),
    );
  }
}

/// One grey box inside a `ClaroSkeleton`, standing for a line, a title or a
/// row.
class ClaroSkeletonBlock extends StatelessWidget {
  const new({super.key, this.width, this.height = Space.x8});

  /// Null fills the width there is; inside a `Row`, give one.
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).extension<ClaroPalette>()!.skeleton,
          borderRadius: const BorderRadius.all(
            Radius.circular(ClaroRadius.control),
          ),
        ),
      ),
    );
  }
}
