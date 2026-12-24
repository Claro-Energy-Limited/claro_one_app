import 'package:claroone/ui/core/widgets/claro_input.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _input(
  BuildContext context, {
  String? value,
  String? error,
  bool enabled = true,
}) => storyFrame(
  ClaroInput(
    // A new field when the language changes, so its value follows.
    key: ValueKey(Localizations.localeOf(context)),
    label: longName(context, 'Village name'),
    hint: longName(context, 'Type the village name'),
    initialValue: value == null ? null : longName(context, value),
    error: error == null ? null : longName(context, error),
    enabled: enabled,
  ),
);

final claroInputComponent = WidgetbookComponent(
  name: 'ClaroInput',
  useCases: [
    WidgetbookUseCase(name: 'Empty', builder: _input),
    WidgetbookUseCase(
      name: 'WithValue',
      builder: (context) => _input(context, value: 'Rampur'),
    ),
    WidgetbookUseCase(
      name: 'Invalid',
      builder: (context) =>
          _input(context, value: 'x', error: 'Enter at least 2 characters.'),
    ),
    WidgetbookUseCase(
      name: 'Disabled',
      builder: (context) => _input(context, enabled: false),
    ),
  ],
);
