import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:material_ui/material_ui.dart';

/// What a status means, as on the web: [strong] in force (open); [outline]
/// not yet (draft); [muted] over (closed); [danger] failed or not OK;
/// [advice] worth a look.
enum ClaroStatusTone { strong, outline, muted, danger, advice }

/// A status tag: a colour for the meaning and always the word, so colour is
/// never the only signal. It is not a button.
class ClaroStatusPill extends StatelessWidget {
  const new({required this.tone, required this.label, super.key});

  final ClaroStatusTone tone;

  /// v2's word for the status, already translated. A long one wraps.
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.extension<ClaroPalette>()!;
    final (background, foreground, border) = switch (tone) {
      ClaroStatusTone.strong => (p.inverse, p.fgInverse, null),
      ClaroStatusTone.outline => (null, p.fg, p.borderStrong),
      ClaroStatusTone.muted => (p.subtle, p.fg, null),
      ClaroStatusTone.danger => (p.dangerSubtle, p.danger, null),
      ClaroStatusTone.advice => (p.adviceSubtle, p.advice, null),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border ?? Colors.transparent),
        borderRadius: const BorderRadius.all(Radius.circular(ClaroRadius.pill)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x2,
          vertical: Space.x1,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
