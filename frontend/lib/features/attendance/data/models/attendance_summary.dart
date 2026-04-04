class AttendanceSummary {
  final String employeeId;
  final DateTime date;
  final DateTime? punchInTime;
  final DateTime? punchOutTime;
  final double? totalHoursOverride;
  final int breakMinutes;
  final String status;

  const AttendanceSummary({
    required this.employeeId,
    required this.date,
    this.punchInTime,
    this.punchOutTime,
    this.totalHoursOverride,
    this.breakMinutes = 0,
    this.status = 'absent',
  });

  double get totalHours {
    if (totalHoursOverride != null) return totalHoursOverride!;
    final punchIn = punchInTime;
    final punchOut = punchOutTime;
    if (punchIn == null || punchOut == null) return 0.0;
    final hours = punchOut.difference(punchIn).inMinutes / 60.0;
    final breakHours = breakMinutes / 60.0;
    return (hours - breakHours).clamp(0.0, 24.0);
  }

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
      totalHoursOverride: json['total_hours'] != null
          ? (json['total_hours'] as num).toDouble()
          : null,
      breakMinutes: (json['break_minutes'] as num).toInt(),
      status: json['status'] as String? ?? 'absent',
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
    double? totalHoursOverride,
    int? breakMinutes,
    String? status,
  }) {
    return AttendanceSummary(
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      punchInTime: punchInTime ?? this.punchInTime,
      punchOutTime: punchOutTime ?? this.punchOutTime,
      totalHoursOverride: totalHoursOverride ?? this.totalHoursOverride,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      status: status ?? this.status,
    );
  }
}
