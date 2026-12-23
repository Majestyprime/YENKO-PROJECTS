import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'booking_service.dart';

class RegionScreen extends StatefulWidget {
  const RegionScreen({super.key});

  @override
  State<RegionScreen> createState() => _RegionScreenState();
}

class _RegionScreenState extends State<RegionScreen> {
  late Future<List<Map<String, dynamic>>> _regions;
  Map<String, dynamic> _selection = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra;
    _selection = extra is Map ? Map<String, dynamic>.from(extra) : {};
    _regions = context.read<BookingService>().regions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Region')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _regions,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final regions = snapshot.data ?? [];
          if (regions.isEmpty) {
            return const Center(child: Text('No regions available.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: regions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final region = regions[index];
              return Card(
                child: ListTile(
                  title: Text(region['name'] as String),
                  subtitle: Text(region['code'] as String),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final selection = Map<String, dynamic>.from(_selection);
                    selection['region_id'] = region['id'] as int;
                    selection['region_name'] = region['name'] as String;
                    selection['step'] = _selection['step'] == 'destination'
                        ? 'destination'
                        : 'origin';
                    context.push('/booking/stations', extra: selection);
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