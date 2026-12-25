import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/app_theme.dart';
import 'package:claroone/ui/core/theme/palette.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:material_ui/material_ui.dart';

/// How much a button stands out: one [primary] per screen; [secondary] for the
/// rest; [ghost] for a small side action; [destructive] for what removes or
/// closes something (always behind a confirm).
enum ClaroButtonVariant { primary, secondary, ghost, destructive }

/// Why a control cannot be used: one sentence, already translated, that says
/// why and what to do. A disabled button, checkbox, switch or select always
/// has one.
final class ClaroDisabledReason {
  /// The control draws it underneath. The usual choice.
  new shownHere(this.text)
    : isShown = true,
      assert(text.trim().isNotEmpty, 'A disabled control says why.');

  /// The screen already shows these words (a field's error, a notice): the
  /// control does not repeat them, and TalkBack still reads them with it. The
  /// web's `reasonId`.
  new saidElsewhere(this.text)
    : isShown = false,
      assert(text.trim().isNotEmpty, 'A disabled control says why.');

  final String text;
  final bool isShown;
}

/// The app's button. It is at least 48 dp, and a long [label] wraps and the
/// button grows. Its colours are the theme's.
///
/// - **Running:** set [loading] as soon as the action starts. The button keeps
///   its size, shows a spinner, ignores taps and tells TalkBack to wait.
/// - **Not usable:** give [disabledReason]. There is no way to disable a
///   button without one; a phone has no hover, so it is on the screen.
class ClaroButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = ClaroButtonVariant.secondary,
    this.loading = false,
    this.disabledReason,
  });

  /// A verb in the user's words, already translated.
  final String label;
  final VoidCallback onPressed;
  final ClaroButtonVariant variant;
  final bool loading;

  /// Why the button cannot be used; null when it can.
  final ClaroDisabledReason? disabledReason;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    assert(
      theme.extension<ClaroPalette>() != null &&
          theme.filledButtonTheme.style != null &&
          theme.outlinedButtonTheme.style != null &&
          theme.textButtonTheme.style != null,
      'ClaroButton needs AppTheme: its colours come from the app theme.',
    );
    final reason = disabledReason;
    final action = loading || reason != null ? null : onPressed;
    final themed = switch (variant) {
      ClaroButtonVariant.primary => theme.filledButtonTheme.style!,
      ClaroButtonVariant.secondary => theme.outlinedButtonTheme.style!,
      ClaroButtonVariant.ghost => theme.textButtonTheme.style!,
      ClaroButtonVariant.destructive => destructiveButtonStyle(
        theme.extension<ClaroPalette>()!,
      ),
    };
    var style = themed.copyWith(
      // Wide enough at the sides to hold the spinner beside the label.
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: Space.x6, vertical: Space.x2),
      ),
    );
    // A running button is not tappable, but keeps its colours.
    if (loading) {
      style = style.copyWith(
        backgroundColor: _asEnabled(themed.backgroundColor),
        foregroundColor: _asEnabled(themed.foregroundColor),
        side: _asEnabled(themed.side),
      );
    }
    final content = _content(themed.foregroundColor!.resolve(const {})!);
    final button = switch (variant) {
      ClaroButtonVariant.primary => FilledButton(
        onPressed: action,
        style: style,
        child: content,
      ),
      ClaroButtonVariant.secondary || ClaroButtonVariant.destructive =>
        OutlinedButton(onPressed: action, style: style, child: content),
      ClaroButtonVariant.ghost => TextButton(
        onPressed: action,
        style: style,
        child: content,
      ),
    };
    return MergeSemantics(
      child: Semantics(
        value: loading ? AppLocalizations.of(context).claroBusy : null,
        hint: reason?.text,
        liveRegion: loading,
        child: reason != null && reason.isShown
            ? _withReason(theme, button, reason.text)
            : button,
      ),
    );
  }

  /// [property] as it is when the button is enabled, whatever its state.
  static WidgetStateProperty<T>? _asEnabled<T>(
    WidgetStateProperty<T>? property,
  ) => property == null
      ? null
      : WidgetStatePropertyAll(property.resolve(const {}));

  /// The button over its reason, both as wide as the wider one, or as wide as
  /// a parent that stretches them: a disabled button fills a bar like any
  /// other.
  Widget _withReason(ThemeData theme, Widget button, String reason) {
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x1,
        children: [
          button,
          ExcludeSemantics(
            child: Text(
              reason,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The label, with the spinner in the padding before it while running, so
  /// the button's size does not change.
  Widget _content(Color foreground) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(label, textAlign: TextAlign.center),
        if (loading)
          PositionedDirectional(
            start: -(Space.x4 + Space.x1),
            top: 0,
            bottom: 0,
            child: Center(
              child: ExcludeSemantics(child: ClaroSpinner(color: foreground)),
            ),
          ),
      ],
    );
  }
}
