import 'package:claroone/ui/start/widgets/start_screen.dart';
import 'package:widgetbook/widgetbook.dart';

final startScreenComponent = WidgetbookComponent(
  name: 'StartScreen',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => const StartScreen(),
    ),
  ],
);
