import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'delivery_service.dart';

class ParcelBookingScreen extends StatefulWidget {
  const ParcelBookingScreen({super.key});

  @override
  State<ParcelBookingScreen> createState() => _ParcelBookingScreenState();
}

class _ParcelBookingScreenState extends State<ParcelBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tripId = TextEditingController();
  final _pickupId = TextEditingController();
  final _destinationId = TextEditingController();
  final _parcelName = TextEditingController();
  final _category = TextEditingController();
  final _description = TextEditingController();
  final _weight = TextEditingController();
  final _size = TextEditingController();
  final _declaredValue = TextEditingController();
  final _senderName = TextEditingController();
  final _senderPhone = TextEditingController();
  final _receiverName = TextEditingController();
  final _receiverPhone = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [
      _tripId,
      _pickupId,
      _destinationId,
      _parcelName,
      _category,
      _description,
      _weight,
      _size,
      _declaredValue,
      _senderName,
      _senderPhone,
      _receiverName,
      _receiverPhone,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController controller, String label,
        {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
      return TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Send a Parcel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              field(_tripId, 'Trip ID', keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              field(_pickupId, 'Pickup station ID',
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              field(_destinationId, 'Destination station ID',
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              field(_parcelName, 'Parcel name'),
              const SizedBox(height: 12),
              field(_category, 'Parcel category'),
              const SizedBox(height: 12),
              field(_description, 'Description', maxLines: 3),
              const SizedBox(height: 12),
              field(_weight, 'Weight in kg',
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true)),
              const SizedBox(height: 12),
              field(_size, 'Size'),
              const SizedBox(height: 12),
              field(_declaredValue, 'Declared value',
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true)),
              const SizedBox(height: 12),
              field(_senderName, 'Sender name'),
              const SizedBox(height: 12),
              field(_senderPhone, 'Sender phone',
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              field(_receiverName, 'Receiver name'),
              const SizedBox(height: 12),
              field(_receiverPhone, 'Receiver phone',
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: AppTheme.error)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        setState(() {
                          _loading = true;
                          _error = null;
                        });
                        try {
                          final delivery = await context
                              .read<DeliveryService>()
                              .createDelivery(parcel: {
                            'trip_id': int.parse(_tripId.text),
                            'pickup_station_id':
                                int.parse(_pickupId.text),
                            'destination_station_id':
                                int.parse(_destinationId.text),
                            'parcel_name': _parcelName.text.trim(),
                            'parcel_category': _category.text.trim(),
                            'description': _description.text.trim(),
                            'weight_kg':
                                double.parse(_weight.text),
                            'size': _size.text.trim(),
                            'declared_value':
                                double.tryParse(_declaredValue.text) ?? 0,
                            'sender_name': _senderName.text.trim(),
                            'sender_phone': _senderPhone.text.trim(),
                            'receiver_name': _receiverName.text.trim(),
                            'receiver_phone': _receiverPhone.text.trim(),
                          });
                          if (!context.mounted) return;
                          await showDialog<void>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Parcel Created'),
                              content: Text(
                                'Tracking number: ${delivery['tracking_number']}\n'
                                'Charge: GHS ${delivery['delivery_charge']}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        } catch (error) {
                          setState(() => _error = error.toString());
                        } finally {
                          if (mounted) setState(() => _loading = false);
                        }
                      },
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Parcel Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}