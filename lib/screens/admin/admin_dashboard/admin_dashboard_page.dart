import 'package:emp_manage_system/screens/SalaryScreen.dart';
import 'package:emp_manage_system/screens/admin/employee_list/employee_list_page.dart';
import 'package:emp_manage_system/screens/commons/widgets/time_card_widget.dart';
// import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboard> {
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
      return 'Good Morning, Admin';
    } else if (hour < 17) {
      return 'Good Afternoon, Admin';
    } else {
      return 'Good Evening, Admin';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(getGreeting()),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_active),
            onPressed: () {
              // Show the notification
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'The Heaven of Administrators',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            _buildClockInClockOutWidget(),
            const SizedBox(height: 40),
            Text(
              "Quick Links",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              children: [
                _buildDashboardCard(
                  icon: Icons.person,
                  title: 'Employee List',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EmployeeListPage(),
                      ),
                    );
                  },
                ),
                _buildDashboardCard(
                  icon: Icons.temple_hindu,
                  title: 'Department List',
                  color: Colors.cyanAccent,
                  onTap: () {
                    // Navigate to Employee List page
                  },
                ),
                _buildDashboardCard(
                  icon: Icons.request_page,
                  title: 'Leave Requests',
                  color: Colors.orange,
                  onTap: () {
                    // Navigate to Leave Requests page
                  },
                ),
                _buildDashboardCard(
                  icon: Icons.add_task,
                  title: 'Assigned Tasks',
                  color: Colors.purpleAccent,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SalaryScreen()));
                    // Navigate to Assigned Tasks page
                  },
                ),
                _buildDashboardCard(
                  icon: Icons.notification_add,
                  title: 'Send Notifications',
                  color: Colors.pinkAccent,
                  onTap: () {
                    // Navigate to Send Notifications page
                  },
                ),
                _buildDashboardCard(
                  icon: Icons.chat_rounded,
                  title: 'Chat',
                  color: Colors.greenAccent,
                  onTap: () {
                    // Navigate to Employee List page
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            _buildRecentActivityList(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      elevation: 5,
      child: ListView(
        children: [
          const UserAccountsDrawerHeader(
            accountName: Text('Admin Name'),
            accountEmail: Text('admin@example.com'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.amber,
              child: Text('A', style: TextStyle(fontSize: 40.0)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Version 1.0', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _buildClockInClockOutWidget() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor:
                  isClockedIn ? Colors.redAccent : Colors.lightGreen,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(20),
              shadowColor: Colors.grey.withOpacity(0.5),
              elevation: 10,
            ),
            onPressed: () {
              setState(() {
                if (isClockedIn) {
                  isClockedIn = false;
                  clockOutTime = DateTime.now();
                  stopTimer();
                  final workingDuration = liveDuration - totalBreakDuration;
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Work Summary'),
                      content: Text(
                        'Total working time: ${workingDuration.inHours} hours and ${workingDuration.inMinutes.remainder(60)} minutes',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                } else {
                  isClockedIn = true;
                  clockInTime = DateTime.now();
                  isOnBreak = false;
                  totalBreakDuration = Duration.zero;
                  liveDuration = Duration.zero;
                  startTimer();
                }
              });
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isClockedIn ? Icons.punch_clock_rounded : Icons.timer_rounded,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  isClockedIn ? 'Clock Out' : 'Clock In',
                  style: const TextStyle(fontSize: 24),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        TimeCardWidget(
          lastClockInTime: clockInTime,
          lastClockOutTime: clockOutTime,
          liveDuration: liveDuration,
          isClockedIn: isClockedIn,
        ),
        const SizedBox(height: 20),
        if (isClockedIn)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              backgroundColor: Colors.orangeAccent,
            ),
            icon: Icon(
                isOnBreak ? Icons.pause_circle_filled : Icons.play_circle_fill),
            label: Text(isOnBreak ? 'End Break' : 'Take a Break',
                style: TextStyle(color: Colors.white)),
            onPressed: () {
              setState(() {
                if (isOnBreak) {
                  isOnBreak = false;
                  totalBreakDuration +=
                      DateTime.now().difference(breakStartTime!);
                  startTimer();
                } else {
                  isOnBreak = true;
                  breakStartTime = DateTime.now();
                  stopTimer();
                }
              });
            },
          ),
      ],
    );
  }

  Widget _buildDashboardCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        splashColor: Colors.deepPurpleAccent,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(5.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivityList() {
    return Column(
      children: [
        ListTile(
          leading: Icon(Icons.check_circle, color: Colors.green),
          title: Text('Product added successfully.'),
          subtitle: Text('2 hours ago'),
        ),
        ListTile(
          leading: Icon(Icons.edit, color: Colors.blue),
          title: Text('Product details updated.'),
          subtitle: Text('5 hours ago'),
        ),
        ListTile(
          leading: Icon(Icons.delete, color: Colors.red),
          title: Text('Product deleted.'),
          subtitle: Text('1 day ago'),
        ),
      ],
    );
  }
}
