import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_choice_row.dart';
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:material_ui/material_ui.dart';

/// One choice of a few, all in view, under the group's [label]. For two to
/// four short words use `ClaroSegmentedControl`; for a long list,
/// `ClaroSelect`.
class ClaroRadioGroup<T extends Object> extends ClaroChoiceWidget<T> {
  new({
    required super.label,
    required super.options,
    required this.value,
    required super.onChanged,
    super.key,
  }) : assert(options.length > 1, 'One choice is a ClaroCheckbox.'),
       assert(
         value == null || options.offers(value),
         'value is one of the options, or null.',
       );

  /// Null when nothing is chosen yet.
  final T? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x1,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ClaroRadioRows<T>(
            options: options,
            value: value,
            onTap: (picked) {
              if (picked != value) onChanged(picked);
            },
          ),
        ],
      ),
    );
  }
}

/// The radio rows of a `ClaroRadioGroup` and of `ClaroSelect`'s list. [onTap]
/// is told of every tap, also on the chosen one, so a list can close. A screen
/// uses `ClaroRadioGroup`, not this.
class ClaroRadioRows<T extends Object> extends StatelessWidget {
  const new({
    required this.options,
    required this.value,
    required this.onTap,
    super.key,
  });

  final List<ClaroOption<T>> options;
  final T? value;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: value,
      // The rows take the taps; a radio's own change arrives only by keyboard.
      onChanged: (picked) {
        if (picked != null) onTap(picked);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            ClaroChoiceRow(
              label: option.label,
              hint: option.hint,
              checked: option.value == value,
              inGroup: true,
              onTap: () => onTap(option.value),
              leading: Radio<T>(value: option.value),
            ),
        ],
      ),
    );
  }
}
