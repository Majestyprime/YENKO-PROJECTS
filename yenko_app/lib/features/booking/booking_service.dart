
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

  Future<Map<String, dynamic>> tripSeats(
    int tripId, {
    int? originOperatorRouteStopId,
    int? destinationOperatorRouteStopId,
  }) async {
    if ((originOperatorRouteStopId == null) !=
        (destinationOperatorRouteStopId == null)) {
      throw ArgumentError(
        'Both origin and destination operator route stop IDs are required.',
      );
    }

    final queryParameters = <String, dynamic>{};

    if (originOperatorRouteStopId != null) {
      queryParameters['origin_operator_route_stop_id'] =
          originOperatorRouteStopId;
      queryParameters['destination_operator_route_stop_id'] =
          destinationOperatorRouteStopId;
    }

    final response = await _apiService.get(
      '/trips/$tripId/seats',
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<Map<String, dynamic>> reserveSeats({
    required int tripId,
    required List<int> seatIds,
    int? originOperatorRouteStopId,
    int? destinationOperatorRouteStopId,
  }) async {
    if ((originOperatorRouteStopId == null) !=
        (destinationOperatorRouteStopId == null)) {
      throw ArgumentError(
        'Both origin and destination operator route stop IDs are required.',
      );
    }

    final data = <String, dynamic>{
      'trip_id': tripId,
      'seat_ids': seatIds,
    };

    if (originOperatorRouteStopId != null) {
      data['origin_operator_route_stop_id'] = originOperatorRouteStopId;
      data['destination_operator_route_stop_id'] =
          destinationOperatorRouteStopId;
    }

    final response = await _apiService.post(
      '/bookings/reserve',
      data: data,
    );

    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<List<Map<String, dynamic>>> myBookings() async {
    final response = await _apiService.get('/bookings');

    final pagination = Map<String, dynamic>.from(
      response['data'] as Map,
    );

    final bookings = pagination['data'] as List? ?? [];

    return bookings
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}
