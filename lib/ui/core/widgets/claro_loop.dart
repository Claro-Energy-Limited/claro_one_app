import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/motion.dart';
import 'package:flutter/widgets.dart';

/// Runs a repeating [animation] (a spinner, a pulse) for [builder], from 0 to
/// 1 over and over. When the phone turns animations off nothing is started and
/// the value stays 0, so the widget shows its resting picture.
class ClaroLoop extends StatefulWidget {
  const new({required this.animation, required this.builder, super.key});

  /// One whose `repeat` is true.
  final ClaroAnimation animation;
  final Widget Function(BuildContext context, Animation<double> value) builder;

  @override
  State<ClaroLoop> createState() => _ClaroLoopState();
}

class _ClaroLoopState extends State<ClaroLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(ClaroLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animation != oldWidget.animation) {
      _controller.stop();
      _run();
    }
  }

  void _run() {
    assert(widget.animation.repeat, 'ClaroLoop repeats: give one that does.');
    final duration = widget.animation.durationFor(context);
    if (duration == Duration.zero) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller
        ..duration = duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
