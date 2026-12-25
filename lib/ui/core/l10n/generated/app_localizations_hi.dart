// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Claro One';

  @override
  String get startSignInComingSoon => 'साइन-इन जल्द आ रहा है।';

  @override
  String get claroLoading => 'लोड हो रहा है';

  @override
  String get claroBusy => 'कृपया प्रतीक्षा करें';

  @override
  String claroStepOf(int step, int total) {
    return '$total में से चरण $step';
  }

  @override
  String get claroStepDone => 'पूरा हुआ';
}
