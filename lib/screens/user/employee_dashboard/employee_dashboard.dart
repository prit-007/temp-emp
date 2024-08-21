import 'dart:async';

import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:awesome_bottom_bar/widgets/inspired/inspired.dart';
import 'package:flutter/material.dart';
import 'package:emp_manage_system/screens/commons/widgets/punch_clock.dart'; // Make sure to import your PunchClock and TimeCard

const List<TabItem> items = [
  TabItem(
    icon: Icons.home,
    title: 'Home',
  ),
  TabItem(
    icon: Icons.search_sharp,
    title: 'Shop',
  ),
  TabItem(
    icon: Icons.favorite_border,
    title: 'Wishlist',
  ),
  TabItem(
    icon: Icons.shopping_cart_outlined,
    title: 'Cart',
  ),
  TabItem(
    icon: Icons.account_box,
    title: 'profile',
  ),
];

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({
    Key? key,
  }) : super(key: key);

  @override
  _EmployeeDashboardState createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  int visit = 0;
  bool isClockedIn = false;
  bool isOnBreak = false;
  DateTime? clockInTime;
  DateTime? breakStartTime;
  DateTime? clockOutTime;
  Duration totalBreakDuration = Duration.zero;
  Duration liveDuration = Duration.zero;
  String liveTimeString = '00:00:00';
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning, User';
    } else if (hour < 17) {
      return 'Good Afternoon, User';
    } else {
      return 'Good Evening, User';
    }
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (isClockedIn && !isOnBreak) {
          liveDuration =
              DateTime.now().difference(clockInTime!) - totalBreakDuration;
          liveTimeString = formatDuration(liveDuration);
        }
      });
    });
  }

  void stopTimer() {
    timer?.cancel();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  void onClockInOut(bool currentStatus) {
    setState(() {
      if (!currentStatus) {
        isClockedIn = false;
        clockOutTime = DateTime.now();
        stopTimer();
        final workingDuration = liveDuration - totalBreakDuration;
        // Handle clock out actions here, if needed
      } else {
        isClockedIn = true;
        clockInTime = DateTime.now();
        isOnBreak = false;
        totalBreakDuration = Duration.zero;
        liveDuration = Duration.zero;
        startTimer();
      }
    });
  }

  void onBreak(bool currentStatus) {
    setState(() {
      if (currentStatus) {
        isOnBreak = false;
        totalBreakDuration += DateTime.now().difference(breakStartTime!);
        startTimer();
      } else {
        isOnBreak = true;
        breakStartTime = DateTime.now();
        stopTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CircleAvatar(
          child: Text("A"),
          backgroundColor: Colors.amberAccent,
          foregroundColor: Colors.deepPurpleAccent,
        ),
        elevation: 5,
        title: Text(getGreeting()),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            PunchClock(
              onClockInOut: onClockInOut,
              onBreak: onBreak,
            ),
            const SizedBox(height: 40),
            Container(
              child: Icon(Icons.construction_outlined, size: 300),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        child: BottomBarInspiredOutside(
          items: items,
          backgroundColor: Colors.deepPurpleAccent,
          color: Colors.yellowAccent,
          colorSelected: Colors.yellow,
          indexSelected: visit,
          onTap: (int index) => setState(() {
            visit = index;
          }),
          top: -35,
          isAnimated: true,
          animated: true,
          itemStyle: ItemStyle.circle,
          chipStyle: const ChipStyle(
            notchSmoothness: NotchSmoothness.smoothEdge,
            background: Colors.deepPurple,
          ),
        ),
      ),
    );
  }
}
