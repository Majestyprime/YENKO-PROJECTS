import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({
    super.key,
    required this.receiptNumber,
    required this.transactionReference,
    required this.amount,
    required this.provider,
  });

  final String receiptNumber;
  final String transactionReference;
  final double amount;
  final String provider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                Text('Receipt: $receiptNumber'),
                Text('Transaction: $transactionReference'),
                Text('Provider: $provider'),
                Text('Amount: GHS ${amount.toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                Center(
                  child: QrImageView(
                    data: transactionReference,
                    size: 150,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}