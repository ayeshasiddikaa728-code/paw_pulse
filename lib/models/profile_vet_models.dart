import 'dart:convert';

class OwnerProfile {
  final String name;
  final String phone;
  final String email;
  final String address;
  final String emergencyContact;

  OwnerProfile({
    this.name = 'Pet Parent',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.emergencyContact = '',
  });

  OwnerProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? address,
    String? emergencyContact,
  }) {
    return OwnerProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'emergencyContact': emergencyContact,
    };
  }

  factory OwnerProfile.fromMap(Map<String, dynamic> map) {
    return OwnerProfile(
      name: map['name'] ?? 'Pet Parent',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory OwnerProfile.fromJson(String source) =>
      OwnerProfile.fromMap(json.decode(source));
}

class Vet {
  final String id;
  final String name;
  final String clinicName;
  final String specialty;
  final String phone;
  final String address;
  final String notes;
  final bool isFavorite;

  Vet({
    required this.id,
    required this.name,
    required this.clinicName,
    this.specialty = 'General Vet',
    required this.phone,
    this.address = '',
    this.notes = '',
    this.isFavorite = false,
  });

  Vet copyWith({
    String? id,
    String? name,
    String? clinicName,
    String? specialty,
    String? phone,
    String? address,
    String? notes,
    bool? isFavorite,
  }) {
    return Vet(
      id: id ?? this.id,
      name: name ?? this.name,
      clinicName: clinicName ?? this.clinicName,
      specialty: specialty ?? this.specialty,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'clinicName': clinicName,
      'specialty': specialty,
      'phone': phone,
      'address': address,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }

  factory Vet.fromMap(Map<String, dynamic> map) {
    return Vet(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      clinicName: map['clinicName'] ?? '',
      specialty: map['specialty'] ?? 'General Vet',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory Vet.fromJson(String source) => Vet.fromMap(json.decode(source));
}