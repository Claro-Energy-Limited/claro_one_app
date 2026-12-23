import 'package:claroone/ui/start/widgets/start_screen.dart';

import '../../../testing/goldens.dart';

/// The start screen's pictures. It has one state and no data of its own, so
/// its words in each language come from the ARB files.
void main() {
  goldenSet(
    'start_screen',
    screen: true,
    stories: {'default': (_) => const StartScreen()},
  );
}
