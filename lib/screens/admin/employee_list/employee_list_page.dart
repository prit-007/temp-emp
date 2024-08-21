import 'package:flutter/material.dart';

class EmployeeListPage extends StatefulWidget {
  @override
  _EmployeeListPageState createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  List<bool> _isExpanded = [true, false, false, false, false, false];

  final List<Map<String, dynamic>> departments = [
    {
      'name': 'Product',
      'employees': [
        {'name': 'Jenny Wilson', 'role': 'Product Manager'},
        {'name': 'Michael Davis', 'role': 'Senior Product Designer'},
        {'name': 'Emily Johnson', 'role': 'Product Analyst'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},

      ]
    },
    {
      'name': 'Engineering',
      'employees': [
        {'name': 'John Doe', 'role': 'Software Engineer'},
        {'name': 'Jane Smith', 'role': 'QA Engineer'},
        {'name': 'Bob Johnson', 'role': 'DevOps Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
        {'name': 'William Brown', 'role': 'Product Engineer'},

      ]
    },
    {
      'name': 'Human Resources',
      'employees': [
        {'name': 'Alice Brown', 'role': 'HR Manager'},
        {'name': 'Charlie Davis', 'role': 'Recruiter'},
        {'name': 'Eve Wilson', 'role': 'HR Specialist'},
        {'name': 'Frank Miller', 'role': 'Payroll Specialist'},
        {'name': 'William Brown', 'role': 'Product Engineer'},

      ]
    },
    {
      'name': 'Finance',
      'employees': [
        {'name': 'Grace Lee', 'role': 'Financial Analyst'},
        {'name': 'Henry Clark', 'role': 'Accountant'},
        {'name': 'Ivy Zhang', 'role': 'Controller'},
      ]
    },
    {
      'name': 'Marketing',
      'employees': [
        {'name': 'Jack White', 'role': 'Marketing Manager'},
        {'name': 'Karen Black', 'role': 'Content Specialist'},
        {'name': 'Liam Green', 'role': 'SEO Specialist'},
        {'name': 'Mia Gray', 'role': 'Social Media Manager'},
      ]
    },
    {
      'name': 'Sales',
      'employees': [
        {'name': 'Noah Taylor', 'role': 'Sales Manager'},
        {'name': 'Olivia Adams', 'role': 'Account Executive'},
        {'name': 'Peter Scott', 'role': 'Sales Representative'},
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final containerHeight = screenHeight * 0.4;

    return Scaffold(
      appBar: AppBar(
        title: Text('Departments'),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert),
            onPressed: () {
              // Add more actions if needed
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: containerHeight,
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.5,
              ),
              itemCount: departments.length,
              itemBuilder: (context, index) {
                return _buildDepartmentCard(
                  departments[index]['name'],
                  departments[index]['employees'],
                );
              },
            ),
          ),
          Divider(thickness: 1, height: 30),
          Expanded(
            child: ListView.builder(
              itemCount: departments.length,
              itemBuilder: (context, index) {
                return _buildCustomDepartmentExpansionTile(
                  departments[index]['name'],
                  index,
                  departments[index]['employees'],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(String title, List<Map<String, String>> employees) {
    int employeesToShow = employees.length >= 4 ? 4 : 3;

    return Card(
      margin: EdgeInsets.all(8),
      elevation: 5,
      shape: const RoundedRectangleBorder(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: employees.take(employeesToShow).map((employee) {
              if (employees.indexOf(employee) == 3 && employees.length > 4) {
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[300],
                  child: Text(
                    '+${employees.length - 3}',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              } else {
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.deepPurpleAccent,
                  child: Text(
                    employee['name']![0],
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomDepartmentExpansionTile(String department, int index,
      List<Map<String, String>> employees) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!),
      ),
      child: ExpansionTile(
        initiallyExpanded: _isExpanded[index],
        onExpansionChanged: (expanded) {
          setState(() {
            _isExpanded[index] = expanded;
          });
        },
        leading: Icon(
          Icons.business,
          color: Colors.deepPurpleAccent,
        ),
        title: Text(
          department,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        children: employees
            .map((employee) => _buildCustomEmployeeListTile(employee))
            .toList(),
      ),
    );
  }

  Widget _buildCustomEmployeeListTile(Map<String, String> employee) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.amberAccent,
        child: Text(employee['name']![0]),
      ),
      title: Text(
        employee['name']!,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(employee['role']!),
      trailing: IconButton(
        icon: Icon(Icons.delete, color: Colors.redAccent),
        onPressed: () {
          // Add delete functionality
        },
      ),
    );
  }
}
