import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/yenko_components.dart';
import '../../services/api_service.dart';
import 'payment_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  String _provider = 'mtn';
  bool _loading = false;
  String? _error;
  Map<String, dynamic> _booking = {};

  static const _providers = [
    _PaymentProvider(
      id: 'mtn',
      name: 'MTN Mobile Money',
      subtitle: 'Pay using your MTN wallet',
      shortName: 'MTN',
      color: Color(0xFFFFCC00),
      textColor: Color(0xFF171717),
    ),
    _PaymentProvider(
      id: 'telecel',
      name: 'Telecel Cash',
      subtitle: 'Pay using your Telecel wallet',
      shortName: 'TC',
      color: Color(0xFFE60000),
      textColor: Colors.white,
    ),
    _PaymentProvider(
      id: 'at',
      name: 'AT Money',
      subtitle: 'Pay using your AT wallet',
      shortName: 'AT',
      color: Color(0xFF0756B5),
      textColor: Colors.white,
    ),
  ];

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

  double get _amount {
    final value = _booking['total_amount'];

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int? get _bookingId {
    final value = _booking['id'];

    if (value is int) return value;

    return int.tryParse(value?.toString() ?? '');
  }

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();

    if (phone.isEmpty) {
      return 'Enter your mobile money number.';
    }

    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) {
      return 'Enter a valid 10-digit Ghana mobile number.';
    }

    return null;
  }

  String _friendlyError(Object error) {
    final message = error.toString().toLowerCase();

    if (message.contains('connection') ||
        message.contains('socket') ||
        message.contains('timeout')) {
      return 'We could not connect. Check your internet and try again.';
    }

    if (message.contains('unauthenticated') ||
        message.contains('unauthorized')) {
      return 'Your session may have expired. Please sign in again.';
    }

    return 'We could not complete this payment request. Please check your payment status before trying again.';
  }

  Future<void> _pay() async {
    if (_loading) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final bookingId = _bookingId;

    if (bookingId == null) {
      setState(() {
        _error = 'Booking details are unavailable. Please reopen your booking.';
      });
      return;
    }

    if (_amount <= 0) {
      setState(() {
        _error =
            'The payment amount is unavailable. Please review your booking.';
      });
      return;
    }

    final api = context.read<ApiService>();
    final service = MobileMoneyService(api);

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await service.initiate(
        bookingId: bookingId,
        provider: _provider,
        phoneNumber: _phoneController.text.trim(),
      );

      if (!mounted) return;

      final payment = Map<String, dynamic>.from(result['payment'] as Map);

      final paymentId = payment['id'];

      if (paymentId is! int) {
        throw StateError('Payment ID is unavailable.');
      }

      final verified = await service.verify(paymentId);

      if (!mounted) return;

      context.push('/payment/result', extra: verified);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = _friendlyError(error);
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = _amount.toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProgress(theme),
                      const SizedBox(height: 24),
                      Text(
                        'Complete your booking',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Choose your mobile money wallet and confirm your payment.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.charcoal.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildAmountCard(theme, amount),
                      const SizedBox(height: 28),
                      Text(
                        'Payment method',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select the wallet you want to use.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.charcoal.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._providers.map(_buildProviderCard),
                      const SizedBox(height: 24),
                      Text(
                        'Mobile money number',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        enabled: !_loading,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        maxLength: 10,
                        validator: _validatePhone,
                        onChanged: (_) {
                          if (_error != null) {
                            setState(() => _error = null);
                          }
                        },
                        decoration: const InputDecoration(
                          labelText: 'Mobile money number',
                          hintText: '0241234567',
                          prefixIcon: Icon(Icons.phone_iphone_rounded),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildNotice(
                        icon: Icons.info_outline_rounded,
                        message:
                            'After submitting, check your phone for a payment prompt if your provider sends one.',
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: _error == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _buildNotice(
                                  icon: Icons.error_outline_rounded,
                                  message: _error!,
                                  isError: true,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(theme, amount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress(ThemeData theme) {
    return Row(
      children: [
        _stepDot(completed: true),
        Expanded(child: _stepLine(active: true)),
        _stepDot(completed: true),
        Expanded(child: _stepLine(active: true)),
        _stepDot(active: true),
      ],
    );
  }

  Widget _stepDot({bool completed = false, bool active = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: active ? 14 : 10,
      height: active ? 14 : 10,
      decoration: BoxDecoration(
        color: completed || active ? AppTheme.orange : AppTheme.border,
        shape: BoxShape.circle,
      ),
      child: completed
          ? const Icon(Icons.check, size: 9, color: AppTheme.white)
          : null,
    );
  }

  Widget _stepLine({required bool active}) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: active ? AppTheme.orange : AppTheme.border,
    );
  }

  Widget _buildAmountCard(ThemeData theme, String amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.orange.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: AppTheme.orange,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.directions_bus_rounded,
                color: AppTheme.orange,
                size: 32,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'TOTAL AMOUNT',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppTheme.white.withValues(alpha: 0.65),
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'GHS $amount',
              style: theme.textTheme.headlineLarge?.copyWith(
                color: AppTheme.white,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppTheme.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: AppTheme.white.withValues(alpha: 0.7),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _bookingId == null
                      ? 'Booking reference unavailable'
                      : 'Booking #$_bookingId',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.white.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProviderCard(_PaymentProvider provider) {
    final selected = _provider == provider.id;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _loading
                ? null
                : () {
                    setState(() {
                      _provider = provider.id;
                      _error = null;
                    });
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? AppTheme.softOrange : AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? AppTheme.orange : AppTheme.border,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: provider.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      provider.shortName,
                      style: TextStyle(
                        color: provider.textColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          provider.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.charcoal.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      key: ValueKey(selected),
                      color: selected ? AppTheme.darkOrange : AppTheme.border,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotice({
    required IconData icon,
    required String message,
    bool isError = false,
  }) {
    final color = isError ? AppTheme.darkOrange : AppTheme.charcoal;

    return Semantics(
      liveRegion: isError,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.softOrange,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: TextStyle(color: color, height: 1.4)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme, String amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: const Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text('Amount to pay', style: theme.textTheme.bodyMedium),
              const Spacer(),
              Text(
                'GHS $amount',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          YenkoPrimaryButton(
            label: 'Pay GHS $amount',
            icon: Icons.arrow_forward_rounded,
            isLoading: _loading,
            onPressed: _pay,
          ),
          if (_loading) ...[
            const SizedBox(height: 12),
            Text(
              'Submitting and checking your payment…',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentProvider {
  const _PaymentProvider({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.shortName,
    required this.color,
    required this.textColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final String shortName;
  final Color color;
  final Color textColor;
}
