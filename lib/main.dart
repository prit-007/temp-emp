import 'package:emp_manage_system/assets/theme/custom_theme.dart';
import 'package:emp_manage_system/screens/admin/add_employee_file/employee_file_pick.dart';
import 'package:emp_manage_system/screens/admin/admin_dashboard/admin_dashboard_page.dart';
import 'package:emp_manage_system/screens/admin/employee_list/employee_list_page.dart';
import 'package:emp_manage_system/screens/admin/warning_page/warning_page.dart';
import 'package:emp_manage_system/screens/commons/kanban_task/kanban_board.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/WelcomePage.dart';
import 'package:emp_manage_system/screens/user/employee_dashboard/employee_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
      // darkTheme: darkTheme,
      // themeMode: ThemeMode.system,
      // Define the animation curve
      // themeAnimationCurve: Curves.easeInOutQuad,
      // Define the animation duration
      // themeAnimationDuration: const Duration(milliseconds: 300),
      home: SafeArea(
        child: KanbanBoardPage(),
      ),
    );
  }
}