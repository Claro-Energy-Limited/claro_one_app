// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'Claro One';

  @override
  String get startSignInComingSoon => 'సైన్-ఇన్ త్వరలో వస్తుంది.';

  @override
  String get claroLoading => 'లోడ్ అవుతోంది';

  @override
  String get claroBusy => 'దయచేసి వేచి ఉండండి';

  @override
  String claroStepOf(int step, int total) {
    return '$totalలో $stepవ దశ';
  }

  @override
  String get claroStepDone => 'పూర్తయింది';
}
