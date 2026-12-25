// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Claro One';

  @override
  String get startSignInComingSoon => 'Sign-in is coming soon.';

  @override
  String get claroLoading => 'Loading';

  @override
  String get claroBusy => 'Please wait';

  @override
  String claroStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get claroStepDone => 'Done';
}
