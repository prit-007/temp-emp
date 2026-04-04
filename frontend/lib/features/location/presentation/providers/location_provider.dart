import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/location/data/models/location_ping.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(ref.watch(apiClientProvider));
});

final myLocationProvider = FutureProvider<LocationPing?>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return service.getMyLocation();
});

final activeLocationsProvider = FutureProvider<List<LocationPing>>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return service.getAllActiveLocations();
});

final pingLocationProvider =
    FutureProvider.family<void, Map<String, dynamic>>((ref, data) async {
  final service = ref.watch(locationServiceProvider);
  await service.pingLocation(
    data['latitude'] as double,
    data['longitude'] as double,
    data['accuracy'] as double,
  );
  ref.invalidate(activeLocationsProvider);
});

class LocationService {
  final ApiClient api;

  LocationService(this.api);

  Future<void> pingLocation(
      double latitude, double longitude, double accuracy) async {
    await api.post(ApiEndpoints.locationPing, data: {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
    });
  }

  Future<LocationPing?> getMyLocation() async {
    final response = await api.get(ApiEndpoints.locationMy);
    if (response.data == null) return null;
    return LocationPing.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<List<LocationPing>> getAllActiveLocations() async {
    final response = await api.get(ApiEndpoints.activeLocations);
    final data = response.data as List;
    return data
        .map((e) => LocationPing.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<LocationPing>> getActiveLocations(
      List<String> employeeIds) async {
    final response = await api.post(ApiEndpoints.activeLocations, data: {
      'employee_ids': employeeIds,
    });
    final data = response.data as List;
    return data
        .map((e) => LocationPing.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<LocationPing>> getLocationHistory(
      String employeeId, DateTime since) async {
    final response = await api.get(
      '${ApiEndpoints.locationMy}/history/$employeeId',
      queryParameters: {'since': since.toIso8601String()},
    );
    final data = response.data as List;
    return data
        .map((e) => LocationPing.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
