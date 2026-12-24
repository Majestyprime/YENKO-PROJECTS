
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'booking_service.dart';

class StationScreen extends StatefulWidget {
  const StationScreen({super.key});

  @override
  State<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends State<StationScreen> {
  late Future<List<Map<String, dynamic>>> _stations;
  Map<String, dynamic> _selection = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final extra = GoRouterState.of(context).extra;
    _selection = extra is Map
        ? Map<String, dynamic>.from(extra)
        : {};

    final regionId = _selection['region_id'] as int?;

    _stations = regionId != null
        ? context.read<BookingService>().stations(regionId)
        : Future.value([]);
  }

  @override
  Widget build(BuildContext context) {
    final step = _selection['step'] ?? 'origin';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          step == 'origin'
              ? 'Departure Station'
              : 'Destination Station',
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _stations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final stations = snapshot.data ?? [];

          if (stations.isEmpty) {
            return const Center(
              child: Text('No active stations in this region.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: stations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final station = stations[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(station['name'] as String),
                  subtitle: Text(station['town'] as String? ?? ''),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    if (step == 'origin') {
                      final selection =
                          Map<String, dynamic>.from(_selection);

                      selection['origin_station_id'] = station['id'];
                      selection['origin_station_name'] = station['name'];
                      selection['origin_region_id'] =
                          _selection['region_id'];
                      selection['origin_region_name'] =
                          _selection['region_name'];

                      selection['step'] = 'destination';

                      context.push(
                        '/booking/regions',
                        extra: selection,
                      );
                    } else {
                      final selection =
                          Map<String, dynamic>.from(_selection);

                      selection['destination_station_id'] = station['id'];
                      selection['destination_station_name'] =
                          station['name'];
                      selection['destination_region_id'] =
                          _selection['region_id'];
                      selection['destination_region_name'] =
                          _selection['region_name'];

                      selection.remove('step');

                      context.push(
                        '/booking/buses',
                        extra: selection,
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
