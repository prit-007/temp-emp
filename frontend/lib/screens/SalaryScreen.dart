import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class SalaryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          // padding: EdgeInsets.all(16),
          // padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopSection(),
              // SizedBox(height: 36),
              SalaryBreakdownChart(),
              SizedBox(height: 36),
              _DetailsSection(),
              SizedBox(height: 16),
              _GetStartedButton(),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: EdgeInsets.zero,
      padding: EdgeInsets.fromLTRB(0, 0, 0, 30),
      decoration: BoxDecoration(
        color:
            Color.fromARGB(255, 114, 9, 183), // Set the background color here
        // borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(Icons.search),
                onPressed: () {},
              ),
            ],
          ),
          Text(
            'My Salary',
            style: TextStyle(
                fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NILAY, \ Role : ToSleep',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                      Text(
                        '\$000,000.00',
                        style: TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(255, 209, 215, 217)),
                      ),
                      Text(
                        'Starts 1/13/2077, pays Miniutly',
                        style: TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(255, 209, 215, 217)),
                      ),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text('View Details',
                    style:
                        TextStyle(color: Color.fromARGB(255, 209, 215, 217))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      // decoration: BoxDecoration(
      //   color: Colors.grey[200], // Set the background color here
      //   borderRadius: BorderRadius.circular(10),
      // ),
      child: Column(
        children: [
          Text(
            'Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          _DetailItem(
            title: 'Basic Salary',
            subtitle: '70%',
            amount: '\$000,000.00',
          ),
          _DetailItem(
            title: 'Tax Deduction',
            subtitle: '20%',
            amount: '\$000.00',
          ),
          _DetailItem(
            title: 'Provisional Fund',
            subtitle: '5%',
            amount: '\$000.00',
          ),
          _DetailItem(
            title: 'Leave Deduction',
            subtitle: '5%',
            amount: '\$000.00',
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;

  _DetailItem(
      {required this.title, required this.subtitle, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _GetStartedButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: () {},
        child: Text('\$\$',
            style: TextStyle(
              color: Color.fromARGB(255, 114, 9, 183),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            )),
      ),
    );
  }
}

double radians(double degrees) {
  return degrees * pi / 180;
}

class SalaryBreakdownChart extends StatelessWidget {
  final double _chartSize = 200;
  final double _chartThickness = 20;

  final List<SalaryComponent> _salaryComponents = [
    SalaryComponent(
      name: 'Tax Deductions',
      percentage: 0.10,
      color: Color.fromARGB(255, 255, 153, 200),
    ),
    SalaryComponent(
      name: 'PF Deductions',
      percentage: 0.12,
      color: Color.fromARGB(255, 208, 244, 222),
    ),
    SalaryComponent(
      name: 'Leave Deductions',
      percentage: 0.05,
      color: Color.fromARGB(255, 252, 246, 189),
    ),
    SalaryComponent(
      name: 'Other Deductions',
      percentage: 0.03,
      color: Color.fromARGB(255, 169, 222, 249),
    ),
    SalaryComponent(
      name: 'Basic Salary',
      percentage: 0.70,
      color: Colors.lightBlue,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(0, 50, 0, 30),
      margin: EdgeInsets.fromLTRB(0, 0, 0, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Color.fromARGB(255, 253, 249, 254),
            Color.fromARGB(255, 228, 193, 249),
            Color.fromARGB(255, 116, 20, 180),
          ],
        ), // Set the background color here
        // borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: _chartSize,
              height: _chartSize,
              child: CustomPaint(
                painter: DonutChartPainter(
                  chartSize: _chartSize,
                  chartThickness: _chartThickness,
                  salaryComponents: _salaryComponents,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SalaryComponent {
  final String name;
  final double percentage;
  final Color color;

  SalaryComponent({
    required this.name,
    required this.percentage,
    required this.color,
  });
}

class DonutChartPainter extends CustomPainter {
  final double chartSize;
  final double chartThickness;
  final List<SalaryComponent> salaryComponents;

  DonutChartPainter({
    required this.chartSize,
    required this.chartThickness,
    required this.salaryComponents,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = chartThickness;

    double startAngle = 0;
    for (final component in salaryComponents) {
      final sweepAngle = (component.percentage * 360);
      paint.color = component.color;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(chartSize / 2, chartSize / 2),
          width: chartSize,
          height: chartSize,
        ),
        startAngle * pi / 180,
        sweepAngle * pi / 180,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
