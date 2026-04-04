class LeaveBalance {
  final String id;
  final String leaveTypeName;
  final int totalAvailable;
  final int used;
  final int pending;
  final int available;

  const LeaveBalance({
    required this.id,
    required this.leaveTypeName,
    required this.totalAvailable,
    required this.used,
    required this.pending,
    required this.available,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      id: json['id'] as String,
      leaveTypeName: json['leave_type_name'] as String,
      totalAvailable: json['total_available'] as int,
      used: json['used'] as int,
      pending: json['pending'] as int,
      available: json['available'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'leave_type_name': leaveTypeName,
      'total_available': totalAvailable,
      'used': used,
      'pending': pending,
      'available': available,
    };
  }

  LeaveBalance copyWith({
    String? id,
    String? leaveTypeName,
    int? totalAvailable,
    int? used,
    int? pending,
    int? available,
  }) {
    return LeaveBalance(
      id: id ?? this.id,
      leaveTypeName: leaveTypeName ?? this.leaveTypeName,
      totalAvailable: totalAvailable ?? this.totalAvailable,
      used: used ?? this.used,
      pending: pending ?? this.pending,
      available: available ?? this.available,
    );
  }
}
