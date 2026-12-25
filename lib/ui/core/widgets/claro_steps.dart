import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:material_ui/material_ui.dart';

/// Where the user is in a short guided flow: a numbered circle per step, with
/// the present step's name under them (a phone has no room for them all).
/// Done steps have a tick, the present one is ringed, the rest wait.
///
/// A done step can be tapped to go back to it when [onBackTo] is given; a
/// later one cannot be jumped to. Without it the row only shows where a thing
/// stands.
class ClaroSteps extends StatelessWidget {
  new({
    required this.label,
    required this.names,
    required this.current,
    super.key,
    this.onBackTo,
  }) : assert(label.trim().isNotEmpty, 'The steps have a name.'),
       assert(
         names.length >= 2 && names.length <= 6,
         'A short flow: two to six steps.',
       ),
       assert(names.every((n) => n.trim().isNotEmpty), 'Each step has a name.'),
       assert(
         current >= 0 && current < names.length,
         'current is the position of one of the names, from 0.',
       );

  /// What the steps are of: read by TalkBack, not drawn. Already translated,
  /// like [names].
  final String label;
  final List<String> names;

  /// The present step, from 0.
  final int current;

  /// Called with a done step's position.
  final ValueChanged<int>? onBackTo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.extension<ClaroPalette>()!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x1,
        children: [
          Row(
            children: [
              for (var i = 0; i < names.length; i += 1) ...[
                if (i > 0)
                  Expanded(
                    child: Divider(
                      // Thick enough to see in the sun.
                      thickness: Space.x1 / 2,
                      color: i <= current ? p.inverse : p.borderStrong,
                    ),
                  ),
                _step(context, i),
              ],
            ],
          ),
          ExcludeSemantics(
            child: Text(
              names[current],
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, int i) {
    final theme = Theme.of(context);
    final p = theme.extension<ClaroPalette>()!;
    final words = AppLocalizations.of(context);
    final done = i < current;
    final here = i == current;
    final back = done && onBackTo != null ? () => onBackTo!(i) : null;
    // Grows with the user's text size, to hold the number.
    final size = MediaQuery.textScalerOf(context).scale(Space.x6);
    final circle = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? p.inverse : null,
          border: done
              ? null
              : Border.all(
                  color: here ? p.accent : p.control,
                  width: here ? Space.x1 / 2 : Space.x1 / 4,
                ),
        ),
        child: Center(
          child: done
              ? Icon(Icons.check, size: size - Space.x2, color: p.fgInverse)
              : Text(
                  '${i + 1}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: here ? p.accentText : p.fgMuted,
                  ),
                ),
        ),
      ),
    );
    final target = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: Space.tapTarget,
        minHeight: Space.tapTarget,
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: circle),
    );
    final said = [words.claroStepOf(i + 1, names.length)];
    if (done) said.add(words.claroStepDone);
    return Semantics(
      container: true,
      label: names[i],
      value: said.join(', '),
      selected: here,
      button: back != null,
      onTap: back,
      child: ExcludeSemantics(
        child: back == null
            ? target
            : InkWell(
                onTap: back,
                customBorder: const CircleBorder(),
                child: target,
              ),
      ),
    );
  }
}
