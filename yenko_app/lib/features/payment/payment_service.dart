import '../../services/api_service.dart';

class MobileMoneyService {
  MobileMoneyService(this._apiService);

  final ApiService _apiService;

  Future<Map<String, dynamic>> initiate({
    required int bookingId,
    required String provider,
    required String phoneNumber,
  }) async {
    final response = await _apiService.post(
      '/payments/initiate',
      data: {
        'booking_id': bookingId,
        'provider': provider,
        'phone_number': phoneNumber,
      },
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<Map<String, dynamic>> verify(int paymentId) async {
    final response = await _apiService.post('/payments/$paymentId/verify');
    return Map<String, dynamic>.from(response['data'] as Map);
  }
}
