import 'package:claroone_widgetbook/catalogue.dart';
import 'package:widgetbook/widgetbook.dart';

import 'testing/goldens.dart';

/// The pictures of everything the catalogue lists: every screen state and
/// every shared widget's story. A new use-case is photographed with no test to
/// write.
void main() {
  for (final folder in directories.cast<WidgetbookFolder>()) {
    for (final component in folder.children!.cast<WidgetbookComponent>()) {
      goldenSet(component, screen: folder.name == 'Screens');
    }
  }
}
