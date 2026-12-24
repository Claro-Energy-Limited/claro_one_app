import 'package:claroone/ui/core/widgets/claro_spinner.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:widgetbook/widgetbook.dart';

final claroSpinnerComponent = WidgetbookComponent(
  name: 'ClaroSpinner',
  useCases: [
    WidgetbookUseCase(
      name: 'InlineSpinner',
      builder: (context) => storyFrame(const ClaroSpinner()),
    ),
  ],
);
