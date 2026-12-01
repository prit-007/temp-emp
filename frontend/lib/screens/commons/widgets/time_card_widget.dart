import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimeCardWidget extends StatelessWidget {
  final DateTime? lastClockInTime;
  final DateTime? lastClockOutTime;
  final Duration liveDuration;
  final bool isClockedIn;

  TimeCardWidget({
    required this.lastClockInTime,
    required this.lastClockOutTime,
    required this.liveDuration,
    required this.isClockedIn,
  });

  String formatTime(DateTime? dateTime) {
    if (dateTime == null) return "--:--:-- --";
    return DateFormat('hh:mm:ss a').format(dateTime);
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last Clock-In:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  lastClockInTime != null ? formatTime(lastClockInTime) : 'N/A',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                Text(
                  'Last Clock-Out:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  lastClockOutTime != null ? formatTime(lastClockOutTime) : 'N/A',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isClockedIn
                      ? 'Working Time:'
                      : 'Status:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  isClockedIn
                      ? formatDuration(liveDuration)
                      : 'Clocked Out',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
