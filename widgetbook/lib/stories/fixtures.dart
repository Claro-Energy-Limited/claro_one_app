// Long made-up names, the hard case for a layout. Copied from crm-v2
// `packages/ui/stories/fixtures.tsx`, lines 6 and 7 (`TELUGU_NAME` and
// `HINDI_NAME`), as spec 20261222-1719 section 5.8 says, so the web and the
// app meet the same strings. Hindi stands for Marathi too: the same script.

import 'package:material_ui/material_ui.dart';

const teluguName =
    'శ్రీ రాజరాజేశ్వరి వ్యవసాయ సౌర '
    'పంపు సెట్ల ఏర్పాటు పథకం - '
    'తెలంగాణ రాష్ట్ర రెండవ దశ '
    'ప్రాజెక్టు';

const hindiName =
    'महाराष्ट्र किसान सौर कृषि पंप '
    'स्थापना योजना - दूसरा चरण '
    '(ग्रामीण विद्युतीकरण परियोजना)';

/// A story's made-up data string: the long name above when the language is
/// Telugu, Hindi or Marathi, else [english]. So the same story shows the hard
/// case in the catalogue and in its golden pictures.
String longName(BuildContext context, String english) =>
    switch (Localizations.localeOf(context).languageCode) {
      'te' => teluguName,
      'hi' || 'mr' => hindiName,
      _ => english,
    };
