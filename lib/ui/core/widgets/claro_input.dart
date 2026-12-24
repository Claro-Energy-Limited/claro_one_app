import 'package:claroone/ui/core/theme/space.dart';
import 'package:material_ui/material_ui.dart';

/// A one-line text field with its [label] above it (a long label wraps). The
/// text the user types scrolls sideways when it is longer than the field.
///
/// Give [error] to show the field as wrong: what is wrong and how to fix it.
/// Give either [controller] or [initialValue], not both.
class ClaroInput extends StatelessWidget {
  const new({
    required this.label,
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.error,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  }) : assert(
         controller == null || initialValue == null,
         'Give either controller or initialValue.',
       );

  /// Always shown; already translated, like [hint] and [error].
  final String label;
  final TextEditingController? controller;
  final String? initialValue;

  /// An example, shown while the field is empty. Not a replacement for
  /// [label].
  final String? hint;
  final String? error;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // One node for TalkBack: the label, the field and the error together.
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x1,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          TextFormField(
            controller: controller,
            initialValue: initialValue,
            enabled: enabled,
            // Marks the field wrong for TalkBack and shows the text once: the
            // decorator's own `errorText` would also repeat it as a hint.
            forceErrorText: error,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            errorBuilder: (context, text) => Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: enabled ? null : theme.colorScheme.onSurfaceVariant,
            ),
            decoration: InputDecoration(hintText: hint, hintMaxLines: 3),
          ),
        ],
      ),
    );
  }
}
