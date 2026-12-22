import 'package:material_ui/material_ui.dart';

/// Shows a material receipt.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({required this.dueDate, super.key});

  final DateTime dueDate;

  @override
  Widget build(BuildContext context) {
    final late = dueDate.isBefore(DateTime.now()) ? 'Late' : 'On time';
    return Column(
      children: [
        Text(late),
        const Text('Receipt saved'),
      ],
    );
  }
}
