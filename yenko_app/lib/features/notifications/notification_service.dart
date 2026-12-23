import '../../services/api_service.dart';

class NotificationApiService {
  NotificationApiService(this._apiService);

  final ApiService _apiService;

  Future<List<Map<String, dynamic>>> notifications() async {
    final response = await _apiService.get('/notifications');
    final data = response['data']['data'] as List? ?? [];
    return data
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> markRead(int notificationId) async {
    await _apiService.post('/notifications/$notificationId/read');
  }
}
