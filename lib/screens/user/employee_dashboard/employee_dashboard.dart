import 'dart:async';

import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:awesome_bottom_bar/widgets/inspired/inspired.dart';
import 'package:emp_manage_system/screens/user/apply_leave.dart';
import 'package:emp_manage_system/screens/user/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:emp_manage_system/screens/commons/widgets/punch_clock.dart'; // Make sure to import your PunchClock and TimeCard

const List<TabItem> items = [
  TabItem(
    icon: Icons.home,
    title: 'Home',
  ),
  TabItem(
    icon: Icons.sticky_note_2,
    title: 'Apply Leave',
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
  final tabs = [
    HomePage(),
    ApplyLeave(),
    Placeholder(),
    Placeholder(),
    Placeholder(),
  ];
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
      body: tabs[visit],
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
