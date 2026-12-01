import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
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
    _tabController = TabController(length: 2, vsync: this);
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
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('Attendance Manager'),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
              ),
              bottom: TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'Weekly', icon: Icon(Icons.view_week)),
                  Tab(text: 'Monthly', icon: Icon(Icons.calendar_month)),
                ],
                indicatorColor: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildWeeklyView(),
            // _buildMonthlyView(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            _selectedDate = DateTime.now();
          });
        },
        icon: Icon(Icons.today),
        label: Text('Today'),
      ),
    );
  }

  Widget _buildWeeklyView() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _buildWeekSelector(),
        ),
        SliverToBoxAdapter(
          child: _buildWeekDaysList(),
        ),
        SliverToBoxAdapter(
          child: _buildAttendanceDetails(),
        ),
      ],
    );
  }

  Widget _buildWeekSelector() {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios),
              onPressed: goToPreviousWeek,
            ),
            Column(
              children: [
                Text(
                  'Week of ${DateFormat('MMM d').format(_currentWeekStart)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${DateFormat('MMM d').format(_currentWeekStart)} - ${DateFormat('MMM d').format(_currentWeekStart.add(Duration(days: 6)))}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward_ios),
              onPressed: goToNextWeek,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDaysList() {
    return Container(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8),
        itemCount: 7,
        itemBuilder: (context, index) {
          DateTime date = _currentWeekStart.add(Duration(days: index));
          bool isSelected = isSameDay(date, _selectedDate);
          bool isToday = isSameDay(date, DateTime.now());

          return Card(
            color: isSelected
                ? Theme.of(context).primaryColor
                : isToday
                ? Theme.of(context).colorScheme.secondary
                : null,
            child: InkWell(
              onTap: () => setState(() => _selectedDate = date),
              child: Container(
                width: 80,
                padding: EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('EEE').format(date),
                      style: TextStyle(
                        color: isSelected || isToday ? Colors.white : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 24,
                        color: isSelected || isToday ? Colors.white : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAttendanceDetails() {
    // ... (implement attendance details with cards and better styling)
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(
              icon: Icons.access_time,
              title: 'Clock In',
              value: '09:00 AM',
            ),
            Divider(),
            _buildDetailRow(
              icon: Icons.access_time_filled,
              title: 'Clock Out',
              value: '06:00 PM',
            ),
            Divider(),
            _buildDetailRow(
              icon: Icons.timer,
              title: 'Working Hours',
              value: '8h 00m',
            ),
            // Add more details as needed
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
