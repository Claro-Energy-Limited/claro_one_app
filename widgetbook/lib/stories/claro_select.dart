import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_select.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _select(
  BuildContext context, {
  String value = '',
  String? disabledReason,
}) => storyFrame(
  ClaroSelect<String>(
    label: longName(context, 'State'),
    value: value,
    options: [
      ClaroOption(value: '', label: longName(context, 'Any state')),
      ClaroOption(value: 'tg', label: longName(context, 'Telangana')),
      ClaroOption(value: 'mh', label: longName(context, 'Maharashtra')),
    ],
    disabledReason: disabledReason == null
        ? null
        : ClaroDisabledReason.shownHere(longName(context, disabledReason)),
    onChanged: (_) {},
  ),
);

final claroSelectComponent = WidgetbookComponent(
  name: 'ClaroSelect',
  useCases: [
    WidgetbookUseCase(name: 'AnyState', builder: _select),
    WidgetbookUseCase(
      name: 'Chosen',
      builder: (context) => _select(context, value: 'tg'),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (context) =>
          _select(context, disabledReason: 'Choose a project first.'),
    ),
  ],
);
