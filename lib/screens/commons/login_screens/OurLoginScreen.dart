import 'package:flutter/material.dart';

class Ourloginscreen extends StatelessWidget {
  const Ourloginscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF1C1C1C)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    "Welcome Back!",
                    style: TextStyle(
                      fontSize: 25,
                    ),
                  ),
                  SizedBox(width: 8.0),
                  Icon(
                    Icons.waving_hand,
                    size: 25,
                  ),
                ],
              ),
              SizedBox(height: 8.0),
              Text("Login and manage your HR tasks with ease"),
              SizedBox(height: 32.0),
              Text(
                "Email",
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 8.0),
            ],
          ),
        ),
      ),
    );
  }
}
