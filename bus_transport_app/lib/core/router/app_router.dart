import 'package:go_router/go_router.dart';

import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/authentication/otp_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/booking/region_screen.dart';
import '../../features/booking/station_screen.dart';
import '../../features/booking/bus_list_screen.dart';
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
        return '/login';
      }
      if (signedIn && isPublic) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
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
    ],
  );
}
