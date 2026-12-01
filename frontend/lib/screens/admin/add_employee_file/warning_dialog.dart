import 'package:flutter/material.dart';

class WarningOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const WarningOption({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white70,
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
}

class WarningDialog {
  static void showWarningDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFF1C1C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red, size: 40),
              SizedBox(width: 10),
              Text(
                'Danger',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '"Adding data from file" is a sensitive operation. If the data does not match the expected structure, it might result in data loss or incomplete data reading. Please ensure that the file contains all required fields as per the model class.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 20),
              WarningOption(
                icon: Icons.folder_open,
                title: 'Correct Structure',
                description:
                    'Ensure the file has the correct structure as defined by the model.',
              ),
              WarningOption(
                icon: Icons.warning,
                title: 'Incomplete Data',
                description: 'Incomplete data may lead to data loss or errors.',
              ),
              WarningOption(
                icon: Icons.error,
                title: 'Data Validation',
                description: 'Data will be validated before being processed.',
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Radio(
                    value: true,
                    groupValue: true,
                    onChanged: (bool? value) {
                      value = !value!;
                    },
                    activeColor: Colors.red,
                  ),
                  Expanded(
                    child: Text(
                      'I\'m aware of the possible risks, and assume all possible consequences voluntarily.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'OK',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                // Handle OK action here
              },
            ),
          ],
        );
      },
    );
  }
}
