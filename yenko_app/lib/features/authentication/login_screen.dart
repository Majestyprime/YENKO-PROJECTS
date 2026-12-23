import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String _countryCode = '+233';
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  final Map<String, String> _countries = {
    '🇬🇭 Ghana (+233)': '+233',
    '🇳🇬 Nigeria (+234)': '+234',
    '🇨🇮 Ivory Coast (+225)': '+225',
    '🇹🇬 Togo (+228)': '+228',
    '🇧🇫 Burkina Faso (+226)': '+226',
    '🇬🇧 United Kingdom (+44)': '+44',
    '🇺🇸 United States (+1)': '+1',
  };

  final Map<String, String> _countryFlags = {
    '+233': '🇬🇭',
    '+234': '🇳🇬',
    '+225': '🇨🇮',
    '+228': '🇹🇬',
    '+226': '🇧🇫',
    '+44': '🇬🇧',
    '+1': '🇺🇸',
  };

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleLogin() async {
    final enteredPhone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (enteredPhone.isEmpty) {
      _showMessage('Please enter your phone number.');
      return;
    }

    if (password.isEmpty) {
      _showMessage('Please enter your password.');
      return;
    }

    final cleanedPhone = enteredPhone.replaceAll(RegExp(r'[\s()-]'), '');

    // Preserve Ghanaian local numbers such as 0243888657.
    // This matches the format currently stored in our database.
    final login = cleanedPhone.startsWith('+')
        ? cleanedPhone
        : (_countryCode == '+233' && cleanedPhone.startsWith('0'))
        ? cleanedPhone
        : '$_countryCode$cleanedPhone';

    setState(() => _isSubmitting = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.login(
        login: login,
        password: password,
      );

      if (!mounted) return;

      setState(() => _isSubmitting = false);

      if (success) {
        context.go('/home');
      } else {
        _showMessage(
          authProvider.errorMessage ?? 'Login failed. Please try again.',
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);
      _showMessage(
        'Unable to log in. Please check your connection and try again.',
      );
    }
  }

  Widget _socialButton({
    required Widget icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.charcoal,
          side: const BorderSide(color: Color(0xFFE5E5E5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            icon,
            const SizedBox(width: 22),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: Color(0xFF999999),
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }

  Widget _inputDecoration({required Widget child}) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: constraints.maxHeight * 0.20),

                      _socialButton(
                        icon: const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4285F4),
                          ),
                        ),
                        label: 'Continue with Gmail',
                        onPressed: () {
                          _showMessage(
                            'Google sign-in will be connected separately.',
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      _socialButton(
                        icon: const Icon(
                          Icons.facebook,
                          size: 30,
                          color: Color(0xFF1877F2),
                        ),
                        label: 'Continue with Facebook',
                        onPressed: () {
                          _showMessage(
                            'Facebook sign-in will be connected separately.',
                          );
                        },
                      ),

                      const SizedBox(height: 30),

                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: Color(0xFFE5E5E5)),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Or',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF777777),
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: Color(0xFFE5E5E5)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Enter your number',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.charcoal,
                        ),
                      ),

                      const SizedBox(height: 22),

                      _inputDecoration(
                        child: Row(
                          children: [
                            SizedBox(
                              width: 116,
                              child: PopupMenuButton<String>(
                                tooltip: 'Select country',
                                onSelected: (value) {
                                  setState(() => _countryCode = value);
                                },
                                itemBuilder: (context) {
                                  return _countries.entries.map((entry) {
                                    return PopupMenuItem<String>(
                                      value: entry.value,
                                      child: Text(entry.key),
                                    );
                                  }).toList();
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      _countryFlags[_countryCode] ?? '',
                                      style: const TextStyle(fontSize: 23),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      _countryCode,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.charcoal,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF667085),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: const Color(0xFFD5D5D5),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                maxLength: 15,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  border: InputBorder.none,
                                  hintText: 'Phone number',
                                  filled: false,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.charcoal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _inputDecoration(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              color: Color(0xFF777777),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                onSubmitted: (_) => _handleLogin(),
                                decoration: const InputDecoration(
                                  hintText: 'Password',
                                  border: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: const Color(0xFF777777),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        height: 62,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.orange,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppTheme.orange.withValues(
                              alpha: 0.6,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(35),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Center(
                        child: TextButton(
                          onPressed: () => context.go('/register'),
                          child: const Text(
                            'Create an account',
                            style: TextStyle(
                              color: AppTheme.orange,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'By continuing, you agree to our ',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.7,
                              color: Color(0xFF777777),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showMessage(
                              'Terms & Conditions page will be connected.',
                            ),
                            child: const Text(
                              'Terms & Conditions',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.orange,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Text(
                            ' and ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF777777),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showMessage(
                              'Privacy Policy page will be connected.',
                            ),
                            child: const Text(
                              'Privacy Policy',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.orange,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Text(
                            '.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF777777),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
