import 'package:flutter/material.dart';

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
  }){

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Last Clock-In:\n ${lastClockInTime != null ? lastClockInTime!.toLocal().toString().split(' ')[1] : 'N/A'}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),
                Text(
                  'Last Clock-Out:\n ${lastClockOutTime != null ? lastClockOutTime!.toLocal().toString().split(' ')[1] : 'N/A'}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Text(
              isClockedIn
                  ? 'Working Time: ${liveDuration.inHours}:${liveDuration.inMinutes.remainder(60)}:${liveDuration.inSeconds.remainder(60)}'
                  : 'Clocked Out',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
