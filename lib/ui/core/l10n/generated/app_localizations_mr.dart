// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'Claro One';

  @override
  String get startSignInComingSoon => 'साइन-इन लवकरच येत आहे.';

  @override
  String get claroLoading => 'लोड होत आहे';

  @override
  String get claroBusy => 'कृपया थांबा';

  @override
  String claroStepOf(int step, int total) {
    return '$total पैकी टप्पा $step';
  }

  @override
  String get claroStepDone => 'पूर्ण झाले';
}
