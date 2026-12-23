class AppConstants {
  const AppConstants._();

  static const String appName = 'Yenko Mobility and Logistics';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
  static const Duration apiConnectTimeout = Duration(seconds: 20);
  static const Duration apiReceiveTimeout = Duration(seconds: 30);
  static const String authTokenKey = 'bus_transport_auth_token';
}
