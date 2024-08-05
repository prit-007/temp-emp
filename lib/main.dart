import 'package:emp_manage_system/assets/theme/custom_theme.dart';
import 'package:emp_manage_system/screens/WelcomePage.dart';
import 'package:emp_manage_system/screens/commons/attendance/attendance_page.dart';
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
        child: AttendancePage(
          key: super.key,
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
  });

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Container(),
    );
  }
}
