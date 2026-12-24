import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'booking_service.dart';

class StationScreen extends StatefulWidget {
  const StationScreen({super.key});

  @override
  State<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends State<StationScreen> {
  static const Color _orange = Color(0xFFED762B);
  static const Color _dark = Color(0xFF20242B);
  static const Color _muted = Color(0xFF77808D);
  static const Color _background = Color(0xFFF7F8FA);
  static const Color _border = Color(0xFFE9ECF0);

  final MapController _mapController = MapController();

  late Future<List<Map<String, dynamic>>> _stations;

  Map<String, dynamic> _selection = {};

  List<Map<String, dynamic>> _stationItems = [];

  Map<String, dynamic>? _selectedStation;

  int? _loadedRegionId;

  bool _initialized = false;
  bool _mapReady = false;
  bool _mapNeedsFit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final extra = GoRouterState.of(context).extra;

    final incoming = extra is Map
        ? Map<String, dynamic>.from(extra)
        : <String, dynamic>{};

    final regionId = _toInt(incoming['region_id']);

    _selection = incoming;

    if (!_initialized || regionId != _loadedRegionId) {
      _initialized = true;
      _loadedRegionId = regionId;
      _loadStations();
    }
  }

  void _loadStations() {
    _stationItems = [];
    _selectedStation = null;
    _mapNeedsFit = true;

    final regionId = _loadedRegionId;

    _stations = regionId != null
        ? context.read<BookingService>().stations(regionId)
        : Future.value(<Map<String, dynamic>>[]);
  }

  void _retry() {
    setState(() {
      _loadStations();
    });
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;

    return int.tryParse(value?.toString() ?? '');
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '');
  }

  String _text(dynamic value, {String fallback = ''}) {
    final result = value?.toString().trim() ?? '';

    return result.isEmpty ? fallback : result;
  }

  LatLng? _stationPoint(Map<String, dynamic> station) {
    final latitude = _toDouble(station['latitude']);
    final longitude = _toDouble(station['longitude']);

    if (latitude == null || longitude == null) {
      return null;
    }

    if (!latitude.isFinite || !longitude.isFinite) {
      return null;
    }

    if (latitude < -90 || latitude > 90) {
      return null;
    }

    if (longitude < -180 || longitude > 180) {
      return null;
    }

    if (latitude == 0 && longitude == 0) {
      return null;
    }

    return LatLng(latitude, longitude);
  }

  bool _isSameStation(
    Map<String, dynamic>? first,
    Map<String, dynamic> second,
  ) {
    if (first == null) return false;

    final firstId = first['id'];
    final secondId = second['id'];

    return firstId != null &&
        secondId != null &&
        firstId.toString() == secondId.toString();
  }

  List<LatLng> _validPoints() {
    return _stationItems.map(_stationPoint).whereType<LatLng>().toList();
  }

  void _fitStations() {
    if (!_mapReady || !_mapNeedsFit) return;

    final points = _validPoints();

    if (points.isEmpty) return;

    _mapNeedsFit = false;

    if (points.length == 1) {
      _mapController.move(points.first, 14);
      return;
    }

    final first = points.first;

    final allSame = points.every(
      (point) =>
          (point.latitude - first.latitude).abs() < 0.00001 &&
          (point.longitude - first.longitude).abs() < 0.00001,
    );

    if (allSame) {
      _mapController.move(first, 15);
      return;
    }

    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(48),
        maxZoom: 15,
      ),
    );
  }

  void _recenterMap() {
    if (!_mapReady) return;

    final selected = _selectedStation;

    if (selected != null) {
      final point = _stationPoint(selected);

      if (point != null) {
        _mapController.move(point, 15);
        return;
      }
    }

    _mapNeedsFit = true;

    _fitStations();
  }

  void _selectStation(Map<String, dynamic> station) {
    setState(() {
      _selectedStation = station;
    });

    final point = _stationPoint(station);

    if (_mapReady && point != null) {
      _mapController.move(point, 15);
    }
  }

  void _continueBooking() {
    final station = _selectedStation;

    if (station == null) return;

    final step = _text(_selection['step'], fallback: 'origin');

    final selection = Map<String, dynamic>.from(_selection);

    if (step == 'origin') {
      selection['origin_station_id'] = station['id'];

      selection['origin_station_name'] = station['name'];

      selection['origin_region_id'] = _selection['region_id'];

      selection['origin_region_name'] = _selection['region_name'];

      selection['step'] = 'destination';

      context.push('/booking/regions', extra: selection);
    } else {
      selection['destination_station_id'] = station['id'];

      selection['destination_station_name'] = station['name'];

      selection['destination_region_id'] = _selection['region_id'];

      selection['destination_region_name'] = _selection['region_name'];

      selection.remove('step');

      context.push('/booking/buses', extra: selection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _text(_selection['step'], fallback: 'origin');

    final isOrigin = step == 'origin';

    final regionName = _text(
      _selection['region_name'],
      fallback: 'Your region',
    );

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _stations,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _loadingState(isOrigin);
            }

            if (snapshot.hasError) {
              return _errorState(isOrigin);
            }

            final stations = snapshot.data ?? <Map<String, dynamic>>[];

            _stationItems = stations;

            if (stations.isEmpty) {
              return _emptyState(isOrigin);
            }

            if (_mapNeedsFit && _mapReady) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _fitStations();
                }
              });
            }

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      _header(isOrigin),

                      const SizedBox(height: 24),

                      _journeyIndicator(isOrigin),

                      const SizedBox(height: 24),

                      _mapHeading(isOrigin, regionName),

                      const SizedBox(height: 12),

                      _mapSection(),

                      const SizedBox(height: 14),

                      _mapInstruction(isOrigin),

                      const SizedBox(height: 26),

                      _stationListHeading(stations.length),

                      const SizedBox(height: 12),

                      ...stations.map(
                        (station) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _stationCard(station, isOrigin),
                        ),
                      ),
                    ],
                  ),
                ),

                _bottomAction(isOrigin),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(bool isOrigin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.pop(),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _dark,
                  size: 22,
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Text(
                isOrigin ? 'Departure station' : 'Destination station',
                style: const TextStyle(
                  color: _dark,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _orange.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isOrigin ? Icons.trip_origin_rounded : Icons.flag_rounded,
                color: _orange,
                size: 24,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Text(
          isOrigin
              ? 'Where does your journey begin?'
              : 'Where are you heading?',
          style: const TextStyle(
            color: _dark,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.8,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          isOrigin
              ? 'Choose the terminal that is most convenient for you.'
              : 'Select your preferred arrival terminal.',
          style: const TextStyle(color: _muted, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  Widget _journeyIndicator(bool isOrigin) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          _stepIndicator(
            number: '1',
            label: 'Departure',
            active: isOrigin,
            completed: !isOrigin,
          ),

          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: isOrigin ? _border : _orange,
            ),
          ),

          _stepIndicator(
            number: '2',
            label: 'Destination',
            active: !isOrigin,
            completed: false,
          ),
        ],
      ),
    );
  }

  Widget _stepIndicator({
    required String number,
    required String label,
    required bool active,
    required bool completed,
  }) {
    final highlighted = active || completed;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: highlighted ? _orange : _background,
            shape: BoxShape.circle,
          ),
          child: completed
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
              : Text(
                  number,
                  style: TextStyle(
                    color: active ? Colors.white : _muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),

        const SizedBox(width: 7),

        Text(
          label,
          style: TextStyle(
            color: highlighted ? _dark : _muted,
            fontSize: 12,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _mapHeading(bool isOrigin, String regionName) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _orange.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.map_outlined, color: _orange, size: 23),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isOrigin
                    ? 'Explore departure terminals'
                    : 'Explore destination terminals',
                style: const TextStyle(
                  color: _dark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                regionName,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _border),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 7, color: _orange),

              SizedBox(width: 5),

              Text(
                'SmartRoute',
                style: TextStyle(
                  color: _dark,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mapSection() {
    final points = _validPoints();

    if (points.isEmpty) {
      return _mapUnavailable();
    }

    final firstPoint = points.first;

    final mapHeight = (MediaQuery.sizeOf(context).height * 0.30)
        .clamp(220.0, 300.0)
        .toDouble();

    return Container(
      height: mapHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: firstPoint,
                initialZoom: 12,
                minZoom: 5,
                maxZoom: 18,
                onMapReady: () {
                  _mapReady = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _fitStations();
                    }
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.yenko.mobility',
                ),

                MarkerLayer(
                  markers: _stationItems
                      .where((station) => _stationPoint(station) != null)
                      .map((station) {
                        final selected = _isSameStation(
                          _selectedStation,
                          station,
                        );

                        return Marker(
                          point: _stationPoint(station)!,
                          width: selected ? 56 : 48,
                          height: selected ? 62 : 54,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _selectStation(station);
                            },
                            child: Semantics(
                              button: true,
                              label: 'Select ${_text(station['name'])}',
                              child: _stationMarker(selected),
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),

                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),

            Positioned(
              top: 12,
              left: 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_rounded, color: _orange, size: 15),

                      SizedBox(width: 5),

                      Text(
                        'Station map',
                        style: TextStyle(
                          color: _dark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              right: 12,
              bottom: 35,
              child: Semantics(
                button: true,
                label: 'Recenter station map',
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 2,
                  child: InkWell(
                    onTap: _recenterMap,
                    borderRadius: BorderRadius.circular(14),
                    child: const SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.my_location_rounded,
                        color: _orange,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stationMarker(bool selected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (selected)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _orange.withValues(alpha: 0.18),
              ),
            ),

          Padding(
            padding: EdgeInsets.only(top: selected ? 4 : 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: selected ? 38 : 32,
                  height: selected ? 38 : 32,
                  decoration: BoxDecoration(
                    color: selected ? _orange : _dark,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.20),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.directions_bus_filled_rounded,
                    color: Colors.white,
                    size: selected ? 20 : 16,
                  ),
                ),

                CustomPaint(
                  size: const Size(12, 8),
                  painter: _MarkerPointerPainter(
                    color: selected ? _orange : _dark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapUnavailable() {
    return Container(
      height: 180,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, color: _muted, size: 36),

          SizedBox(height: 12),

          Text(
            'Map location unavailable',
            style: TextStyle(
              color: _dark,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'You can still select your station below.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _mapInstruction(bool isOrigin) {
    final selected = _selectedStation;

    if (selected != null) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _orange.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _orange.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: _orange, size: 21),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOrigin
                        ? 'Departure point selected'
                        : 'Destination point selected',
                    style: const TextStyle(
                      color: _dark,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    _text(selected['name'], fallback: 'Selected station'),
                    style: const TextStyle(
                      color: _orange,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const Row(
      children: [
        Icon(Icons.touch_app_outlined, color: _muted, size: 19),

        SizedBox(width: 8),

        Expanded(
          child: Text(
            'Tap a map marker or choose a station below.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _stationListHeading(int count) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available stations',
                style: TextStyle(
                  color: _dark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),

              SizedBox(height: 5),

              Text(
                'Choose your preferred terminal.',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Text(
            '$count ${count == 1 ? 'station' : 'stations'}',
            style: const TextStyle(
              color: _dark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stationCard(Map<String, dynamic> station, bool isOrigin) {
    final selected = _isSameStation(_selectedStation, station);

    final name = _text(station['name'], fallback: 'Station');

    final town = _text(station['town']);

    final hasLocation = _stationPoint(station) != null;

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectStation(station),
          borderRadius: BorderRadius.circular(19),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFF7F1) : Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(
                color: selected ? _orange : _border,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: _orange.withValues(alpha: 0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: selected ? _orange : _orange.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    Icons.directions_bus_filled_rounded,
                    color: selected ? Colors.white : _orange,
                    size: 26,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _dark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),

                      if (town.isNotEmpty) ...[
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: _muted,
                              size: 15,
                            ),

                            const SizedBox(width: 4),

                            Expanded(
                              child: Text(
                                town,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          Icon(
                            hasLocation
                                ? Icons.map_outlined
                                : Icons.info_outline_rounded,
                            color: selected ? _orange : _muted,
                            size: 14,
                          ),

                          const SizedBox(width: 5),

                          Text(
                            hasLocation
                                ? 'Available on map'
                                : 'Select from station list',
                            style: TextStyle(
                              color: selected ? _orange : _muted,
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          key: ValueKey('selected'),
                          color: _orange,
                          size: 25,
                        )
                      : const Icon(
                          Icons.chevron_right_rounded,
                          key: ValueKey('unselected'),
                          color: _muted,
                          size: 25,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomAction(bool isOrigin) {
    final selected = _selectedStation;

    final enabled = selected != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: selected != null
                  ? Padding(
                      key: const ValueKey('station'),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: _orange,
                            size: 19,
                          ),

                          const SizedBox(width: 7),

                          Expanded(
                            child: Text(
                              _text(selected['name']),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _dark,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),

                          const Text(
                            'Selected',
                            style: TextStyle(
                              color: _orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: enabled ? _continueBooking : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE9EBEE),
                  disabledForegroundColor: _muted,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isOrigin
                          ? 'Continue to destination'
                          : 'Find available buses',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingState(bool isOrigin) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        _header(isOrigin),

        const SizedBox(height: 24),

        _journeyIndicator(isOrigin),

        const SizedBox(height: 28),

        _skeleton(150, 18),

        const SizedBox(height: 10),

        _skeleton(100, 12),

        const SizedBox(height: 18),

        _skeleton(double.infinity, 240),

        const SizedBox(height: 28),

        _skeleton(180, 22),

        const SizedBox(height: 18),

        _skeleton(double.infinity, 95),

        const SizedBox(height: 12),

        _skeleton(double.infinity, 95),

        const SizedBox(height: 12),

        _skeleton(double.infinity, 95),
      ],
    );
  }

  Widget _skeleton(double width, double height) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFE9EBEE),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _errorState(bool isOrigin) {
    return Column(
      children: [
        Padding(padding: const EdgeInsets.all(20), child: _header(isOrigin)),

        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stateIcon(Icons.wifi_off_rounded),

                  const SizedBox(height: 22),

                  const Text(
                    'Something went wrong',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _dark,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'We could not load the available stations. Please check your connection and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 14, height: 1.5),
                  ),

                  const SizedBox(height: 25),

                  ElevatedButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyState(bool isOrigin) {
    return Column(
      children: [
        Padding(padding: const EdgeInsets.all(20), child: _header(isOrigin)),

        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stateIcon(Icons.location_off_outlined),

                  const SizedBox(height: 22),

                  const Text(
                    'No stations available',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _dark,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'There are currently no active stations in this region. Try selecting another region.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 14, height: 1.5),
                  ),

                  const SizedBox(height: 25),

                  OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Change region'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _orange,
                      side: const BorderSide(color: _orange),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stateIcon(IconData icon) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: _orange.withValues(alpha: 0.09),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: _orange, size: 42),
    );
  }
}

// ============================================================
// YENKO CUSTOM STATION MARKER POINTER
//
// Explicitly uses dart:ui Path to prevent conflict with
// flutter_map Path<LatLng>.
// ============================================================

class _MarkerPointerPainter extends CustomPainter {
  const _MarkerPointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.fill;

    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MarkerPointerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
