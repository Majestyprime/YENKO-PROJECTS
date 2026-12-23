import '../../services/api_service.dart';

class DeliveryService {
  DeliveryService(this._apiService);

  final ApiService _apiService;

  Future<Map<String, dynamic>> createDelivery({
    required Map<String, dynamic> parcel,
  }) async {
    final response = await _apiService.post('/deliveries', data: parcel);
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<List<Map<String, dynamic>>> deliveries() async {
    final response = await _apiService.get('/deliveries');
    final data = response['data']['data'] as List? ?? [];
    return data
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<Map<String, dynamic>> track(String trackingNumber) async {
    final response =
        await _apiService.get('/deliveries/tracking/$trackingNumber');
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<void> requestHandover(int deliveryId) async {
    await _apiService.post('/deliveries/$deliveryId/handover/request');
  }

  Future<void> verifyHandover({
    required int deliveryId,
    required String code,
  }) async {
    await _apiService.post(
      '/deliveries/$deliveryId/handover/verify',
      data: {'code': code},
    );
  }
}
