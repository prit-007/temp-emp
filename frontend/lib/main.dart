import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/theme/app_theme.dart';
import 'package:emp_manage_system/core/services/error_handler.dart';
import 'package:emp_manage_system/core/widgets/error_boundary.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/presentation/screens/login_screen.dart';
import 'package:emp_manage_system/features/company/presentation/providers/company_provider.dart';
import 'package:emp_manage_system/features/company/presentation/screens/company_selection_screen.dart';
import 'package:emp_manage_system/features/dashboard/presentation/screens/role_based_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize error handler
  ErrorHandler().initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErrorBoundary(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EmployeePro',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(authStateProvider);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }
        return const CompanyGate();
      },
    );
  }
}

class CompanyGate extends ConsumerWidget {
  const CompanyGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCompany = ref.watch(selectedCompanyProvider);

    if (selectedCompany == null) {
      return const CompanySelectionScreen();
    }

    return const RoleBasedDashboard();
  }
}
