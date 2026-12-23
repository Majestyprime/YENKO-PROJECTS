import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'delivery_service.dart';

class ParcelTrackingScreen extends StatefulWidget {
  const ParcelTrackingScreen({super.key});

  @override
  State<ParcelTrackingScreen> createState() => _ParcelTrackingScreenState();
}

class _ParcelTrackingScreenState extends State<ParcelTrackingScreen> {
  final _tracking = TextEditingController();
  Map<String, dynamic>? _delivery;
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _tracking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track Parcel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _tracking,
              decoration: const InputDecoration(
                labelText: 'Tracking number',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() {
                        _loading = true;
                        _error = null;
                      });
                      try {
                        final delivery =
                            await context.read<DeliveryService>().track(
                                  _tracking.text.trim().toUpperCase(),
                                );
                        setState(() => _delivery = delivery);
                      } catch (error) {
                        setState(() => _error = error.toString());
                      } finally {
                        if (mounted) setState(() => _loading = false);
                      }
                    },
              child: const Text('Track'),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppTheme.error)),
            if (_delivery != null)
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${_delivery!['status']}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text('Parcel: ${_delivery!['parcel_name']}'),
                        Text('Pickup: ${_delivery!['pickup_station']}'),
                        Text('Destination: ${_delivery!['destination_station']}'),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}