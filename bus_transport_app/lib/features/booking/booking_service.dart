import '../../services/api_service.dart';

class BookingService {
  BookingService(this._apiService);

  final ApiService _apiService;

  Future<List<Map<String, dynamic>>> regions() async {
    final response = await _apiService.get('/regions');
    return (response['data'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<List<Map<String, dynamic>>> stations(int regionId) async {
    final response = await _apiService.get('/regions/$regionId/stations');
    return (response['data'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<List<Map<String, dynamic>>> searchTrips({
    required int originStationId,
    required int destinationStationId,
    required String date,
  }) async {
    final response = await _apiService.get(
      '/trips/search',
      queryParameters: {
        'origin_station_id': originStationId,
        'destination_station_id': destinationStationId,
        'date': date,
      },
    );
    return (response['data'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}
