class Employee {
  final String id;
  final String name;
  final String department;
  final String email;
  final String contact;

  Employee({
    required this.id,
    required this.name,
    required this.department,
    required this.email,
    required this.contact,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      department: json['department'],
      email: json['email'],
      contact: json['contact'],
    );
  }

  factory Employee.fromCsv(List<String> csvRow) {
    return Employee(
      id: csvRow[0],
      name: csvRow[1],
      department: csvRow[2],
      email: csvRow[3],
      contact: csvRow[4],
    );
  }

  factory Employee.fromExcel(Map<String, dynamic> excelRow) {
    return Employee(
      id: excelRow['id'],
      name: excelRow['name'],
      department: excelRow['department'],
      email: excelRow['email'],
      contact: excelRow['contact'],
    );
  }
}
