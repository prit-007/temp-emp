import 'dart:async';

import 'package:emp_manage_system/screens/commons/widgets/punch_clock.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          PunchClock(
            onClockInOut: onClockInOut,
            onBreak: onBreak,
          ),
          const SizedBox(height: 40),
          Container(
            color: Color(0xFF6C16C7),
            height: 40,
          ),
          Container(
            color: Colors.deepPurple,
            height: 40,
          ),
          Container(
            color: Colors.deepPurpleAccent,
            height: 40,
          ),
          Container(
            child: Icon(Icons.construction_outlined, size: 300),
          ),
        ],
      ),
    );
  }
}
