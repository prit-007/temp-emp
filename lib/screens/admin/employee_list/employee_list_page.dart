// import 'package:flutter/material.dart';
//
// class EmployeeListPage extends StatefulWidget {
//   const EmployeeListPage({super.key});
//
//   @override
//   State<EmployeeListPage> createState() => _EmployeeListPageState();
// }
//
// class _EmployeeListPageState extends State<EmployeeListPage> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Employee List"),
//         backgroundColor: Colors.blue,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             flex: 1,
//             child: GridView.builder(
//               itemCount: 4,
//               gridDelegate:
//                   SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Container(
//                       decoration: BoxDecoration(
//                           border: Border.all(color: Colors.black),
//                           borderRadius: BorderRadius.circular(20)),
//                       child: Row(
//                         children: [
//                           Expanded(
//                               flex: 1,
//                               child: CircleAvatar(
//                                 backgroundColor: Colors.red,
//                               )),
//                           Expanded(
//                               flex: 1,
//                               child: CircleAvatar(
//                                 backgroundColor: Colors.red,
//                               )),
//                           Expanded(
//                               flex: 1,
//                               child: CircleAvatar(
//                                 backgroundColor: Colors.red,
//                               )),
//                           Expanded(
//                               flex: 1,
//                               child: CircleAvatar(
//                                 backgroundColor: Colors.red,
//                               ))
//                         ],
//                       )),
//                 );
//               },
//             ),
//           ),
//           Expanded(
//               child: DropdownMenu(
//                 width: 350,
//             enableFilter: false,
//             label: Text("Project"),
//             dropdownMenuEntries: <DropdownMenuEntry<Widget>>[
//               DropdownMenuEntry(
//                   value: CircleAvatar(
//                     backgroundColor: Colors.blue,
//                   ),
//                   label: 'Employee 1'),
//               DropdownMenuEntry(
//                   value: CircleAvatar(
//                     backgroundColor: Colors.blue,
//                   ),
//                   label: 'Employee 2'),
//               DropdownMenuEntry(
//                   value: CircleAvatar(
//                     backgroundColor: Colors.blue,
//                   ),
//                   label: 'Employee 3'),
//               DropdownMenuEntry(
//                   value: CircleAvatar(
//                     backgroundColor: Colors.blue,
//                   ),
//                   label: 'Employee 4'),
//               DropdownMenuEntry(
//                   value: CircleAvatar(
//                     backgroundColor: Colors.blue,
//                   ),
//                   label: 'Employee 5')
//             ],
//           ))
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
//
// class EmployeeListPage extends StatefulWidget {
//   const EmployeeListPage({super.key});
//
//   @override
//   State<EmployeeListPage> createState() => _EmployeeListPageState();
// }
//
// class _EmployeeListPageState extends State<EmployeeListPage> {
//   // Define a list of employees with names and profile colors
//   List<Map<String, dynamic>> employees = [
//     {'name': 'Employee 1', 'avatar': CircleAvatar(backgroundColor: Colors.blue)},
//     {'name': 'Employee 2', 'avatar': CircleAvatar(backgroundColor: Colors.green)},
//     {'name': 'Employee 3', 'avatar': CircleAvatar(backgroundColor: Colors.red)},
//     {'name': 'Employee 4', 'avatar': CircleAvatar(backgroundColor: Colors.orange)},
//     {'name': 'Employee 5', 'avatar': CircleAvatar(backgroundColor: Colors.purple)},
//   ];
//
//   // Define the currently selected employee
//   Map<String, dynamic>? selectedEmployee;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Employee List"),
//         backgroundColor: Colors.blue,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             flex: 1,
//             child: GridView.builder(
//               itemCount: 4,
//               gridDelegate:
//               SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.black),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           flex: 1,
//                           child: CircleAvatar(
//                             backgroundColor: Colors.red,
//                           ),
//                         ),
//                         Expanded(
//                           flex: 1,
//                           child: CircleAvatar(
//                             backgroundColor: Colors.red,
//                           ),
//                         ),
//                         Expanded(
//                           flex: 1,
//                           child: CircleAvatar(
//                             backgroundColor: Colors.red,
//                           ),
//                         ),
//                         Expanded(
//                           flex: 1,
//                           child: CircleAvatar(
//                             backgroundColor: Colors.red,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: DropdownButton<Map<String, dynamic>>(
//                 hint: Text('Select Employee'),
//                 value: selectedEmployee,
//                 onChanged: (Map<String, dynamic>? newValue) {
//                   setState(() {
//                     selectedEmployee = newValue;
//                   });
//                 },
//                 items: employees.map<DropdownMenuItem<Map<String, dynamic>>>((Map<String, dynamic> employee) {
//                   return DropdownMenuItem<Map<String, dynamic>>(
//                     value: employee,
//                     child: Row(
//                       children: [
//                         employee['avatar'] as CircleAvatar,
//                         SizedBox(width: 10),
//                         Text(employee['name'] as String),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';

// void main() {
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: EmployeesPage(),
//     );
//   }
// }

// class EmployeesPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Employees'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.more_vert),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           GridView.count(
//             shrinkWrap: true,
//             crossAxisCount: 2,
//             childAspectRatio: 2,
//             children: [
//               _buildDepartmentCard('Product (4)', Colors.blue),
//               _buildDepartmentCard('Engineering (3)', Colors.green),
//               _buildDepartmentCard('Human Resources (4)', Colors.orange),
//               _buildDepartmentCard('Finance (3)', Colors.purple),
//               _buildDepartmentCard('Marketing (4)', Colors.red),
//               _buildDepartmentCard('Sales (3)', Colors.teal),
//             ],
//           ),
//           Divider(thickness: 1, height: 32),
//           Expanded(
//             child: ListView(
//               children: [
//                 _buildDepartmentExpansionTile('Product', [
//                   _buildEmployeeListTile('Jenny Wilson', 'Product Manager'),
//                   _buildEmployeeListTile('Michael Davis', 'Senior Product Designer'),
//                   _buildEmployeeListTile('Emily Johnson', 'Product Analyst'),
//                   _buildEmployeeListTile('William Brown', 'Product Engineer'),
//                 ]),
//                 _buildDepartmentExpansionTile('Engineering', [
//                   _buildEmployeeListTile('John Doe', 'Software Engineer'),
//                   _buildEmployeeListTile('Jane Smith', 'QA Engineer'),
//                   _buildEmployeeListTile('Bob Johnson', 'DevOps Engineer'),
//                 ]),
//                 _buildDepartmentExpansionTile('Human Resources', [
//                   _buildEmployeeListTile('Alice Brown', 'HR Manager'),
//                   _buildEmployeeListTile('Charlie Davis', 'Recruiter'),
//                   _buildEmployeeListTile('Eve Wilson', 'HR Specialist'),
//                   _buildEmployeeListTile('Frank Miller', 'Payroll Specialist'),
//                 ]),
//                 _buildDepartmentExpansionTile('Finance', [
//                   _buildEmployeeListTile('Grace Lee', 'Financial Analyst'),
//                   _buildEmployeeListTile('Henry Clark', 'Accountant'),
//                   _buildEmployeeListTile('Ivy Zhang', 'Controller'),
//                 ]),
//                 _buildDepartmentExpansionTile('Marketing', [
//                   _buildEmployeeListTile('Jack White', 'Marketing Manager'),
//                   _buildEmployeeListTile('Karen Black', 'Content Specialist'),
//                   _buildEmployeeListTile('Liam Green', 'SEO Specialist'),
//                   _buildEmployeeListTile('Mia Gray', 'Social Media Manager'),
//                 ]),
//                 _buildDepartmentExpansionTile('Sales', [
//                   _buildEmployeeListTile('Noah Taylor', 'Sales Manager'),
//                   _buildEmployeeListTile('Olivia Adams', 'Account Executive'),
//                   _buildEmployeeListTile('Peter Scott', 'Sales Representative'),
//                 ]),
//               ],
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDepartmentCard(String title, Color color) {
//     return Card(
//       color: color,
//       child: Center(
//         child: Text(
//           title,
//           style: TextStyle(color: Colors.white),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmployeeListTile(String name, String role) {
//     return ListTile(
//       leading: CircleAvatar(),
//       title: Text(name),
//       subtitle: Text(role),
//       trailing: Icon(Icons.delete),
//     );
//   }
//
//   Widget _buildDepartmentExpansionTile(String department, List<Widget> employees) {
//     return ExpansionTile(
//       title: Text(department),
//       children: employees,
//     );
//   }
// }


// class EmployeesPage extends StatefulWidget {
//   @override
//   _EmployeesPageState createState() => _EmployeesPageState();
// }
//
// class _EmployeesPageState extends State<EmployeesPage> {
//   int _selectedIndex = 0;
//   List<bool> _isExpanded = [true, false, false, false, false, false];
//
//   final List<Map<String, dynamic>> departments = [
//     {'name': 'Product', 'count': 4, 'color': Colors.blue},
//     {'name': 'Engineering', 'count': 3, 'color': Colors.green},
//     {'name': 'Human Resources', 'count': 4, 'color': Colors.orange},
//     {'name': 'Finance', 'count': 3, 'color': Colors.purple},
//     {'name': 'Marketing', 'count': 4, 'color': Colors.red},
//     {'name': 'Sales', 'count': 3, 'color': Colors.teal},
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Employees'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.more_vert),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           AnimatedContainer(
//             duration: Duration(milliseconds: 300),
//             height: 300,
//             child: GridView.builder(
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 2,
//               ),
//               itemCount: departments.length,
//               itemBuilder: (context, index) {
//                 return _buildDepartmentCard(
//                   departments[index]['name'],
//                   departments[index]['count'],
//                   departments[index]['color'],
//                 );
//               },
//             ),
//           ),
//           Divider(thickness: 1, height: 32),
//           Expanded(
//             child: ListView.builder(
//               itemCount: departments.length,
//               itemBuilder: (context, index) {
//                 return _buildDepartmentExpansionTile(
//                   departments[index]['name'],
//                   index,
//                   [
//                     _buildEmployeeListTile('Employee 1', 'Role 1'),
//                     _buildEmployeeListTile('Employee 2', 'Role 2'),
//                     _buildEmployeeListTile('Employee 3', 'Role 3'),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         onTap: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//         },
//         type: BottomNavigationBarType.fixed,
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ''),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDepartmentCard(String title, int count, Color color) {
//     return Card(
//       color: color,
//       child: Center(
//         child: Text(
//           '$title ($count)',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmployeeListTile(String name, String role) {
//     return ListTile(
//       leading: CircleAvatar(
//         child: Text(name[0]),
//       ),
//       title: Text(name),
//       subtitle: Text(role),
//       trailing: Icon(Icons.delete),
//     );
//   }
//
//   Widget _buildDepartmentExpansionTile(String department, int index, List<Widget> employees) {
//     return AnimatedContainer(
//       duration: Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//       child: ExpansionTile(
//         // initiallyExpanded: _isExpanded[index],
//         onExpansionChanged: (expanded) {
//           setState(() {
//             _isExpanded[index] = expanded;
//           });
//         },
//         title: Text(department),
//         children: employees,
//       ),
//     );
//   }
// }





class EmployeeListPage extends StatefulWidget {
  @override
  _EmployeesPageState createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeeListPage> {
  int _selectedIndex = 0;
  List<bool> _isExpanded = [true, false, false, false, false, false];

  final List<Map<String, dynamic>> departments = [
    {
      'name': 'Product',
      'employees': [
        {'name': 'Jenny Wilson', 'role': 'Product Manager'},
        {'name': 'Michael Davis', 'role': 'Senior Product Designer'},
        {'name': 'Emily Johnson', 'role': 'Product Analyst'},
        {'name': 'William Brown', 'role': 'Product Engineer'},
      ]
    },
    {
      'name': 'Engineering',
      'employees': [
        {'name': 'John Doe', 'role': 'Software Engineer'},
        {'name': 'Jane Smith', 'role': 'QA Engineer'},
        {'name': 'Bob Johnson', 'role': 'DevOps Engineer'},
      ]
    },
    {
      'name': 'Human Resources',
      'employees': [
        {'name': 'Alice Brown', 'role': 'HR Manager'},
        {'name': 'Charlie Davis', 'role': 'Recruiter'},
        {'name': 'Eve Wilson', 'role': 'HR Specialist'},
        {'name': 'Frank Miller', 'role': 'Payroll Specialist'},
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
    final containerHeight = screenHeight * 0.40; // 25% of screen height

    return Scaffold(
      appBar: AppBar(
        title: Text('Employees'),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert),
            onPressed: () {},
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
          Divider(thickness: 1, height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: departments.length,
              itemBuilder: (context, index) {
                return _buildDepartmentExpansionTile(
                  departments[index]['name'],
                  index,
                  departments[index]['employees'],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(String title, List<Map<String, String>> employees) {
    // Determine how many employees to show (3 or 4)
    int employeesToShow = employees.length >= 4 ? 4 : 3;

    return Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color(0xFFF0F0F0), // Pastel white color
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: employees.take(employeesToShow).map((employee) => CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[100],
              child: Text(
                employee['name']![0],
                style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 12),
              ),
            )).toList(),
          ),
          if (employees.length > employeesToShow)
            Text(
              '+${employees.length - employeesToShow}',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildEmployeeListTile(Map<String, String> employee) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(employee['name']![0]),
      ),
      title: Text(employee['name']!),
      subtitle: Text(employee['role']!),
      trailing: Icon(Icons.delete),
    );
  }

  Widget _buildDepartmentExpansionTile(String department, int index, List<Map<String, String>> employees) {
    return ExpansionTile(
      // initiallyExpanded: _isExpanded[index],
      onExpansionChanged: (expanded) {
        setState(() {
          _isExpanded[index] = expanded;
        });
      },
      title: Text(department),
      children: employees.map((employee) => _buildEmployeeListTile(employee)).toList(),
    );
  }
}