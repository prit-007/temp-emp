import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard"),
      ),
      drawer: Drawer(
        elevation: 5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Admin Name'),
                Text('Version 1.0'),
            ]),
            CircleAvatar(
              backgroundColor: Colors.amber,
            ),
            ListTile(autofocus: true,
              leading: Icon(CupertinoIcons.home,),
              title: Text('Home'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(CupertinoIcons.person),
              title: Text('Profile'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(CupertinoIcons.arrow_right_square_fill),
              title: Text('Logout'),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Text('Welcome to Admin Dashboard'),
          SizedBox(height: 20),
          Text('This is where you can manage your products'),
          SizedBox(height: 20),
          Text('Add, edit, or delete products here'),
        ],
      ),
    );
  }
}
