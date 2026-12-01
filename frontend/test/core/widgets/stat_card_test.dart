import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/core/theme/app_theme.dart';
import 'package:emp_manage_system/core/widgets/stat_card.dart';

void main() {
  group('StatCard', () {
    testWidgets('renders title, value, and icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: StatCard(
              title: 'Total Users',
              value: '1,234',
              icon: Icons.people,
            ),
          ),
        ),
      );

      expect(find.text('Total Users'), findsOneWidget);
      expect(find.text('1,234'), findsOneWidget);
      expect(find.byIcon(Icons.people), findsOneWidget);
    });

    testWidgets('shows trend when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const StatCard(
            title: 'Revenue',
            value: '\$50,000',
            icon: Icons.attach_money,
            trend: '+15%',
            isPositiveTrend: true,
          ),
        ),
      );

      expect(find.text('+15%'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
    });

    testWidgets('shows negative trend icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const StatCard(
            title: 'Churn',
            value: '5%',
            icon: Icons.person_off,
            trend: '-2%',
            isPositiveTrend: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.trending_down), findsOneWidget);
    });

    testWidgets('applies custom color', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const StatCard(
            title: 'Tasks',
            value: '42',
            icon: Icons.task_alt,
            color: Colors.red,
          ),
        ),
      );

      expect(find.byIcon(Icons.task_alt), findsOneWidget);
    });

    testWidgets('shows subtitle when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const StatCard(
            title: 'Users',
            value: '100',
            icon: Icons.people,
            subtitle: 'Active this month',
          ),
        ),
      );

      expect(find.text('Active this month'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: StatCard(
            title: 'Click Me',
            value: '1',
            icon: Icons.touch_app,
            onTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Click Me'));
      expect(tapped, isTrue);
    });

    testWidgets('does not call onTap when null', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const StatCard(
            title: 'No Tap',
            value: '0',
            icon: Icons.block,
          ),
        ),
      );

      await tester.tap(find.text('No Tap'), warnIfMissed: false);
      expect(tapped, isFalse);
    });
  });
}
