import 'package:claroone/ui/core/theme/space.dart';
import 'package:claroone/ui/core/widgets/claro_skeleton.dart';
import 'package:claroone_widgetbook/stories/story_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

final claroSkeletonComponent = WidgetbookComponent(
  name: 'ClaroSkeleton',
  useCases: [
    WidgetbookUseCase(
      name: 'Blocks',
      builder: (context) => storyFrame(
        const ClaroSkeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x2,
            children: [
              ClaroSkeletonBlock(width: Space.x8 * 8, height: Space.x6),
              ClaroSkeletonBlock(),
              ClaroSkeletonBlock(),
            ],
          ),
        ),
      ),
    ),
  ],
);
