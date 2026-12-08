import 'dart:convert';
import 'package:flutter/material.dart';

class Pet {
  final String id;
  final String name;
  final String category; // Dog, Cat, Bird, Other
  final String breed;
  final int age;
  final double weight;
  final String imagePath;
  final bool isFavorite;
  final String careNotes;

  Pet({
    required this.id,
    required this.name,
    required this.category,
    this.breed = '',
    this.age = 0,
    required this.weight,
    this.imagePath = '🐶',
    this.isFavorite = false,
    this.careNotes = '',
    String? notes,
  });

  String get notes => careNotes;

  String get healthStatus {
    if (weight <= 0) return 'Check Weight';
    switch (category) {
      case 'Cat':
        if (weight < 2.5) return 'Underweight';
        if (weight > 6.5) return 'Overweight';
        return 'Healthy';
      case 'Dog':
        if (weight < 4.0) return 'Underweight';
        if (weight > 35.0) return 'Overweight';
        return 'Healthy';
      case 'Bird':
        if (weight < 0.05) return 'Underweight';
        if (weight > 1.5) return 'Overweight';
        return 'Healthy';
      default:
        return 'Healthy';
    }
  }

  Color get statusColor {
    switch (healthStatus) {
      case 'Healthy':
        return Colors.teal.shade600;
      case 'Underweight':
        return Colors.orange.shade700;
      case 'Overweight':
        return Colors.redAccent;
      default:
        return const Color(0xFFD81B60);
    }
  }

  Pet copyWith({
    String? id,
    String? name,
    String? category,
    String? breed,
    int? age,
    double? weight,
    String? imagePath,
    bool? isFavorite,
    String? careNotes,
    String? notes,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      careNotes: careNotes ?? notes ?? this.careNotes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'breed': breed,
      'age': age,
      'weight': weight,
      'imagePath': imagePath,
      'isFavorite': isFavorite,
      'careNotes': careNotes,
      'notes': careNotes,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'Dog',
      breed: map['breed'] ?? '',
      age: (map['age'] is int)
          ? map['age']
          : int.tryParse(map['age']?.toString() ?? '0') ?? 0,
      weight: (map['weight'] is num)
          ? (map['weight'] as num).toDouble()
          : double.tryParse(map['weight']?.toString() ?? '0') ?? 0.0,
      imagePath: map['imagePath'] ?? '🐶',
      isFavorite: map['isFavorite'] ?? false,
      careNotes: map['careNotes'] ?? map['notes'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Pet.fromJson(String source) => Pet.fromMap(json.decode(source));
}