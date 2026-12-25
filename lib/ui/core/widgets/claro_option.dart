import 'package:material_ui/material_ui.dart';

/// One of the choices of a `ClaroRadioGroup`, `ClaroSelect` or
/// `ClaroSegmentedControl`: the [value] the code keeps and the [label] the
/// user reads.
final class ClaroOption<T extends Object> {
  new({required this.value, required this.label, this.hint})
    : assert(label.trim().isNotEmpty, 'A choice has words.'),
      assert(hint == null || hint.trim().isNotEmpty, 'A hint has words.');

  final T value;

  /// Already translated, like [hint].
  final String label;

  /// A second line that says what the choice means. Not for a segmented
  /// control, which has no room for one.
  final String? hint;
}

/// What a widget's asserts ask of its choices.
extension ClaroOptionList<T extends Object> on List<ClaroOption<T>> {
  bool get haveOwnValues => map((o) => o.value).toSet().length == length;

  bool offers(T value) => any((o) => o.value == value);
}

/// What the widgets that offer several choices share: `ClaroRadioGroup`,
/// `ClaroSelect` and `ClaroSegmentedControl`.
abstract class ClaroChoiceWidget<T extends Object> extends StatelessWidget {
  new({
    required this.label,
    required this.options,
    required this.onChanged,
    super.key,
  }) : assert(label.trim().isNotEmpty, 'A choice has a name.'),
       assert(options.haveOwnValues, 'Each choice has its own value.');

  /// What is being chosen, already translated.
  final String label;
  final List<ClaroOption<T>> options;

  /// Called when the user picks another choice.
  final ValueChanged<T> onChanged;
}
