import 'package:emp_manage_system/screens/commons/welcome_screens/Screens/Page2.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/screens/Page1.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/screens/Page3.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/screens/Page4.dart';
import 'package:emp_manage_system/screens/commons/welcome_screens/screens/Page5.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class WelcomeScreen extends StatelessWidget {
  WelcomeScreen({super.key});

  final _controller = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            children: const [
              Page1(),
              Page2(),
              Page3(),
              Page4(),
              Page5(),
            ],
          ),
          Positioned(
            bottom: 16,
            right: 0,
            left: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: _controller,
                count: 5,
                effect: ExpandingDotsEffect(
                  activeDotColor: Colors.amber,
                  dotColor: Colors.deepPurple.shade100,
                  dotHeight: 10,
                  dotWidth: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}