import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DeliveryHomeScreen extends StatelessWidget {
  const DeliveryHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parcel Delivery')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () => context.push('/delivery/book'),
              icon: const Icon(Icons.local_shipping),
              label: const Text('Send a Parcel'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/delivery/track'),
              icon: const Icon(Icons.track_changes),
              label: const Text('Track a Parcel'),
            ),
          ],
        ),
      ),
    );
  }
}