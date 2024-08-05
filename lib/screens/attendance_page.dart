import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  DateTime _selectedDate = DateTime.now();
  late DateTime _currentWeekStart;
  late DateTime _currentMonthStart;
  int _currentView = 0;
  Map<DateTime, Map<String, DateTime?>> _attendance = {};
  final DateTime regularStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 8, 0);
  final DateTime regularEnd = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 18, 0);
  final DateTime allowedStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 7, 0);
  final DateTime allowedEnd = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 20, 0);

  @override
  void initState() {
    super.initState();
    _currentWeekStart = getMondayOfCurrentWeek(DateTime.now());
    _currentMonthStart = DateTime(DateTime.now().year, DateTime.now().month, 1);
    generateAttendanceData();
  }

  DateTime getMondayOfCurrentWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void goToPreviousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(Duration(days: 7));
    });
  }

  void goToNextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(Duration(days: 7));
    });
  }

  void goToPreviousMonth() {
    setState(() {
      _currentMonthStart = DateTime(_currentMonthStart.year, _currentMonthStart.month - 1, 1);
    });
  }

  void goToNextMonth() {
    setState(() {
      _currentMonthStart = DateTime(_currentMonthStart.year, _currentMonthStart.month + 1, 1);
    });
  }

  Duration calculateWorkingHours(DateTime? start, DateTime? end, DateTime? breakStart, DateTime? breakEnd) {
    if (start == null || end == null || breakStart == null || breakEnd == null) {
      return Duration.zero;
    }
    final totalWork = end.difference(start);
    final breakTime = breakEnd.difference(breakStart);
    return totalWork - breakTime;
  }

  void generateAttendanceData() {
    DateTime start = DateTime(DateTime.now().year, DateTime.now().month, 1);
    DateTime end = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

    for (int i = 0; i <= end.difference(start).inDays; i++) {
      DateTime date = start.add(Duration(days: i));

      // Randomly generate start and end times
      DateTime startTime = DateTime(date.year, date.month, date.day, 9, 0);
      DateTime endTime = DateTime(date.year, date.month, date.day, 17, 0);

      // Randomly generate break times
      DateTime breakStart = DateTime(date.year, date.month, date.day, 12, 0);
      DateTime breakEnd = DateTime(date.year, date.month, date.day, 13, 0);

      _attendance[date] = {
        'start': startTime,
        'end': endTime,
        'breakStart': breakStart,
        'breakEnd': breakEnd,
      };
    }
  }

  String getWorkingStatus(Duration workingHours) {
    final regularWorkingHours = regularEnd.difference(regularStart);
    if (workingHours < regularWorkingHours) {
      final difference = regularWorkingHours - workingHours;
      if (difference.inMinutes <= 15) {
        return "Full Day";
      } else {
        return "Half Day";
      }
    } else {
      return "Full Day";
    }
  }

  Widget buildWeeklyAttendanceView() {
    DateTime today = DateTime.now();
    DateTime startOfWeek = _currentWeekStart;
    List<DateTime> weekDates = List.generate(7, (index) => startOfWeek.add(Duration(days: index)));

    final selectedAttendance = _attendance[_selectedDate] ?? {
      "start": DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 9, 0),
      "end": DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 17, 0),
      "breakStart": DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 13, 0),
      "breakEnd": DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 13, 30),
    };

    final workingHours = calculateWorkingHours(
      selectedAttendance["start"],
      selectedAttendance["end"],
      selectedAttendance["breakStart"],
      selectedAttendance["breakEnd"],
    );

    final overtimeBefore = selectedAttendance["start"]!.isBefore(regularStart)
        ? regularStart.difference(selectedAttendance["start"]!)
        : Duration.zero;

    final overtimeAfter = selectedAttendance["end"]!.isAfter(regularEnd)
        ? selectedAttendance["end"]!.difference(regularEnd)
        : Duration.zero;

    final totalOvertime = overtimeBefore + overtimeAfter;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Text(
            today.weekday == _selectedDate.weekday
                ? "Today is ${DateFormat('EEEE').format(_selectedDate)}"
                : DateFormat('EEEE').format(_selectedDate),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(CupertinoIcons.arrow_left),
              onPressed: goToPreviousWeek,
            ),
            Text(
              'Week of ${startOfWeek.day}/${startOfWeek.month}/${startOfWeek.year}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward),
              onPressed: goToNextWeek,
            ),
          ],
        ),
        Container(
          height: MediaQuery.of(context).size.height / 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: weekDates.map((date) {
              bool isSelected = date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;
              bool isToday = date.year == today.year &&
                  date.month == today.month &&
                  date.day == today.day;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = DateTime(date.year, date.month, date.day);
                  });
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  width: isSelected ? MediaQuery.of(context).size.width / 4 : MediaQuery.of(context).size.width / 8,
                  height: isSelected ? MediaQuery.of(context).size.height / 6 : MediaQuery.of(context).size.height / 8,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.purple : (isToday ? Colors.blueAccent : Colors.white30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E').format(date),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: isSelected ? 20 : 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: isSelected ? 40 : 18,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w700,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(date),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: isSelected ? 20 : 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Text(
            'Working Status: ${getWorkingStatus(workingHours)}',
            style: TextStyle(fontSize: 20),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            'Total working hours: ${workingHours.inHours} hours ${workingHours.inMinutes.remainder(60)} minutes',
            style: TextStyle(fontSize: 18),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            'Total overtime: ${totalOvertime.inHours} hours ${totalOvertime.inMinutes.remainder(60)} minutes',
            style: TextStyle(fontSize: 18),
          ),
        ),
      ],
    );
  }

  Widget buildMonthlyAttendanceView() {
    DateTime today = DateTime.now();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Text(
            'Today is ${DateFormat('EEEE').format(_selectedDate)}',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(CupertinoIcons.arrow_left),
              onPressed: goToPreviousMonth,
            ),
            Text(
              '${DateFormat('MMMM yyyy').format(_currentMonthStart)}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward),
              onPressed: goToNextMonth,
            ),
          ],
        ),
        TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _currentMonthStart,
          calendarFormat: CalendarFormat.month,
          selectedDayPredicate: (day) {
            return isSameDay(_selectedDate, day);
          },
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDate = selectedDay;
              _currentMonthStart = focusedDay;
            });
          },
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, date, _) {
              final attendance = _attendance[date];
              Color backgroundColor;
              if (attendance == null) {
                backgroundColor = Colors.redAccent ; // Absent
              } else {
                backgroundColor = Colors.green; // Present
              }

              if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
                backgroundColor = Colors.yellow; // Holiday
              }

              bool isSelected = date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;
              bool isToday = date.year == today.year &&
                  date.month == today.month &&
                  date.day == today.day;

              return Container(
                margin: const EdgeInsets.all(4.0),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.purple : (isToday ? Colors.blueAccent : backgroundColor),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Center(
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
              });
            },
            child: Text(
              "Today",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child:CupertinoSlidingSegmentedControl<int>(
              children: const {
                0: Text('Weekly'),
                1: Text('Monthly'),
              },
              groupValue: _currentView,
              onValueChanged: (value) {
                setState(() {
                  _currentView = value ?? 0;
                });
              },
            ),
          ),
          Expanded(
            child: _currentView == 0 ? buildWeeklyAttendanceView() : buildMonthlyAttendanceView(),
          ),
        ],
      ),
    );
  }
}
