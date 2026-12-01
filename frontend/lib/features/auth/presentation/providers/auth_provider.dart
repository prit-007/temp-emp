import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';

final storageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(storage: ref.watch(storageProvider));
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(storageProvider), ref.watch(apiClientProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final FlutterSecureStorage storage;
  final ApiClient apiClient;

  AuthNotifier(this.storage, this.apiClient)
      : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final token = await storage.read(key: 'auth_token');
      final userJsonStr = await storage.read(key: 'user_data');
      if (token != null && userJsonStr != null) {
        final userJson = jsonDecode(userJsonStr) as Map<String, dynamic>;
        final user = User.fromJson(userJson);
        state = AsyncValue.data(user);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await apiClient.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });

      final data = response.data;
      final token = data['token'] as String;
      final userData = data['user'] as Map<String, dynamic>;

      await storage.write(key: 'auth_token', value: token);
      await storage.write(key: 'user_data', value: jsonEncode(userData));

      final user = User.fromJson(userData);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
  }) async {
    state = const AsyncValue.loading();
    try {
      await apiClient.post(ApiEndpoints.register, data: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'roles': role,
      });

      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'user_data');
    state = const AsyncValue.data(null);
  }
}
