import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:emp_manage_system/features/leave/presentation/screens/leave_screen.dart';
import 'package:emp_manage_system/features/location/presentation/screens/location_screen.dart';
import 'package:emp_manage_system/features/profile/presentation/screens/profile_screen.dart';
import 'package:emp_manage_system/features/tasks/presentation/screens/task_screen.dart';
import 'package:emp_manage_system/features/payroll/presentation/screens/payroll_screen.dart';
import 'package:emp_manage_system/features/company/presentation/widgets/company_switcher.dart';
import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    AttendanceScreen(),
    LocationScreen(),
    TaskScreen(),
    LeaveScreen(),
    PayrollScreen(),
    ProfileScreen(),
  ];

  final List<TabItem> _tabs = const [
    TabItem(icon: Icons.home_outlined, title: 'Home'),
    TabItem(icon: Icons.location_on_outlined, title: 'Map'),
    TabItem(icon: Icons.task_outlined, title: 'Tasks'),
    TabItem(icon: Icons.event_busy_outlined, title: 'Leave'),
    TabItem(icon: Icons.payments_outlined, title: 'Payroll'),
    TabItem(icon: Icons.person_outline, title: 'Profile'),
  ];

  void _onTabChanged(int index) {
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const CompanySwitcher(),
        centerTitle: false,
        backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomBarDefault(
        items: _tabs,
        backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
        color: isDark ? AppTheme.textSecondary : AppTheme.textSecondary,
        colorSelected: AppTheme.primaryColor,
        indexSelected: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
