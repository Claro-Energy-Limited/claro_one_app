import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart'
    show ClaroDisabledReason;
import 'package:claroone/ui/core/widgets/claro_choice_row.dart';
import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:material_ui/material_ui.dart';

/// One on or off that takes effect at once. The whole row is the target. For a
/// yes or no that is saved with a form, use `ClaroCheckbox`.
///
/// - **Saving:** set [busy] as soon as the change starts. It keeps its place,
///   shows a spinner, ignores taps and tells TalkBack to wait.
/// - **Not usable:** give [disabledReason]; there is no other way to disable
///   it.
class ClaroSwitch extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.hint,
    this.busy = false,
    this.disabledReason,
  });

  /// What it switches, already translated, like [hint].
  final String label;
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool> onChanged;

  /// A second line: what it means, or why the last change was refused.
  final String? hint;
  final bool busy;
  final ClaroDisabledReason? disabledReason;

  @override
  Widget build(BuildContext context) {
    final enabled = disabledReason == null;
    return ClaroChoiceRow(
      label: label,
      hint: hint,
      toggled: value,
      busy: busy,
      disabledReason: disabledReason,
      onTap: enabled && !busy ? () => onChanged(!value) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x2,
        children: [
          // The spinner's room is always kept, so the label never rewraps.
          SizedBox.square(
            dimension: Space.x4,
            child: busy ? const ClaroSpinner() : null,
          ),
          Switch(value: value, onChanged: enabled ? (_) {} : null),
        ],
      ),
    );
  }
}
