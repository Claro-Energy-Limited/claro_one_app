import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_checkbox.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _checkbox(
  BuildContext context, {
  bool value = false,
  String? hint,
  String? disabledReason,
}) => storyFrame(
  ClaroCheckbox(
    label: longName(context, 'Logistics'),
    value: value,
    hint: hint == null ? null : longName(context, hint),
    disabledReason: disabledReason == null
        ? null
        : ClaroDisabledReason.shownHere(longName(context, disabledReason)),
    onChanged: (_) {},
  ),
);

final claroCheckboxComponent = WidgetbookComponent(
  name: 'ClaroCheckbox',
  useCases: [
    WidgetbookUseCase(name: 'Unchecked', builder: _checkbox),
    WidgetbookUseCase(
      name: 'Checked',
      builder: (context) => _checkbox(context, value: true),
    ),
    WidgetbookUseCase(
      name: 'WithHint',
      builder: (context) => _checkbox(
        context,
        value: true,
        hint: 'Needs Inventory, so that is on too.',
      ),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (context) =>
          _checkbox(context, value: true, disabledReason: 'Always on.'),
    ),
  ],
);
