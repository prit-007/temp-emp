import 'dart:math';

import 'package:flutter/material.dart';

class EmployeeListPage extends StatefulWidget {
  @override
  _EmployeeListPageState createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  List<bool> _isExpanded = [true, false, false, false, false, false];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildDepartmentStats(),
                ),
                SliverToBoxAdapter(
                  child: _buildDepartmentGrid(),
                ),
                SliverToBoxAdapter(
                  child: _buildSectionHeader('Department Details'),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildCustomDepartmentExpansionTile(
                      departments[index]['name'],
                      index,
                      departments[index]['employees'],
                    ),
                    childCount: departments.length,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new employee functionality
        },
        child: const Icon(Icons.add),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: const Text(
        'Employee Directory',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () {
            // Show filter options
          },
        ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {
            // Show more options
          },
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search employees...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _isSearching
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _isSearching = false);
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
        ),
        onChanged: (value) {
          setState(() => _isSearching = value.isNotEmpty);
          // Implement search functionality
        },
      ),
    );
  }

  Widget _buildDepartmentStats() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Organization Overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Departments', '${departments.length}'),
              _buildStatItem('Total Employees', '124'),
              _buildStatItem('New Hires', '12'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildDepartmentGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: departments.length,
      itemBuilder: (context, index) => _buildDepartmentCard(
        departments[index]['name'],
        departments[index]['employees'],
      ),
    );
  }

  Widget _buildDepartmentCard(String title, List<Map<String, String>> employees) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Colors.grey[50]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            _buildEmployeeAvatars(employees),
            const SizedBox(height: 8),
            Text(
              '${employees.length} Employees',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeAvatars(List<Map<String, String>> employees) {
    return Padding(

      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          textDirection: TextDirection.ltr,
          children: [
            for (var i = 0; i < min(4, employees.length); i++)
              Positioned(
                left: i * 20.0,
                child: _buildEmployeeAvatar(employees[i], i, employees.length),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeAvatar(Map<String, String> employee, int index, int total) {
    if (index == 3 && total > 4) {
      return CircleAvatar(
        radius: 16,
        backgroundColor: Colors.grey[300],
        child: Text(
          '+${total - 3}',
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: 16,
      backgroundColor: Theme.of(context).primaryColor,
      child: Text(
        employee['name']![0],
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCustomDepartmentExpansionTile(
      String department,
      int index,
      List<Map<String, String>> employees,
      ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _isExpanded[index],
          onExpansionChanged: (expanded) {
            setState(() => _isExpanded[index] = expanded);
          },
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.business,
              color: Theme.of(context).primaryColor,
            ),
          ),
          title: Text(
            department,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            '${employees.length} employees',
            style: TextStyle(color: Colors.grey[600]),
          ),
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: employees.length,
              itemBuilder: (context, index) =>
                  _buildCustomEmployeeListTile(employees[index]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomEmployeeListTile(Map<String, String> employee) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
        child: Text(
          employee['name']![0],
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        employee['name']!,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        employee['role']!,
        style: TextStyle(color: Colors.grey[600]),
      ),
      trailing: PopupMenuButton(
        icon: const Icon(Icons.more_vert),
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Text('Edit'),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Text('Delete'),
          ),
        ],
        onSelected: (value) {
          // Handle menu item selection
        },
      ),
    );
  }
}