
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'booking_service.dart';

class BusListScreen extends StatefulWidget {
  const BusListScreen({super.key});

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  DateTime _date = DateTime.now();
  Map<String, dynamic> _selection = {};
  Future<List<Map<String, dynamic>>>? _trips;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra;
    _selection = extra is Map ? Map<String, dynamic>.from(extra) : {};
    _search();
  }

  void _search() {
    final originId = _selection['origin_station_id'] as int?;
    final destinationId = _selection['destination_station_id'] as int?;

    if (originId == null || destinationId == null) {
      _trips = Future.value([]);
      return;
    }

    _trips = context.read<BookingService>().searchTrips(
      originStationId: originId,
      destinationStationId: destinationId,
      date: DateFormat('yyyy-MM-dd').format(_date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEE, d MMM yyyy').format(_date);

    return Scaffold(
      appBar: AppBar(title: const Text('Available Buses')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(dateLabel),
                subtitle: Text(
                  '${_selection['origin_station_name'] ?? 'Origin'} → '
                  '${_selection['destination_station_name'] ?? 'Destination'}',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(
                        const Duration(days: 365),
                      ),
                      initialDate: _date,
                    );

                    if (picked != null) {
                      setState(() {
                        _date = picked;
                        _search();
                      });
                    }
                  },
                  child: const Text('Change'),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _trips,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final trips = snapshot.data ?? [];

                if (trips.isEmpty) {
                  return const Center(
                    child: Text('No buses available for this route.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: trips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    final bus = trip['bus'] as Map<String, dynamic>?;
                    final departure = trip['departure_at'] as String?;

                    final origin = trip['origin'] is Map
                        ? Map<String, dynamic>.from(trip['origin'] as Map)
                        : <String, dynamic>{};

                    final destination = trip['destination'] is Map
                        ? Map<String, dynamic>.from(
                            trip['destination'] as Map,
                          )
                        : <String, dynamic>{};

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.directions_bus),
                        title: Text(
                          bus == null
                              ? trip['trip_number'] as String
                              : '${bus['bus_number']} - ${bus['bus_type']}',
                        ),
                        subtitle: Text(
                          '${departure == null ? 'Departure unavailable' : departure.substring(11, 16)} '
                          '• GHS ${trip['ticket_price']} '
                          '• ${bus?['available_seats'] ?? 0} seats',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          context.push(
                            '/booking/seats',
                            extra: {
                              'trip_id': trip['id'] as int,
                              'bus': bus,
                              'origin_station_name':
                                  origin['station_name'] ??
                                  _selection['origin_station_name'],
                              'destination_station_name':
                                  destination['station_name'] ??
                                  _selection['destination_station_name'],

                              // SmartRoute approved boarding and drop-off.
                              'origin_operator_route_stop_id':
                                  origin['operator_route_stop_id'],
                              'destination_operator_route_stop_id':
                                  destination['operator_route_stop_id'],
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
