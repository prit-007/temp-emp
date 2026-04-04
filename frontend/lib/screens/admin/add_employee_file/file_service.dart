import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:emp_manage_system/models/Employee.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

class FileService {
  static Future<String?> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'xlsx', 'csv'],
    );

    return result?.files.single.path;
  }

  static Future<List<Employee>> readCsvFile(String filePath) async {
    final input = await rootBundle.loadString(filePath);
    final rows = const CsvToListConverter().convert(input);
    return rows.map((row) => Employee.fromCsv(row as List<String>)).toList();
  }

  static Future<List<Employee>> readJsonFile(String filePath) async {
    final input = await rootBundle.loadString(filePath);
    final data = json.decode(input) as List;
    return data.map((json) => Employee.fromJson(json)).toList();
  }

  static Future<List<Employee>> readExcelFile(String filePath) async {
    var fileBytes = File(filePath).readAsBytesSync();
    var excel = Excel.decodeBytes(fileBytes);
    List<Employee> employees = [];

    for (var table in excel.tables.keys) {
      if (excel.tables[table]!.rows.isNotEmpty) {
        for (var row in excel.tables[table]!.rows) {
          employees.add(Employee.fromExcel({
            'id': row[0],
            'name': row[1],
            'department': row[2],
            'email': row[3],
            'contact': row[4],
          }));
        }
      }
    }
    return employees;
  }
}
