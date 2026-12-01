class LeaveBalance {
  final String id;
  final String leaveTypeName;
  final double totalAvailable;
  final double used;
  final double pending;
  final double available;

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
      totalAvailable: (json['total_available'] as num).toDouble(),
      used: (json['used'] as num).toDouble(),
      pending: (json['pending'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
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
    double? totalAvailable,
    double? used,
    double? pending,
    double? available,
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
