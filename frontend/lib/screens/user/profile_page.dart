import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _profileImage = null;
                    });
                  },
                ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a picture'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Select from gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkTheme = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Container(
          padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Text(
            'PROFILE',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              letterSpacing: 1,
              fontFamily: 'Roboto',
            ),
          ),
        ),
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              // Handle notification button press
            },
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              // Handle log out
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: _profileImage == null
                      ? AssetImage('assets/profile_image.jpg')
                      : FileImage(_profileImage!) as ImageProvider,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: _showImagePicker,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: isDarkTheme ? Colors.white : Colors.black,
                      child: Icon(
                        Icons.camera_alt,
                        color: isDarkTheme ? Colors.black : Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Govinda',
              style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold),
            ),
            Text('Part Time • UI/UX Designer • Joined 2021',
                style: theme.textTheme.bodyMedium),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoColumn('Time Off', '02', theme),
                _buildInfoColumn('Attendance', '31', theme),
                _buildInfoColumn('Overtime', '12', theme),
              ],
            ),
            SizedBox(height: 20),
            _buildListTile('Track of Tasks', Icons.receipt, theme),
            _buildListTile('Track of Attendance', Icons.analytics, theme),
            _buildListTile('Salary', Icons.attach_money_outlined, theme),
            _buildListTile('Project Analysis', Icons.analytics, theme),
            _buildListTile('Leaves', Icons.event_busy, theme),
            _buildListTile('Add Leave', Icons.add_circle_outlined, theme),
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

  Widget _buildInfoColumn(String title, String value, ThemeData theme) {
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold)),
        Text(title, style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildListTile(String title, IconData icon, ThemeData theme) {
    return ListTile(
      leading: Icon(
        icon,
        color: theme.iconTheme.color, // Use theme-defined icon color
      ),
      title: Text(title, style: theme.textTheme.bodyLarge),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.iconTheme.color, // Use theme-defined icon color
      ),
    );
  }
}
