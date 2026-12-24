// Long Telugu and Devanagari text in the theme's styles (U2's "text sample in
// four languages", moved to U6). The pictures prove that it wraps and grows;
// text is blocks, so not its letters (indic_text_test.dart proves the fonts
// draw them). English is the base, Telugu and Hindi are variations, and Hindi
// stands for Marathi.

import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone_widgetbook/stories/fixtures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'testing/goldens.dart';

const _english =
    'Solar pump sets for farmers, second phase of the rural electrification '
    'project';

void main() {
  goldenSet(
    WidgetbookComponent(
      name: 'TextSample',
      useCases: [
        WidgetbookUseCase(
          name: 'Long',
          builder: (context) {
            final text = Theme.of(context).textTheme;
            return Padding(
              padding: const EdgeInsets.all(Space.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: Space.x2,
                children: [
                  for (final style in [
                    text.headlineMedium,
                    text.titleMedium,
                    text.bodyLarge,
                    text.bodySmall,
                  ])
                    Text(longName(context, _english), style: style),
                ],
              ),
            );
          },
        ),
      ],
    ),
  );
}
