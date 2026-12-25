import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:material_ui/material_ui.dart';

/// A choice of two to four short words that changes what is below it: one tap
/// instead of a list's two. The screen draws what belongs to [value]. The
/// choices share the width, and a long one wraps.
class ClaroSegmentedControl<T extends Object> extends ClaroChoiceWidget<T> {
  new({
    required super.label,
    required super.options,
    required this.value,
    required super.onChanged,
    super.key,
  }) : assert(
         options.length >= 2 && options.length <= 4,
         'Two to four choices; for more use ClaroSelect.',
       ),
       assert(options.every((o) => o.hint == null), 'No room for a hint.'),
       assert(options.offers(value), 'value is one of the options.');

  final T value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SegmentedButton<T>(
        segments: [
          for (final option in options)
            ButtonSegment(
              value: option.value,
              label: Text(option.label, textAlign: TextAlign.center),
            ),
        ],
        selected: {value},
        // The fill marks the choice; a tick would take the words' room.
        showSelectedIcon: false,
        // As wide as the parent, in equal parts.
        expandedInsets: EdgeInsets.zero,
        onSelectionChanged: (picked) => onChanged(picked.single),
      ),
    );
  }
}
