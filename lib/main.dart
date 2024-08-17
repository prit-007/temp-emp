import 'package:emp_manage_system/assets/theme/custom_theme.dart';
import 'package:emp_manage_system/screens/admin/admin_dashboard/admin_dashboard_page.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/WelcomePage.dart';
import 'package:emp_manage_system/screens/user/employee_dashboard/employee_dashboard.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EmployeePro',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      // Define the animation curve
      themeAnimationCurve: Curves.easeInOut,
      // Define the animation duration
      themeAnimationDuration: const Duration(milliseconds: 300),
      home: SafeArea(
        child:  AdminDashboard(),
      ),
    );
  }
}