import 'package:claroone/ui/core/widgets/claro_button.dart';
import 'package:claroone/ui/core/widgets/claro_switch.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _switch(
  BuildContext context, {
  bool value = true,
  bool busy = false,
  String? disabledReason,
}) => storyFrame(
  ClaroSwitch(
    label: longName(context, 'Inventory'),
    value: value,
    busy: busy,
    disabledReason: disabledReason == null
        ? null
        : ClaroDisabledReason.shownHere(longName(context, disabledReason)),
    onChanged: (_) {},
  ),
);

final claroSwitchComponent = WidgetbookComponent(
  name: 'ClaroSwitch',
  useCases: [
    WidgetbookUseCase(
      name: 'Off',
      builder: (context) => _switch(context, value: false),
    ),
    WidgetbookUseCase(name: 'On', builder: _switch),
    WidgetbookUseCase(
      name: 'Busy',
      builder: (context) => _switch(context, busy: true),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (context) => _switch(context, disabledReason: 'Always on.'),
    ),
  ],
);
