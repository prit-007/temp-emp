import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
    HapticFeedback.mediumImpact();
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
      HapticFeedback.lightImpact();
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

    HapticFeedback.mediumImpact();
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

      HapticFeedback.lightImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: AppTheme.spacingSm),
                Text('Location ping sent successfully'),
              ],
            ),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
          ),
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
    HapticFeedback.mediumImpact();
    final notifier = ref.read(locationTrackingProvider.notifier);
    final state = ref.read(locationTrackingProvider);

    if (state.isTracking) {
      notifier.stopTracking();
    } else {
      notifier.startTracking();
    }
  }

  void _centerOnMyLocation() {
    HapticFeedback.lightImpact();
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 15);
    }
  }

  void _showActiveLocationsSheet() {
    HapticFeedback.lightImpact();
    final state = ref.read(locationTrackingProvider);
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusXl),
          ),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.8,
          expand: false,
          builder: (_, controller) => Column(
            children: [
              const SizedBox(height: AppTheme.spacingMd),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingLg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingSm),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: const Icon(
                        Icons.people_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Team Members',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${state.activeLocations.length} online',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.activeLocations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_off_rounded,
                              size: 64,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: AppTheme.spacingMd),
                            Text(
                              'No active locations',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ).animate().fadeIn().scale(),
                      )
                    : ListView.separated(
                        controller: controller,
                        itemCount: state.activeLocations.length,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingLg,
                        ),
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.1),
                        ),
                        itemBuilder: (_, i) {
                          final ping = state.activeLocations[i];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: AppTheme.spacingXs,
                            ),
                            leading: AvatarWidget(
                              name: ping.employeeName,
                              size: AvatarSize.medium,
                            ),
                            title: Text(
                              ping.employeeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${ping.latitude.toStringAsFixed(4)}, ${ping.longitude.toStringAsFixed(4)}',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.spacingSm,
                                    vertical: AppTheme.spacing2xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.successColor
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.radiusSm,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.successColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(
                                          width: AppTheme.spacing2xs),
                                      Text(
                                        DateFormat('h:mm a')
                                            .format(ping.timestamp),
                                        style: const TextStyle(
                                          color: AppTheme.successColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spacing2xs),
                                Text(
                                  '${ping.accuracy.toStringAsFixed(0)}m',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.pop(context);
                              _mapController.move(
                                LatLng(ping.latitude, ping.longitude),
                                15,
                              );
                            },
                          )
                              .animate()
                              .fadeIn(delay: (50 * i).ms)
                              .slideX(begin: 0.2, end: 0);
                        },
                      ),
              ),
            ],
          ),
        ),
      ).animate().slideY(begin: 1, end: 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userState = ref.watch(authStateProvider);
    final activeLocationsAsync = ref.watch(activeLocationsProvider);
    final isManager =
        userState.value?.role == 'manager' || userState.value?.role == 'admin';
    final trackingState = ref.watch(locationTrackingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Location'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          if (trackingState.activeLocations.isNotEmpty)
            IconButton(
              icon: Badge(
                label: Text('${trackingState.activeLocations.length}'),
                backgroundColor: AppTheme.primaryColor,
                child: const Icon(Icons.people_rounded),
              ),
              onPressed: _showActiveLocationsSheet,
              tooltip: 'Active locations',
            ),
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: _getCurrentLocation,
            tooltip: 'Get my location',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.invalidate(activeLocationsProvider);
              _pingLocation();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoadingLocation
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppTheme.spacingLg),
                  Text(
                    'Getting your location...',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ).animate().fadeIn().scale(),
            )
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
            backgroundColor: theme.colorScheme.surface,
            elevation: 4,
            child: Icon(
              Icons.my_location_rounded,
              color: AppTheme.primaryColor,
            ),
            onPressed: _centerOnMyLocation,
          ).animate().fadeIn(delay: 100.ms).scale(),
          const SizedBox(height: AppTheme.spacingSm),
          if (_currentPosition != null)
            FloatingActionButton(
              heroTag: 'ping_location',
              mini: true,
              backgroundColor: AppTheme.primaryColor,
              elevation: 4,
              child: const Icon(Icons.pin_drop_rounded, color: Colors.white),
              onPressed: _pingLocation,
            ).animate().fadeIn(delay: 200.ms).scale(),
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
        width: 60,
        height: 60,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .fadeOut(duration: 2.seconds)
                .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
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
          width: 90,
          height: 50,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              _showPingInfo(context, ping);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingSm,
                vertical: AppTheme.spacingXs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing2xs),
                  Flexible(
                    child: Text(
                      ping.employeeName.split(' ').first,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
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
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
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
            horizontal: AppTheme.spacingLg,
            vertical: AppTheme.spacingMd,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingSm),
                decoration: BoxDecoration(
                  gradient: state.isTracking
                      ? AppTheme.successGradient
                      : LinearGradient(
                          colors: [
                            theme.colorScheme.surfaceContainerHighest,
                            theme.colorScheme.surfaceContainerHighest,
                          ],
                        ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(
                  state.isTracking
                      ? Icons.location_on_rounded
                      : Icons.location_off_rounded,
                  color:
                      state.isTracking ? Colors.white : AppTheme.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isTracking
                          ? 'Live Tracking Active'
                          : 'Tracking Inactive',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.activeLocations.isNotEmpty
                          ? '${state.activeLocations.length} team member${state.activeLocations.length == 1 ? '' : 's'} online'
                          : state.isTracking
                              ? 'Broadcasting your location'
                              : 'Start tracking to share location',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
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
                  icon: Icons.pin_drop_rounded,
                ),
                const SizedBox(width: AppTheme.spacingSm),
              ],
              CustomButton(
                text: state.isTracking ? 'Stop' : 'Start',
                onPressed: _toggleTracking,
                variant: state.isTracking
                    ? CustomButtonVariant.error
                    : CustomButtonVariant.primary,
                size: CustomButtonSize.small,
                icon: state.isTracking
                    ? Icons.stop_rounded
                    : Icons.play_arrow_rounded,
              ),
            ],
          ),
        ),
      ),
    ).animate().slideY(begin: 1, end: 0);
  }

  void _showPingInfo(BuildContext context, LocationPing ping) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusXl),
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Row(
              children: [
                AvatarWidget(
                  name: ping.employeeName,
                  size: AvatarSize.large,
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ping.employeeName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing2xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingSm,
                          vertical: AppTheme.spacing2xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppTheme.successColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing2xs),
                            const Text(
                              'Active',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXl),
            CustomCard(
              variant: CustomCardVariant.outlined,
              child: Column(
                children: [
                  _buildInfoRow(
                    'Employee ID',
                    ping.employeeId,
                    Icons.badge_rounded,
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  _buildInfoRow(
                    'Latitude',
                    ping.latitude.toStringAsFixed(6),
                    Icons.location_on_rounded,
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  _buildInfoRow(
                    'Longitude',
                    ping.longitude.toStringAsFixed(6),
                    Icons.location_on_rounded,
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  _buildInfoRow(
                    'Accuracy',
                    '${ping.accuracy.toStringAsFixed(1)}m',
                    Icons.gps_fixed_rounded,
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  _buildInfoRow(
                    'Last Updated',
                    DateFormat('MMM dd, h:mm a').format(ping.timestamp),
                    Icons.access_time_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            CustomButton(
              text: 'View on Map',
              onPressed: () {
                HapticFeedback.selectionClick();
                Navigator.pop(context);
                _mapController.move(
                  LatLng(ping.latitude, ping.longitude),
                  16,
                );
              },
              variant: CustomButtonVariant.primary,
              icon: Icons.map_rounded,
              isFullWidth: true,
            ),
          ],
        ),
      ).animate().slideY(begin: 1, end: 0),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingXs),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
