import 'package:claroone_widgetbook/screens/start_screen.dart';
import 'package:claroone_widgetbook/stories/claro_button.dart';
import 'package:claroone_widgetbook/stories/claro_checkbox.dart';
import 'package:claroone_widgetbook/stories/claro_input.dart';
import 'package:claroone_widgetbook/stories/claro_radio_group.dart';
import 'package:claroone_widgetbook/stories/claro_segmented_control.dart';
import 'package:claroone_widgetbook/stories/claro_select.dart';
import 'package:claroone_widgetbook/stories/claro_skeleton.dart';
import 'package:claroone_widgetbook/stories/claro_spinner.dart';
import 'package:claroone_widgetbook/stories/claro_status_pill.dart';
import 'package:claroone_widgetbook/stories/claro_steps.dart';
import 'package:claroone_widgetbook/stories/claro_switch.dart';
import 'package:widgetbook/widgetbook.dart';

// THE CATALOGUE (crm-v2 spec 20261222-1719, section 5.8).
//
// Adding a shared widget (U3 and later):
//   0. Build the widget in the app, `lib/ui/core/widgets/<widget>.dart`.
//   1. Create `widgetbook/lib/stories/<widget>.dart` with one top-level
//      `final <widget>Component = WidgetbookComponent(...)`; each use-case's
//      builder is its story, written only there.
//   2. Name the component after the widget (`name: 'ClaroButton'`) and each
//      use-case after the web story it matches (`name: 'DisabledWithReason'`),
//      as plain string literals.
//   3. List the component in [directories] below.
// Its golden pictures then come by themselves (test/catalogue_golden_test.dart
// photographs every use-case listed here, the first one in all variations).
// Made-up data goes through `longName` (stories/fixtures.dart).
//
// The parity check (U7) reads those literals from `widgetbook/lib/**/*.dart`,
// so they must stay literals: no constants, no generated names, no loops.

/// Everything the catalogue shows.
final List<WidgetbookNode> directories = [
  WidgetbookFolder(name: 'Screens', children: [startScreenComponent]),
  WidgetbookFolder(
    name: 'Widgets',
    children: [
      claroSpinnerComponent,
      claroSkeletonComponent,
      claroButtonComponent,
      claroInputComponent,
      claroStatusPillComponent,
      claroCheckboxComponent,
      claroRadioGroupComponent,
      claroSwitchComponent,
      claroSelectComponent,
      claroSegmentedControlComponent,
      claroStepsComponent,
    ],
  ),
];
