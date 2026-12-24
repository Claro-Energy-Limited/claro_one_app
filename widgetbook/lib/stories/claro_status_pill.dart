import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_status_pill.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

final claroStatusPillComponent = WidgetbookComponent(
  name: 'ClaroStatusPill',
  useCases: [
    WidgetbookUseCase(
      name: 'Tones',
      builder: (context) => storyFrame(
        Wrap(
          spacing: Space.x2,
          runSpacing: Space.x2,
          children: [
            for (final (tone, word) in [
              (ClaroStatusTone.strong, longName(context, 'Open')),
              (ClaroStatusTone.outline, 'Draft'),
              (ClaroStatusTone.muted, 'Closed'),
              (ClaroStatusTone.danger, 'Not OK'),
              (ClaroStatusTone.advice, 'Advice'),
            ])
              ClaroStatusPill(tone: tone, label: word),
          ],
        ),
      ),
    ),
  ],
);
