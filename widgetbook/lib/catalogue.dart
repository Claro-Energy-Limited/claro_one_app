import 'package:claroone_widgetbook/screens/start_screen.dart';
import 'package:widgetbook/widgetbook.dart';

// THE CATALOGUE (crm-v2 spec 20261222-1719, section 5.8).
//
// Adding a shared widget (U3 and later):
//   0. Build the widget in the app, `lib/ui/core/widgets/<widget>.dart`.
//   1. Create `widgetbook/lib/widgets/<widget>.dart` (the use-case file) with
//      one top-level `final <widget>Component = WidgetbookComponent(...)`.
//   2. Name the component after the widget (`name: 'ClaroButton'`) and each
//      use-case after the web story it matches (`name: 'DisabledWithReason'`),
//      as plain string literals.
//   3. List the component in [directories] below.
//
// The parity check (U7) reads those literals from `widgetbook/lib/**/*.dart`,
// so they must stay literals: no constants, no generated names, no loops.

/// Everything the catalogue shows.
final List<WidgetbookNode> directories = [
  WidgetbookFolder(name: 'Screens', children: [startScreenComponent]),
  // The shared widgets (`widgetbook/lib/widgets/`) are listed here as U3 builds them.
  WidgetbookFolder(name: 'Widgets', children: const []),
];
