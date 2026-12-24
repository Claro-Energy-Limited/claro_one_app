import 'package:claroone/ui/core/theme/space.dart';
import 'package:material_ui/material_ui.dart';

/// The page a widget's story sits on: a gutter, top left, as tall as the
/// widget. It scrolls, as a screen does: a long label at text 2.0 can be
/// taller than the phone.
Widget storyFrame(Widget child) => SingleChildScrollView(
  padding: const EdgeInsets.all(Space.x4),
  child: Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: child,
  ),
);
