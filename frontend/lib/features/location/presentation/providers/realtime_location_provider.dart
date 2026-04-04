import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../../data/models/location_ping.dart';
import '../../data/services/background_location_service.dart';
import '../../data/services/websocket_service.dart';

final Logger _logger = Logger();

// Provider for background location service
final backgroundLocationServiceProvider =
    Provider<BackgroundLocationService>((ref) {
  return BackgroundLocationService();
});

// Location tracking state
class LocationTrackingState {
  final LocationPing? myLocation;
  final List<LocationPing> activeLocations;
  final bool isTracking;
  final bool isRefreshing;
  final bool batterySaverMode;
  final DateTime? lastPingTime;
  final String? error;

  const LocationTrackingState({
    this.myLocation,
    this.activeLocations = const [],
    this.isTracking = false,
    this.isRefreshing = false,
    this.batterySaverMode = false,
    this.lastPingTime,
    this.error,
  });

  LocationTrackingState copyWith({
    LocationPing? myLocation,
    List<LocationPing>? activeLocations,
    bool? isTracking,
    bool? isRefreshing,
    bool? batterySaverMode,
    DateTime? lastPingTime,
    String? error,
  }) {
    return LocationTrackingState(
      myLocation: myLocation ?? this.myLocation,
      activeLocations: activeLocations ?? this.activeLocations,
      isTracking: isTracking ?? this.isTracking,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      batterySaverMode: batterySaverMode ?? this.batterySaverMode,
      lastPingTime: lastPingTime ?? this.lastPingTime,
      error: error ?? this.error,
    );
  }
}

// State notifier for location tracking
class LocationTrackingNotifier extends StateNotifier<LocationTrackingState> {
  final BackgroundLocationService _bgLocationService;
  WebSocketService? _wsService;
  StreamSubscription<LocationPing>? _wsLocationSubscription;

  LocationTrackingNotifier({
    required BackgroundLocationService bgLocationService,
  })  : _bgLocationService = bgLocationService,
        super(const LocationTrackingState());

  /// Initialize WebSocket connection
  Future<void> initWebSocket(
      {required String wsUrl, required String token}) async {
    _logger.i('Initializing WebSocket connection');
    _wsService = WebSocketService(url: wsUrl, token: token);

    try {
      await _wsService!.connect();

      // Listen to WebSocket location updates
      _wsLocationSubscription = _wsService!.locationUpdates.listen(
        (ping) {
          _logger
              .d('Received location update from WebSocket: ${ping.employeeId}');
          state = state.copyWith(
            activeLocations: [
              ...state.activeLocations
                  .where((p) => p.employeeId != ping.employeeId),
              ping,
            ],
          );
        },
        onError: (error) {
          _logger.e('WebSocket error: $error');
          state = state.copyWith(error: error.toString());
        },
      );
    } catch (e) {
      _logger.e('Failed to initialize WebSocket: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  /// Start location tracking
  Future<void> startTracking() async {
    _logger.i('Starting location tracking');
    state = state.copyWith(isTracking: true);

    try {
      await _bgLocationService.init();
      await _bgLocationService.startLocationTracking((ping) {
        _logger.d(
            'Background location update: ${ping.latitude}, ${ping.longitude}');

        // Send to server via WebSocket
        _wsService?.sendLocationUpdate(ping);

        // Update local state
        state = state.copyWith(
          myLocation: ping,
          lastPingTime: DateTime.now(),
        );
      });
    } catch (e) {
      _logger.e('Error starting location tracking: $e');
      state = state.copyWith(
        isTracking: false,
        error: e.toString(),
      );
    }
  }

  /// Stop location tracking
  Future<void> stopTracking() async {
    _logger.i('Stopping location tracking');
    _bgLocationService.stopLocationTracking();
    state = state.copyWith(isTracking: false);
  }

  /// Enable/disable battery saver mode
  Future<void> setBatterySaverMode(bool enabled) async {
    await _bgLocationService.setBatterySaverMode(enabled);
    state = state.copyWith(batterySaverMode: enabled);
  }

  /// Refresh active employee locations
  Future<void> refreshActiveLocations() async {
    _logger.d('Refreshing active locations');
    state = state.copyWith(isRefreshing: true);

    try {
      // WebSocket should already be streaming these automatically
      state = state.copyWith(isRefreshing: false);
    } catch (e) {
      _logger.e('Error refreshing locations: $e');
      state = state.copyWith(
        isRefreshing: false,
        error: e.toString(),
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Cleanup resources
  Future<void> dispose() async {
    await _wsLocationSubscription?.cancel();
    _bgLocationService.dispose();
    await _wsService?.disconnect();
    super.dispose();
  }
}

// Riverpod provider for location tracking
final locationTrackingProvider =
    StateNotifierProvider<LocationTrackingNotifier, LocationTrackingState>(
        (ref) {
  final bgService = ref.watch(backgroundLocationServiceProvider);
  return LocationTrackingNotifier(bgLocationService: bgService);
});
