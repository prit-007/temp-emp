import 'package:emp_manage_system/screens/admin/add_employee_file/file_service.dart';
import 'package:flutter/material.dart';
import 'warning_dialog.dart';

class EmployeeFilePickPage extends StatefulWidget {
  @override
  _EmployeeFilePickPageState createState() => _EmployeeFilePickPageState();
}

class _EmployeeFilePickPageState extends State<EmployeeFilePickPage> {
  String? _filePath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('File Picker & Warning Dialog'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                _filePath = await FileService.pickFile();
                setState(() {});
              },
              child: Text('Pick a File (JSON, Excel, CSV)'),
            ),
            SizedBox(height: 20),
            _filePath != null
                ? Text('Selected file: $_filePath')
                : Text('No file selected.'),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                if (_filePath != null) {
                  WarningDialog.showWarningDialog(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please pick a file first!')),
                  );
                  FileService.readJsonFile(_filePath!);
                }
              },
              child: Text('Show Warning & Process File'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
