import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:emp_manage_system/core/theme/app_theme.dart';
import 'package:emp_manage_system/features/location/data/models/location_ping.dart';
import 'package:emp_manage_system/features/location/presentation/providers/location_provider.dart';
import 'package:emp_manage_system/features/location/presentation/providers/realtime_location_provider.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  LatLng? _currentPosition;
  bool _isLoadingLocation = false;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    // Initialize WebSocket connection
    Future.microtask(() {
      final notifier = ref.read(locationTrackingProvider.notifier);
      notifier.initWebSocket(
        wsUrl:
            'ws://localhost:8080/api/v1/location/ws', // TODO: Get from config
        token: 'token_placeholder', // TODO: Get from secure storage
      );
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    // Cleanup tracking
    Future.microtask(() {
      ref.read(locationTrackingProvider.notifier).dispose();
    });
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        if (requested == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });
      _mapController.move(_currentPosition!, _mapController.camera.zoom);
    } catch (e, stack) {
      setState(() => _isLoadingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: $e')),
        );
      }
    }
  }

  Future<void> _pingLocation() async {
    if (_currentPosition == null) return;

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });

      await ref.read(pingLocationProvider({
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
      }).future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location ping sent')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to ping location: $e')),
        );
      }
    }
  }

  void _toggleTracking() {
    final notifier = ref.read(locationTrackingProvider.notifier);
    final state = ref.read(locationTrackingProvider);

    if (state.isTracking) {
      notifier.stopTracking();
    } else {
      notifier.startTracking();
    }
  }

  void _centerOnMyLocation() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(authStateProvider);
    final activeLocationsAsync = ref.watch(activeLocationsProvider);
    final isManager =
        userState.value?.role == 'manager' || userState.value?.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Location'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getCurrentLocation,
            tooltip: 'Get my location',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(activeLocationsProvider);
              _pingLocation();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoadingLocation
          ? const Center(child: CircularProgressIndicator())
          : activeLocationsAsync.when(
              loading: () => _buildMap(const []),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_off,
                        size: 64, color: AppTheme.errorColor),
                    const SizedBox(height: 16),
                    Text(
                      'Location Error: $error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.invalidate(activeLocationsProvider);
                        _getCurrentLocation();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () async {
                        try {
                          await Geolocator.openAppSettings();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Could not open settings: $e')),
                            );
                          }
                        }
                      },
                      child: const Text('Open Location Settings'),
                    ),
                  ],
                ),
              ),
              data: (pings) => _buildMap(pings, isManager: isManager),
            ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'center_location',
            mini: true,
            backgroundColor: Colors.white,
            child: const Icon(Icons.my_location, color: AppTheme.primaryColor),
            onPressed: _centerOnMyLocation,
          ),
          const SizedBox(height: 8),
          if (_currentPosition != null)
            FloatingActionButton(
              heroTag: 'ping_location',
              mini: true,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.pin_drop, color: Colors.white),
              onPressed: _pingLocation,
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildMap(List<LocationPing> teamPings, {bool isManager = false}) {
    final center = _currentPosition ?? const LatLng(40.7128, -74.0060);
    final markers = <Marker>[];

    if (_currentPosition != null) {
      markers.add(Marker(
        point: _currentPosition!,
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
      ));
    }

    if (isManager) {
      for (final ping in teamPings) {
        markers.add(Marker(
          point: LatLng(ping.latitude, ping.longitude),
          width: 80,
          height: 50,
          child: GestureDetector(
            onTap: () => _showPingInfo(context, ping),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.black),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      ping.employeeName.split(' ').first,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
      }
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 13,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'emp_manage_system',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final state = ref.watch(locationTrackingProvider);

    return BottomAppBar(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  state.activeLocations.isNotEmpty
                      ? 'Showing ${state.activeLocations.length} active locations'
                      : 'Showing your location',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
            if (_currentPosition != null)
              ElevatedButton.icon(
                onPressed: _pingLocation,
                icon: const Icon(Icons.pin_drop),
                label: const Text('Ping'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _toggleTracking,
              icon: Icon(state.isTracking ? Icons.stop : Icons.play_arrow),
              label: Text(state.isTracking ? 'Stop' : 'Track'),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.isTracking
                    ? AppTheme.errorColor
                    : AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPingInfo(BuildContext context, LocationPing ping) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ping.employeeName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Employee ID', ping.employeeId),
            _buildInfoRow('Latitude', ping.latitude.toStringAsFixed(6)),
            _buildInfoRow('Longitude', ping.longitude.toStringAsFixed(6)),
            _buildInfoRow('Accuracy', '${ping.accuracy.toStringAsFixed(1)}m'),
            _buildInfoRow(
                'Last Updated', DateFormat('h:mm a').format(ping.timestamp)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
