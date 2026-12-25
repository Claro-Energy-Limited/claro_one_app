import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart'
    show ClaroDisabledReason;
import 'package:material_ui/material_ui.dart';

/// The row behind `ClaroCheckbox`, `ClaroRadioGroup`, `ClaroSelect`'s list and
/// `ClaroSwitch`: a label (with a [hint]) and a Material control, the whole row
/// one target of 48 dp or more and one thing for TalkBack. A screen uses those
/// widgets, not this.
///
/// The control only shows the state: taps and focus are the row's. It takes
/// the whole width, so its parent must give it one.
class ClaroChoiceRow extends StatelessWidget {
  new({
    required this.label,
    required this.onTap,
    super.key,
    this.hint,
    this.leading,
    this.trailing,
    this.checked,
    this.toggled,
    this.inGroup = false,
    this.busy = false,
    this.disabledReason,
  }) : assert(label.trim().isNotEmpty, 'A control has words.'),
       assert(hint == null || hint.trim().isNotEmpty, 'A hint has words.');

  final String label;

  /// Null when the row cannot be used.
  final VoidCallback? onTap;
  final String? hint;

  /// The control before the label (checkbox, radio) or after it (switch).
  final Widget? leading;
  final Widget? trailing;

  /// A checkbox or radio's state.
  final bool? checked;

  /// A switch's state.
  final bool? toggled;

  /// One of a set where choosing one drops the others.
  final bool inGroup;

  /// A change is being saved: TalkBack is told to wait.
  final bool busy;

  /// Why the row cannot be used; drawn under it when it says so.
  final ClaroDisabledReason? disabledReason;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final enabled = onTap != null;
    final reason = disabledReason;
    final help = theme.textTheme.bodyMedium?.copyWith(color: muted);
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        toggled: toggled,
        enabled: enabled,
        inMutuallyExclusiveGroup: inGroup ? true : null,
        value: busy ? AppLocalizations.of(context).claroBusy : null,
        liveRegion: busy,
        hint: reason?.text,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: const BorderRadius.all(
                Radius.circular(ClaroRadius.control),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Space.tapTarget),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.x2,
                  children: [
                    // Narrower than Material's 48: the row is the target, and
                    // the control lines up with the words above the group.
                    if (leading != null)
                      SizedBox(
                        width: Space.x6,
                        height: Space.tapTarget,
                        child: _shown(leading!),
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.x3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              label,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: enabled || busy ? null : muted,
                              ),
                            ),
                            if (hint != null) Text(hint!, style: help),
                          ],
                        ),
                      ),
                    ),
                    if (trailing != null) _shown(trailing!),
                  ],
                ),
              ),
            ),
            if (reason != null && reason.isShown)
              ExcludeSemantics(child: Text(reason.text, style: help)),
          ],
        ),
      ),
    );
  }

  /// A control as a picture: the row takes its taps and speaks for it.
  static Widget _shown(Widget control) => ExcludeSemantics(
    child: ExcludeFocus(child: IgnorePointer(child: control)),
  );
}
