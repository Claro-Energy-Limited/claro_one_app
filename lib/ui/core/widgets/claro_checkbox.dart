import 'package:claroone/ui/core/widgets/claro_button.dart'
    show ClaroDisabledReason;
import 'package:claroone/ui/core/widgets/claro_choice_row.dart';
import 'package:material_ui/material_ui.dart';

/// One yes or no that is saved with the rest of a form. The whole row is the
/// target. For something that takes effect at once, use `ClaroSwitch`.
///
/// Give [disabledReason] when it cannot be changed; there is no other way to
/// disable it.
class ClaroCheckbox extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.hint,
    this.disabledReason,
  });

  /// Already translated, like [hint].
  final String label;
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool> onChanged;

  /// A second line that says what ticking means.
  final String? hint;
  final ClaroDisabledReason? disabledReason;

  @override
  Widget build(BuildContext context) {
    final enabled = disabledReason == null;
    return ClaroChoiceRow(
      label: label,
      hint: hint,
      checked: value,
      disabledReason: disabledReason,
      onTap: enabled ? () => onChanged(!value) : null,
      leading: Checkbox(value: value, onChanged: enabled ? (_) {} : null),
    );
  }
}
