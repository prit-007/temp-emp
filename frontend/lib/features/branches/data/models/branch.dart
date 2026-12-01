class Branch {
  final String id;
  final String companyId;
  final String name;
  final String? code;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? phone;
  final String? email;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool isHeadquarters;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  Branch({
    required this.id,
    required this.companyId,
    required this.name,
    this.code,
    this.address,
    this.city,
    this.state,
    this.country,
    this.phone,
    this.email,
    this.latitude = 0,
    this.longitude = 0,
    this.radiusMeters = 100,
    this.isHeadquarters = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      phone: json['phone'],
      email: json['email'],
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      radiusMeters: (json['radius_meters'] ?? 100).toDouble(),
      isHeadquarters: json['is_headquarters'] ?? false,
      isActive: json['is_active'] ?? true,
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
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'phone': phone,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'radius_meters': radiusMeters,
      'is_headquarters': isHeadquarters,
      'is_active': isActive,
    };
  }

  Branch copyWith({
    String? id,
    String? companyId,
    String? name,
    String? code,
    String? address,
    String? city,
    String? state,
    String? country,
    String? phone,
    String? email,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    bool? isHeadquarters,
    bool? isActive,
  }) {
    return Branch(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      code: code ?? this.code,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      isHeadquarters: isHeadquarters ?? this.isHeadquarters,
      isActive: isActive ?? this.isActive,
    );
  }
}
