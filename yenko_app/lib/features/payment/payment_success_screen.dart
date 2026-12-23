import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    final result = extra is Map ? Map<String, dynamic>.from(extra) : {};
    final status = result['status']?.toString() ?? 'unknown';
    final successful = status == 'successful';
    final ticket = result['ticket'] is Map
        ? Map<String, dynamic>.from(result['ticket'] as Map)
        : null;
    final receipt = result['receipt'] is Map
        ? Map<String, dynamic>.from(result['receipt'] as Map)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Result')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              successful ? Icons.check_circle : Icons.error_outline,
              color: successful ? AppTheme.orange : AppTheme.darkOrange,
              size: 72,
            ),
            const SizedBox(height: 16),
            Text(
              successful ? 'Payment verified successfully' : 'Payment not successful',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Text('Status: $status'),
            if (ticket != null) Text('Ticket: ${ticket['ticket_number']}'),
            if (receipt != null) Text('Receipt: ${receipt['receipt_number']}'),
            const Spacer(),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Return Home'),
            ),
          ],
        ),
      ),
    );
  }
}