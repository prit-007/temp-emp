import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/core/theme/app_theme.dart';
import 'package:emp_manage_system/core/widgets/custom_text_field.dart';

void main() {
  group('CustomTextField', () {
    testWidgets('renders label and hint', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Email',
              hint: 'Enter email',
            ),
          ),
        ),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Enter email'), findsOneWidget);
    });

    testWidgets('shows prefix icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Search',
              prefixIcon: Icons.search,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('validates input', (tester) async {
      String? errorText;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Scaffold(
            body: Form(
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Required',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'This field is required';
                      }
                      return null;
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final form =
                          Form.of(tester.element(find.text('Required')));
                      errorText = form.validate() ? null : 'Failed';
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(find.text('This field is required'), findsOneWidget);
    });

    testWidgets('accepts valid input', (tester) async {
      bool isValid = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Scaffold(
            body: Form(
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Email',
                    validator: (value) {
                      if (value != null && value.contains('@')) {
                        return null;
                      }
                      return 'Invalid email';
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final form = Form.of(tester.element(find.text('Email')));
                      isValid = form.validate();
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'test@example.com');
      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(isValid, isTrue);
    });

    testWidgets('calls onChanged', (tester) async {
      String? changedValue;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Scaffold(
            body: CustomTextField(
              label: 'Input',
              onChanged: (value) => changedValue = value,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Hello');
      expect(changedValue, 'Hello');
    });

    testWidgets('respects enabled state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Disabled',
              enabled: false,
            ),
          ),
        ),
      );

      final field = tester.widget<TextFormField>(find.byType(TextFormField));
      expect(field.enabled, isFalse);
    });

    testWidgets('shows helper text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Password',
              helperText: 'Must be at least 8 characters',
            ),
          ),
        ),
      );

      expect(find.text('Must be at least 8 characters'), findsOneWidget);
    });

    testWidgets('shows error text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Email',
              errorText: 'Invalid email format',
            ),
          ),
        ),
      );

      expect(find.text('Invalid email format'), findsOneWidget);
    });

    testWidgets('obscures text when obscureText is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: CustomTextField(
              label: 'Password',
              obscureText: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });
  });
}
