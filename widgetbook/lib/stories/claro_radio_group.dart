import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_radio_group.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _group(
  BuildContext context, {
  String? value = 'states',
  bool hints = false,
}) => storyFrame(
  ClaroRadioGroup<String>(
    label: longName(context, 'Can see'),
    value: value,
    options: [
      ClaroOption(
        value: 'states',
        label: longName(context, 'Whole states'),
        hint: hints
            ? longName(context, 'New projects there are included.')
            : null,
      ),
      ClaroOption(
        value: 'projects',
        label: longName(context, 'Chosen projects'),
        hint: hints ? longName(context, 'Only the ones you pick.') : null,
      ),
    ],
    onChanged: (_) {},
  ),
);

final claroRadioGroupComponent = WidgetbookComponent(
  name: 'ClaroRadioGroup',
  useCases: [
    WidgetbookUseCase(name: 'TwoChoices', builder: _group),
    WidgetbookUseCase(
      name: 'NothingChosen',
      builder: (context) => _group(context, value: null),
    ),
    WidgetbookUseCase(
      name: 'WithHints',
      builder: (context) => _group(context, hints: true),
    ),
  ],
);
