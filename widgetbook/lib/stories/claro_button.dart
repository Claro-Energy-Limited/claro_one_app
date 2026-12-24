import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _button(
  BuildContext context,
  ClaroButtonVariant variant, {
  String label = 'Save changes',
  bool loading = false,
  String? disabledReason,
}) => storyFrame(
  ClaroButton(
    label: longName(context, label),
    variant: variant,
    loading: loading,
    disabledReason: disabledReason == null
        ? null
        : ClaroDisabledReason.shownHere(longName(context, disabledReason)),
    onPressed: () {},
  ),
);

final claroButtonComponent = WidgetbookComponent(
  name: 'ClaroButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Primary',
      builder: (context) => _button(context, ClaroButtonVariant.primary),
    ),
    WidgetbookUseCase(
      name: 'Secondary',
      builder: (context) => _button(context, ClaroButtonVariant.secondary),
    ),
    WidgetbookUseCase(
      name: 'Ghost',
      builder: (context) => _button(context, ClaroButtonVariant.ghost),
    ),
    WidgetbookUseCase(
      name: 'Destructive',
      builder: (context) => _button(
        context,
        ClaroButtonVariant.destructive,
        label: 'Close project',
      ),
    ),
    WidgetbookUseCase(
      name: 'Loading',
      builder: (context) =>
          _button(context, ClaroButtonVariant.primary, loading: true),
    ),
    WidgetbookUseCase(
      name: 'DisabledWithReason',
      builder: (context) => _button(
        context,
        ClaroButtonVariant.primary,
        disabledReason: 'Fix the two items marked Not OK first.',
      ),
    ),
  ],
);
