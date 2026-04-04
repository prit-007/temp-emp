import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    api: ref.watch(apiClientProvider),
    ref: ref,
  );
});

class SyncService {
  final ApiClient api;
  final Ref ref;
  Timer? _syncTimer;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isOnline = false;

  SyncService({required this.api, required this.ref});

  void startSync() {
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((result) {
      _isOnline = result != ConnectivityResult.none;
      if (_isOnline) {
        _performSync();
      }
    });

    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (_isOnline) {
        _performSync();
      }
    });
  }

  void stopSync() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
  }

  Future<void> _performSync() async {
    try {
      await _syncAttendance();
      await _syncLocation();
    } catch (e) {
      // ignore: avoid_print
      print('Sync error: $e');
    }
  }

  Future<void> _syncAttendance() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    try {
      await api.get(
        ApiEndpoints.attendanceSummary,
        queryParameters: {
          'employee_id': user.id,
          'date': DateTime.now().toIso8601String().split('T').first,
        },
      );
    } catch (e) {
      // ignore: avoid_print
      print('Attendance sync failed: $e');
    }
  }

  Future<void> _syncLocation() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    try {
      await api.get(ApiEndpoints.locationMy);
    } catch (e) {
      // ignore: avoid_print
      print('Location sync failed: $e');
    }
  }

  bool get isOnline => _isOnline;
}
