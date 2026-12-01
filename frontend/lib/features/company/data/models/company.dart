class Company {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String status;
  final String? memberRole;
  final String? createdAt;

  Company({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.status = 'active',
    this.memberRole,
    this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'active',
      memberRole: json['member_role'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'status': status,
      'member_role': memberRole,
      'created_at': createdAt,
    };
  }

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length > 2 ? 2 : name.length).toUpperCase();
  }
}
