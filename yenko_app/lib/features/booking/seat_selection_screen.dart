
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'booking_service.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<int> _selected = {};

  Map<String, dynamic> _selection = {};
  Future<Map<String, dynamic>>? _seatInventory;

  bool _reserving = false;
  int? _loadedTripId;

  int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final routerState = GoRouterState.of(context);
    final extra = routerState.extra;

    _selection = extra is Map ? Map<String, dynamic>.from(extra) : {};

    final extraTripId = _selection['trip_id'];
    final queryTripId = routerState.uri.queryParameters['trip_id'];

    final tripId = extraTripId is int
        ? extraTripId
        : int.tryParse(queryTripId ?? '');

    if (tripId != null && _loadedTripId != tripId) {
      _loadedTripId = tripId;
      _selection['trip_id'] = tripId;

      final originStopId = _readInt(
        _selection['origin_operator_route_stop_id'],
      );

      final destinationStopId = _readInt(
        _selection['destination_operator_route_stop_id'],
      );

      _seatInventory = context.read<BookingService>().tripSeats(
        tripId,
        originOperatorRouteStopId: originStopId,
        destinationOperatorRouteStopId: destinationStopId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Seats')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _seatInventory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final data = snapshot.data;
          final trip = data?['trip'] as Map<String, dynamic>? ?? {};

          final seats = (data?['seats'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();

          if (seats.isEmpty) {
            return const Center(child: Text('No seats configured.'));
          }

          final price = (trip['ticket_price'] as num?)?.toDouble() ?? 0;
          final total = price * _selected.length;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '${_selection['origin_station_name'] ?? 'Origin'} → '
                        '${_selection['destination_station_name'] ?? 'Destination'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: seats.map((seat) {
                          final id = seat['id'] as int;
                          final status = seat['status'] as String;
                          final selected = _selected.contains(id);
                          final unavailable = status != 'available';

                          return SizedBox(
                            width: 64,
                            height: 64,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: EdgeInsets.zero,
                                backgroundColor: selected
                                    ? AppTheme.orange
                                    : unavailable
                                        ? AppTheme.border
                                        : Colors.white,
                                foregroundColor: selected
                                    ? Colors.white
                                    : AppTheme.charcoal,
                              ),
                              onPressed: unavailable
                                  ? null
                                  : () {
                                      setState(() {
                                        if (selected) {
                                          _selected.remove(id);
                                        } else {
                                          _selected.add(id);
                                        }
                                      });
                                    },
                              child: Text(seat['seat_number'] as String),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Available'),
                          SizedBox(width: 8),
                          Icon(Icons.event_seat, color: AppTheme.orange),
                          SizedBox(width: 18),
                          Text('Reserved'),
                          SizedBox(width: 8),
                          Icon(
                            Icons.event_seat,
                            color: AppTheme.border,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Material(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${_selected.length} seat(s)'),
                          Text(
                            'GHS ${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _selected.isEmpty || _reserving
                            ? null
                            : () async {
                                setState(() => _reserving = true);

                                try {
                                  final booking = await context
                                      .read<BookingService>()
                                      .reserveSeats(
                                        tripId: trip['id'] as int,
                                        seatIds: _selected.toList(),
                                        originOperatorRouteStopId: _readInt(
                                          _selection[
                                              'origin_operator_route_stop_id'],
                                        ),
                                        destinationOperatorRouteStopId:
                                            _readInt(
                                          _selection[
                                              'destination_operator_route_stop_id'],
                                        ),
                                      );

                                  if (!context.mounted) return;

                                  context.push('/payment', extra: booking);
                                } catch (error) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(error.toString()),
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _reserving = false);
                                  }
                                }
                              },
                        child: _reserving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Reserve and Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
