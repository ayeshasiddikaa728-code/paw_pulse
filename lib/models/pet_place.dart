import 'dart:convert';
import 'package:flutter/material.dart';

class PetPlace {
  final String id;
  final String name;
  final String type; // 'Pet Shop' or 'Foster Home'
  final String area;
  final String phone;
  final String services; // Food, Accessories, Boarding, Cat/Dog Foster etc.
  final String hoursOrRate; // e.g. "10 AM - 9 PM" or "500 BDT/day"
  final String notes;
  final bool isFavorite;

  PetPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.area,
    required this.phone,
    this.services = '',
    this.hoursOrRate = '',
    this.notes = '',
    this.isFavorite = false,
  });

  bool get isPetShop => type == 'Pet Shop';

  String get typeEmoji => isPetShop ? '🛍️' : '🏡';

  Color get typeColor =>
      isPetShop ? const Color(0xFFD81B60) : Colors.teal.shade600;

  PetPlace copyWith({
    String? id,
    String? name,
    String? type,
    String? area,
    String? phone,
    String? services,
    String? hoursOrRate,
    String? notes,
    bool? isFavorite,
  }) {
    return PetPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      area: area ?? this.area,
      phone: phone ?? this.phone,
      services: services ?? this.services,
      hoursOrRate: hoursOrRate ?? this.hoursOrRate,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'area': area,
      'phone': phone,
      'services': services,
      'hoursOrRate': hoursOrRate,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }

  factory PetPlace.fromMap(Map<String, dynamic> map) {
    return PetPlace(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? 'Pet Shop',
      area: map['area'] ?? '',
      phone: map['phone'] ?? '',
      services: map['services'] ?? '',
      hoursOrRate: map['hoursOrRate'] ?? '',
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory PetPlace.fromJson(String source) =>
      PetPlace.fromMap(json.decode(source));
}