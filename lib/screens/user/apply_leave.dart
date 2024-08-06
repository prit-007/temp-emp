import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart'; // Add this dependency to your pubspec.yaml

class ApplyLeave extends StatefulWidget {
  @override
  _ApplyLeaveState createState() => _ApplyLeaveState();
}

class _ApplyLeaveState extends State<ApplyLeave> {
  String selectedLeaveType = "Sick Leave";
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  bool isHalfDay = false;
  TextEditingController reasonController = TextEditingController();
  String? attachmentFileName;

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (startDate.isBefore(now) ? now : startDate) : (endDate.isBefore(now) ? now : endDate),
      firstDate: now, // Disable past dates
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != (isStart ? startDate : endDate)) {
      setState(() {
        if (isStart) {
          startDate = picked;
          if (startDate.isAfter(endDate)) {
            endDate = startDate; // Ensure end date is not before start date
          }
        } else {
          endDate = picked;
        }
        if (startDate != endDate) {
          isHalfDay = false; // Automatically uncheck half-day if the dates are different
        }
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        attachmentFileName = result.files.single.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final dropdownColor = isDarkMode ? Colors.grey[800] : Colors.grey[200];
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final hintColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: AppBar(title: Text('Apply Leave')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Leave Type', style: TextStyle(color: textColor)),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: dropdownColor, // Updated for dark mode
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonFormField<String>(
                value: selectedLeaveType,
                items: ['Sick Leave', 'Casual Leave', 'Annual Leave']
                    .map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(
                      type,
                      style: TextStyle(color: textColor), // Updated for dark mode
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    selectedLeaveType = newValue!;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  filled: true,
                  fillColor: dropdownColor,
                  hintText: 'Select leave type',
                  hintStyle: TextStyle(color: hintColor), // Updated for dark mode
                ),
                style: TextStyle(color: textColor),
              ),
            ),
            SizedBox(height: 16),
            Text('Start Date', style: TextStyle(color: textColor)),
            GestureDetector(
              onTap: () => _selectDate(context, true),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                margin: EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: dropdownColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${startDate.toLocal()}'.split(' ')[0],
                      style: TextStyle(color: textColor),
                    ),
                    Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Text('End Date', style: TextStyle(color: textColor)),
            GestureDetector(
              onTap: () => _selectDate(context, false),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                margin: EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: dropdownColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${endDate.toLocal()}'.split(' ')[0],
                      style: TextStyle(color: textColor),
                    ),
                    Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Text('Reason For Leave', style: TextStyle(color: textColor)),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: dropdownColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: reasonController,
                maxLines: 4,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  hintText: 'Enter your reason here',
                  hintStyle: TextStyle(color: hintColor),
                ),
                style: TextStyle(color: textColor),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Is Half Day Leave?', style: TextStyle(color: textColor))),
                Checkbox(
                  value: isHalfDay,
                  onChanged: (startDate == endDate) // Enable only if start and end date are the same
                      ? (bool? newValue) {
                    setState(() {
                      isHalfDay = newValue!;
                    });
                  }
                      : null,
                ),
              ],
            ),
            SizedBox(height: 16),
            Text('Attachments', style: TextStyle(color: textColor)),
            SizedBox(height: 8),
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                margin: EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: dropdownColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      attachmentFileName ?? 'No file selected',
                      style: TextStyle(color: textColor),
                    ),
                    Icon(Icons.attach_file, color: Theme.of(context).primaryColor),
                  ],
                ),
              ),
            ),
            SizedBox(height: 60),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Cancel action
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      foregroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Apply action
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      foregroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notification'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Time Off'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
