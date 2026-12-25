import 'package:claroone/ui/core/widgets/claro_option.dart';
import 'package:claroone/ui/core/widgets/claro_segmented_control.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _control(BuildContext context, {String value = 'phone'}) => storyFrame(
  ClaroSegmentedControl<String>(
    label: longName(context, 'Other ways to sign in'),
    value: value,
    options: [
      ClaroOption(value: 'phone', label: longName(context, 'Phone code')),
      ClaroOption(
        value: 'email',
        label: longName(context, 'Email and password'),
      ),
    ],
    onChanged: (_) {},
  ),
);

final claroSegmentedControlComponent = WidgetbookComponent(
  name: 'ClaroSegmentedControl',
  useCases: [
    WidgetbookUseCase(name: 'First', builder: _control),
    WidgetbookUseCase(
      name: 'Second',
      builder: (context) => _control(context, value: 'email'),
    ),
  ],
);
