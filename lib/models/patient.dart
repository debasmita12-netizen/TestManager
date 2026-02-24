class Patient {
  final String id;
  final String clinicId;
  final String name;
  final String? phone;
  final DateTime? dob;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.clinicId,
    required this.name,
    this.phone,
    this.dob,
    required this.createdAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      clinicId: json['clinic_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      dob: json['dob'] != null ? DateTime.parse(json['dob'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clinic_id': clinicId,
      'name': name,
      'phone': phone,
      'dob': dob?.toIso8601String().split('T').first,
    };
  }

  Patient copyWith({
    String? id,
    String? clinicId,
    String? name,
    String? phone,
    DateTime? dob,
    DateTime? createdAt,
  }) {
    return Patient(
      id: id ?? this.id,
      clinicId: clinicId ?? this.clinicId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
