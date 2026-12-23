import 'package:claroone/ui/core/l10n/generated/app_localizations.dart';
import 'package:claroone/ui/core/theme/space.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: the app's name, and that sign-in comes next. It holds no
/// state, so it has no view model.
class StartScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(words.appTitle, style: text.headlineMedium),
              const SizedBox(height: Space.x2),
              Text(
                words.startSignInComingSoon,
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
