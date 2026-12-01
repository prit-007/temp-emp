import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/location_ping.dart';

class BackgroundLocationService {
  static const String _locationPingIntervalKey = 'location_ping_interval';
  static const String _batteryModEnabledKey = 'battery_mode_enabled';
  static const String _lastLocationKey = 'last_location_json';
  static const Duration _defaultInterval = Duration(minutes: 5);
  static const Duration _batteryModeInterval = Duration(minutes: 30);

  final Logger _logger = Logger();
  late SharedPreferences _prefs;
  Timer? _timer;
  bool _batteryModeEnabled = false;
  List<LocationPing> _pendingPings = [];

  /// Initialize the background location service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _batteryModeEnabled = _prefs.getBool(_batteryModEnabledKey) ?? false;

    _logger.i('BackgroundLocationService initialized');
    await _requestLocationPermission();
  }

  /// Request location permission from user
  Future<bool> _requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        return requested == LocationPermission.whileInUse ||
            requested == LocationPermission.always;
      }
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      _logger.e('Permission request failed: $e');
      return false;
    }
  }

  /// Start periodic location pinging
  Future<void> startLocationTracking(
      Function(LocationPing) onLocationUpdate) async {
    final hasPermission = await _requestLocationPermission();
    if (!hasPermission) {
      _logger.e('Location permission denied, cannot start tracking');
      return;
    }

    final interval =
        _batteryModeEnabled ? _batteryModeInterval : _defaultInterval;
    _logger.i('Starting location tracking with interval: $interval');

    // Immediate first ping
    await _pingLocation(onLocationUpdate);

    // Setup periodic pings
    _timer = Timer.periodic(interval, (_) async {
      await _pingLocation(onLocationUpdate);
    });
  }

  /// Stop location tracking
  void stopLocationTracking() {
    _timer?.cancel();
    _timer = null;
    _logger.i('Location tracking stopped');
  }

  /// Get current location and call the callback
  Future<void> _pingLocation(Function(LocationPing) onLocationUpdate) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      final ping = LocationPing(
        id: const Uuid().v4(),
        employeeId: 'current_user', // TODO: Get from auth provider
        employeeName: 'Current User', // TODO: Get from auth provider
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: DateTime.now(),
      );

      // Cache the location
      await _cacheLocation(ping);

      // Call the callback with the new location
      onLocationUpdate(ping);

      _logger.d('Location ping: ${ping.latitude}, ${ping.longitude}');
    } catch (e) {
      _logger.e('Failed to get location: $e');
      // Could queue this for retry later
    }
  }

  /// Cache location to persistent storage
  Future<void> _cacheLocation(LocationPing ping) async {
    try {
      final json = ping.toJson();
      await _prefs.setString(_lastLocationKey, json.toString());
    } catch (e) {
      _logger.e('Failed to cache location: $e');
    }
  }

  /// Get last cached location
  Future<LocationPing?> getLastCachedLocation() async {
    try {
      final jsonStr = _prefs.getString(_lastLocationKey);
      if (jsonStr == null) return null;

      // Parse would happen here with actual implementation
      return null;
    } catch (e) {
      _logger.e('Failed to get cached location: $e');
      return null;
    }
  }

  /// Enable or disable battery saver mode
  Future<void> setBatterySaverMode(bool enabled) async {
    _batteryModeEnabled = enabled;
    await _prefs.setBool(_batteryModEnabledKey, enabled);

    final interval = enabled ? _batteryModeInterval : _defaultInterval;
    _logger.i('Battery saver mode: $enabled (interval: $interval)');

    // Restart tracking with new interval
    stopLocationTracking();
    // Note: Need to keep reference to callback for restart
  }

  /// Check if battery saver mode is enabled
  bool isBatterySaverEnabled() => _batteryModeEnabled;

  /// Get pending pings that failed to send
  List<LocationPing> getPendingPings() => List.unmodifiable(_pendingPings);

  /// Add a ping to pending list for retry
  void addPendingPing(LocationPing ping) {
    _pendingPings.add(ping);
    _logger.d('Added pending ping, total pending: ${_pendingPings.length}');
  }

  /// Clear pending pings after successful send
  void clearPendingPings() {
    _pendingPings.clear();
    _logger.d('Cleared all pending pings');
  }

  /// Get current tracking status
  Future<bool> get isTracking async => _timer != null;

  /// Cleanup resources
  void dispose() {
    _timer?.cancel();
    _logger.i('BackgroundLocationService disposed');
  }
}
