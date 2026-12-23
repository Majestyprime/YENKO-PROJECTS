import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    final booking = extra is Map ? Map<String, dynamic>.from(extra) : {};
    final seats = (booking['seats'] as List? ?? []);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Reserved')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.check_circle, color: AppTheme.orange, size: 72),
            const SizedBox(height: 16),
            Text(
              booking['booking_reference']?.toString() ?? 'Reserved',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Text('Seats: ${seats.map((seat) => seat['seat_number']).join(', ')}'),
            const SizedBox(height: 8),
            Text('Amount: GHS ${(booking['total_amount'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
            const SizedBox(height: 8),
            Text('Status: ${booking['status'] ?? 'pending_payment'}'),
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