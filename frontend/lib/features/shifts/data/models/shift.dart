class Shift {
  final String id;
  final String companyId;
  final String name;
  final String code;
  final String startTime;
  final String endTime;
  final int gracePeriodMinutes;
  final bool isActive;
  final String color;
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  Shift({
    required this.id,
    required this.companyId,
    required this.name,
    required this.code,
    required this.startTime,
    required this.endTime,
    this.gracePeriodMinutes = 15,
    this.isActive = true,
    this.color = '#3B82F6',
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      gracePeriodMinutes: json['grace_period_minutes'] ?? 15,
      isActive: json['is_active'] ?? true,
      color: json['color'] ?? '#3B82F6',
      description: json['description'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'name': name,
      'code': code,
      'start_time': startTime,
      'end_time': endTime,
      'grace_period_minutes': gracePeriodMinutes,
      'is_active': isActive,
      'color': color,
      'description': description,
    };
  }

  Shift copyWith({
    String? id,
    String? companyId,
    String? name,
    String? code,
    String? startTime,
    String? endTime,
    int? gracePeriodMinutes,
    bool? isActive,
    String? color,
    String? description,
  }) {
    return Shift(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      code: code ?? this.code,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      gracePeriodMinutes: gracePeriodMinutes ?? this.gracePeriodMinutes,
      isActive: isActive ?? this.isActive,
      color: color ?? this.color,
      description: description ?? this.description,
    );
  }
}
