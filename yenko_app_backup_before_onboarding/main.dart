import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/auth_provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'features/booking/booking_service.dart';
import 'features/payment/payment_service.dart';
import 'features/delivery/delivery_service.dart';
import 'features/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final apiService = ApiService();
  final authService = AuthService(apiService);
  final bookingService = BookingService(apiService);
  await authService.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService),
        ),
        Provider<BookingService>.value(value: bookingService),
        Provider<MobileMoneyService>(
          create: (_) => MobileMoneyService(apiService),
        ),
        Provider<DeliveryService>(
          create: (_) => DeliveryService(apiService),
        ),
        Provider<NotificationApiService>(
          create: (_) => NotificationApiService(apiService),
        ),
      ],
      child: BusTransportApp(authService: authService),
    ),
  );
}

class BusTransportApp extends StatelessWidget {
  const BusTransportApp({super.key, required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: AppRouter(authService).router,
    );
  }
}
