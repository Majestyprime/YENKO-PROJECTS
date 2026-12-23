import 'package:go_router/go_router.dart';

import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/authentication/otp_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/booking/region_screen.dart';
import '../../features/booking/station_screen.dart';
import '../../features/booking/bus_list_screen.dart';
import '../../features/booking/seat_selection_screen.dart';
import '../../features/booking/booking_confirmation_screen.dart';
import '../../features/payment/payment_screen.dart';
import '../../features/payment/payment_success_screen.dart';
import '../../features/delivery/delivery_home_screen.dart';
import '../../features/delivery/parcel_booking_screen.dart';
import '../../features/delivery/parcel_tracking_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../services/auth_service.dart';

class AppRouter {
  AppRouter(this.authService);

  final AuthService authService;

  late final GoRouter router = GoRouter(
    initialLocation: authService.isAuthenticated ? '/home' : '/login',
    redirect: (context, state) {
      final signedIn = authService.isAuthenticated;
      const publicPaths = {'/login', '/register', '/otp'};
      final isPublic = publicPaths.contains(state.matchedLocation);

      if (!signedIn && !isPublic) {
        return Uri(
          path: '/login',
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }

      if (signedIn && isPublic) {
        final destination = state.uri.queryParameters['from'];

        if (destination != null && destination.startsWith('/')) {
          return destination;
        }

        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/otp', builder: (context, state) => const OtpScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/booking/regions',
        builder: (context, state) => const RegionScreen(),
      ),
      GoRoute(
        path: '/booking/stations',
        builder: (context, state) => const StationScreen(),
      ),
      GoRoute(
        path: '/booking/buses',
        builder: (context, state) => const BusListScreen(),
      ),
      GoRoute(
        path: '/booking/seats',
        builder: (context, state) => const SeatSelectionScreen(),
      ),
      GoRoute(
        path: '/booking/confirmation',
        builder: (context, state) => const BookingConfirmationScreen(),
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/payment/result',
        builder: (context, state) => const PaymentSuccessScreen(),
      ),
      GoRoute(
        path: '/delivery',
        builder: (context, state) => const DeliveryHomeScreen(),
      ),
      GoRoute(
        path: '/delivery/book',
        builder: (context, state) => const ParcelBookingScreen(),
      ),
      GoRoute(
        path: '/delivery/track',
        builder: (context, state) => const ParcelTrackingScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
}
