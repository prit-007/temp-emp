class AttendanceSummary {
  final String employeeId;
  final DateTime date;
  final DateTime? punchInTime;
  final DateTime? punchOutTime;
  final double totalHours;
  final int breakMinutes;
  final String status;

  const AttendanceSummary({
    required this.employeeId,
    required this.date,
    this.punchInTime,
    this.punchOutTime,
    this.totalHours = 0,
    this.breakMinutes = 0,
    this.status = 'absent',
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      employeeId: json['employee_id'] as String,
      date: DateTime.parse(json['date'] as String),
      punchInTime: json['punch_in_time'] != null
          ? DateTime.parse(json['punch_in_time'] as String)
          : null,
      punchOutTime: json['punch_out_time'] != null
          ? DateTime.parse(json['punch_out_time'] as String)
          : null,
      totalHours: (json['total_hours'] as num).toDouble(),
      breakMinutes: json['break_minutes'] as int,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'date': date.toIso8601String(),
      'punch_in_time': punchInTime?.toIso8601String(),
      'punch_out_time': punchOutTime?.toIso8601String(),
      'total_hours': totalHours,
      'break_minutes': breakMinutes,
      'status': status,
    };
  }

  AttendanceSummary copyWith({
    String? employeeId,
    DateTime? date,
    DateTime? punchInTime,
    DateTime? punchOutTime,
    double? totalHours,
    int? breakMinutes,
    String? status,
  }) {
    return AttendanceSummary(
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      punchInTime: punchInTime ?? this.punchInTime,
      punchOutTime: punchOutTime ?? this.punchOutTime,
      totalHours: totalHours ?? this.totalHours,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      status: status ?? this.status,
    );
  }
}
