import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:emp_manage_system/core/core.dart';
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
    Future.microtask(() {
      final notifier = ref.read(locationTrackingProvider.notifier);
      notifier.initWebSocket(
        wsUrl: 'ws://localhost:8080/api/v1/location/ws',
        token: 'token_placeholder',
      );
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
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
        final error = ErrorHandler().handleError(e, stack);
        context.showError(error);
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
    } catch (e, stack) {
      if (mounted) {
        final error = ErrorHandler().handleError(e, stack);
        context.showError(error);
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

  void _showActiveLocationsSheet() {
    final state = ref.read(locationTrackingProvider);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, controller) => ListView.builder(
          controller: controller,
          itemCount: state.activeLocations.length,
          itemBuilder: (_, i) {
            final ping = state.activeLocations[i];
            return ListTile(
              leading: AvatarWidget(
                name: ping.employeeName,
                size: AvatarSize.small,
              ),
              title: Text(ping.employeeName),
              subtitle: Text(
                '${ping.latitude.toStringAsFixed(4)}, ${ping.longitude.toStringAsFixed(4)}',
              ),
              trailing: StatusBadge(
                label: DateFormat('h:mm a').format(ping.timestamp),
                variant: StatusBadgeVariant.success,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(authStateProvider);
    final activeLocationsAsync = ref.watch(activeLocationsProvider);
    final isManager =
        userState.value?.role == 'manager' || userState.value?.role == 'admin';
    final trackingState = ref.watch(locationTrackingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Location'),
        centerTitle: true,
        actions: [
          if (trackingState.activeLocations.isNotEmpty)
            IconButton(
              icon: Badge(
                label: Text('${trackingState.activeLocations.length}'),
                child: const Icon(Icons.people),
              ),
              onPressed: _showActiveLocationsSheet,
              tooltip: 'Active locations',
            ),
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
              error: (error, stack) {
                final appError = ErrorHandler().handleError(error, stack);
                return ErrorStateWidget(
                  message: appError.message,
                  onRetry: () {
                    ref.invalidate(activeLocationsProvider);
                    _getCurrentLocation();
                  },
                );
              },
              data: (pings) => _buildMap(pings, isManager: isManager),
            ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'center_location',
            mini: true,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: Icon(Icons.my_location, color: AppTheme.primaryColor),
            onPressed: _centerOnMyLocation,
          ),
          const SizedBox(height: AppTheme.spacingSm),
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
      bottomNavigationBar: _buildBottomBar(trackingState),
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
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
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
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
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
                  const SizedBox(width: AppTheme.spacing2xs),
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

  Widget _buildBottomBar(LocationTrackingState state) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.activeLocations.isNotEmpty
                          ? '${state.activeLocations.length} active'
                          : 'Tracking active',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      state.isTracking ? 'Live tracking on' : 'Tracking off',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: state.isTracking
                            ? AppTheme.successColor
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (_currentPosition != null) ...[
                const SizedBox(width: AppTheme.spacingSm),
                CustomButton(
                  text: 'Ping',
                  onPressed: _pingLocation,
                  variant: CustomButtonVariant.outline,
                  size: CustomButtonSize.small,
                  icon: Icons.pin_drop,
                ),
                const SizedBox(width: AppTheme.spacingSm),
              ],
              CustomButton(
                text: state.isTracking ? 'Stop' : 'Track',
                onPressed: _toggleTracking,
                variant: state.isTracking
                    ? CustomButtonVariant.error
                    : CustomButtonVariant.primary,
                size: CustomButtonSize.small,
                icon: state.isTracking ? Icons.stop : Icons.play_arrow,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPingInfo(BuildContext context, LocationPing ping) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarWidget(
                  name: ping.employeeName,
                  size: AvatarSize.medium,
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Text(
                    ping.employeeName,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingLg),
            CustomCard(
              variant: CustomCardVariant.outlined,
              child: Column(
                children: [
                  _buildInfoRow('Employee ID', ping.employeeId),
                  _buildInfoRow('Latitude', ping.latitude.toStringAsFixed(6)),
                  _buildInfoRow('Longitude', ping.longitude.toStringAsFixed(6)),
                  _buildInfoRow(
                      'Accuracy', '${ping.accuracy.toStringAsFixed(1)}m'),
                  _buildInfoRow('Last Updated',
                      DateFormat('h:mm a').format(ping.timestamp)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
