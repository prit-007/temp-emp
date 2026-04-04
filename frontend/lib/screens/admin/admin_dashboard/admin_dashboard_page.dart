import 'dart:async';

import 'package:emp_manage_system/screens/SalaryScreen.dart';
import 'package:emp_manage_system/screens/admin/employee_list/employee_list_page.dart';
import 'package:emp_manage_system/screens/commons/attendance/attendance_page.dart';
import 'package:emp_manage_system/screens/commons/widgets/punch_clock.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: RefreshIndicator(
        onRefresh: () async {
          // Implement refresh logic
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 32),
                _buildPunchClockSection(),
                const SizedBox(height: 40),
                _buildQuickLinksSection(),
                const SizedBox(height: 32),
                _buildRecentActivitySection(),
              ],
            ),
          ),
        ),
      ),
    );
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

  void onClockInOut(bool currentStatus) {
    setState(() {
      if (!currentStatus) {
        // Clock out
        isClockedIn = false;
        clockOutTime = DateTime.now();

        // Calculate working duration including breaks
        final workingDuration =
            DateTime.now().difference(clockInTime!) - totalBreakDuration;
        // Stop the timer
        stopTimer();

        // Show summary dialog
        showCupertinoDialog(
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
        // Clock in
        isClockedIn = true;
        clockInTime = DateTime.now();
        isOnBreak = false;
        totalBreakDuration = Duration.zero;
        liveDuration = Duration.zero;

        // Start the timer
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

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Theme.of(context).primaryColor,
      title: Text(
        getGreeting(),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_active),
          onPressed: () {
            // Show notifications
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to Admin Dashboard',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage your organization efficiently',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPunchClockSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Time Tracking',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            PunchClock(
              onClockInOut: onClockInOut,
              onBreak: onBreak,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLinksSection() {
    final quickLinks = [
      QuickLinkItem(
        icon: Icons.person,
        title: 'Employee List',
        color: Colors.blue,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EmployeeListPage()),
        ),
      ),
      QuickLinkItem(
        icon: Icons.calendar_month_sharp,
        title: 'Attendance',
        color: Colors.teal,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AttendancePage()),
        ),
      ),
      QuickLinkItem(
        icon: Icons.request_page,
        title: 'Leave Requests',
        color: Colors.orange,
        onTap: () {},
      ),
      QuickLinkItem(
        icon: Icons.add_task,
        title: 'Assigned Tasks',
        color: Colors.purple,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SalaryScreen()),
        ),
      ),
      QuickLinkItem(
        icon: Icons.notification_add,
        title: 'Send Notifications',
        color: Colors.pink,
        onTap: () {},
      ),
      QuickLinkItem(
        icon: Icons.chat_rounded,
        title: 'Chat',
        color: Colors.green,
        onTap: () {},
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Links',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.9,
          ),
          itemCount: quickLinks.length,
          itemBuilder: (context, index) {
            final item = quickLinks[index];
            return _buildQuickLinkCard(item);
          },
        ),
      ],
    );
  }

  Widget _buildQuickLinkCard(QuickLinkItem item) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                item.color.withOpacity(0.1),
                item.color.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: 32,
                color: item.color,
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: item.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              icon: Icons.check_circle,
              color: Colors.green,
              title: 'Product added successfully',
              time: '2 hours ago',
            ),
            _buildActivityItem(
              icon: Icons.edit,
              color: Colors.blue,
              title: 'Product details updated',
              time: '5 hours ago',
            ),
            _buildActivityItem(
              icon: Icons.delete,
              color: Colors.red,
              title: 'Product deleted',
              time: '1 day ago',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color color,
    required String title,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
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

class QuickLinkItem {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  QuickLinkItem({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });
}
