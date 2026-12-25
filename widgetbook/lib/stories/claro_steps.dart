import 'package:claroone/ui/core/widgets/claro_steps.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _steps(BuildContext context, {int current = 0}) => storyFrame(
  ClaroSteps(
    label: longName(context, 'Steps'),
    names: [
      longName(context, 'Name'),
      longName(context, 'Place'),
      longName(context, 'What it uses'),
    ],
    current: current,
    onBackTo: (_) {},
  ),
);

final claroStepsComponent = WidgetbookComponent(
  name: 'ClaroSteps',
  useCases: [
    WidgetbookUseCase(name: 'First', builder: _steps),
    WidgetbookUseCase(
      name: 'Middle',
      builder: (context) => _steps(context, current: 1),
    ),
    WidgetbookUseCase(
      name: 'Last',
      builder: (context) => _steps(context, current: 2),
    ),
  ],
);
