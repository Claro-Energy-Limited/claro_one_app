import 'package:claroone/ui/core/theme/generated/claro_tokens.dart';
import 'package:claroone/ui/core/theme/motion.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_button.dart'
    show ClaroDisabledReason;
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_radio_group.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// One choice of a list, shown as a field with its [label] above it. A tap
/// opens the choices in a sheet from the bottom, in thumb's reach, each as
/// large as a row and wrapping when long; the list scrolls when it is long.
/// A sheet for every length, so it always behaves the same: a menu beside the
/// field cuts long Telugu and Hindi names.
///
/// It always shows a choice, as the web's does. For "no filter" or "not chosen
/// yet", make that the first option ("Any state").
///
/// Give [error] to show it as wrong, and [disabledReason] when it cannot be
/// changed; there is no other way to disable it.
class ClaroSelect<T extends Object> extends ClaroChoiceWidget<T> {
  new({
    required super.label,
    required super.options,
    required this.value,
    required super.onChanged,
    super.key,
    this.error,
    this.disabledReason,
  }) : assert(options.offers(value), 'value is one of the options.'),
       assert(error == null || error.trim().isNotEmpty, 'An error has words.');

  final T value;

  /// What is wrong and how to fix it.
  final String? error;
  final ClaroDisabledReason? disabledReason;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final reason = disabledReason;
    final enabled = reason == null;
    // A value that left the list (old data) shows as an empty field.
    final chosen = options.where((o) => o.value == value).firstOrNull?.label;
    final open = enabled ? () => _open(context) : null;
    final hints = [?error, ?reason?.text];
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      value: chosen,
      hint: hints.isEmpty ? null : hints.join('\n'),
      validationResult: error == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      onTap: open,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x1,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
            InkWell(
              onTap: open,
              borderRadius: const BorderRadius.all(
                Radius.circular(ClaroRadius.control),
              ),
              child: InputDecorator(
                decoration: InputDecoration(
                  enabled: enabled,
                  suffixIcon: Icon(Icons.arrow_drop_down, color: muted),
                  error: error == null
                      ? null
                      : Text(
                          error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                ),
                child: Text(
                  chosen ?? '',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: enabled ? null : muted,
                  ),
                ),
              ),
            ),
            if (reason != null && reason.isShown)
              Text(
                reason.text,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(
        duration: ClaroMotion.sheetIn.durationFor(context),
        curve: ClaroMotion.sheetIn.easing,
        reverseDuration: ClaroMotion.sheetOut.durationFor(context),
        reverseCurve: ClaroMotion.sheetOut.easing,
      ),
      builder: (sheet) => Semantics(
        explicitChildNodes: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.x4, 0, Space.x4, Space.x4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x2,
            children: [
              Semantics(
                header: true,
                child: Text(label, style: Theme.of(sheet).textTheme.titleLarge),
              ),
              ClaroRadioRows<T>(
                options: options,
                value: value,
                onTap: (tapped) => Navigator.pop(sheet, tapped),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != value) onChanged(picked);
  }
}
