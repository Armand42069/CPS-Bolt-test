class ClientModel {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? contactPerson;
  final String? address;
  final String? city;
  final String? postalCode;
  final String? country;
  final String? vatNumber;
  final String? notes;
  final String status;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.contactPerson,
    this.address,
    this.city,
    this.postalCode,
    this.country,
    this.vatNumber,
    this.notes,
    required this.status,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      contactPerson: json['contact_person'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      postalCode: json['postal_code'] as String?,
      country: json['country'] as String?,
      vatNumber: json['vat_number'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'active',
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'contact_person': contactPerson,
      'address': address,
      'city': city,
      'postal_code': postalCode,
      'country': country,
      'vat_number': vatNumber,
      'notes': notes,
      'status': status,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ClientModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? contactPerson,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    String? vatNumber,
    String? notes,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      contactPerson: contactPerson ?? this.contactPerson,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      vatNumber: vatNumber ?? this.vatNumber,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayName => name;
  bool get isActive => status == 'active';
  
  String get fullAddress {
    final parts = [address, city, postalCode, country]
        .where((part) => part != null && part.isNotEmpty)
        .toList();
    return parts.join(', ');
  }
}
