import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/api_service.dart';
import 'payment_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _phoneController = TextEditingController();
  String _provider = 'mtn';
  bool _loading = false;
  String? _error;
  Map<String, dynamic> _booking = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra;
    _booking = extra is Map ? Map<String, dynamic>.from(extra) : {};
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = (_booking['total_amount'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Money Payment')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Amount to pay: GHS ${amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _provider,
              decoration: const InputDecoration(labelText: 'Payment provider'),
              items: const [
                DropdownMenuItem(value: 'mtn', child: Text('MTN Mobile Money')),
                DropdownMenuItem(value: 'telecel', child: Text('Telecel Cash')),
                DropdownMenuItem(value: 'at', child: Text('AT Money')),
              ],
              onChanged: (value) => setState(() => _provider = value!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Money number',
                hintText: '0241234567',
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: AppTheme.error)),
              ),
            const Spacer(),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() {
                        _loading = true;
                        _error = null;
                      });
                      try {
                        final api = context.read<ApiService>();
                        final service = MobileMoneyService(api);
                        final result = await service.initiate(
                          bookingId: _booking['id'] as int,
                          provider: _provider,
                          phoneNumber: _phoneController.text.trim(),
                        );
                        final payment = Map<String, dynamic>.from(
                          result['payment'] as Map,
                        );
                        final verified = await service.verify(
                          payment['id'] as int,
                        );
                        if (!context.mounted) return;
                        context.push('/payment/result', extra: verified);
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
                  : const Text('Pay with Mobile Money'),
            ),
          ],
        ),
      ),
    );
  }
}