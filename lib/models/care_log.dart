import 'dart:convert';
import 'package:flutter/material.dart';

class CareLog {
  final String id;
  final String petId;
  final String type; // Checkup, Vaccine, Weight, Grooming, Medicine
  final String title;
  final String notes;
  final DateTime date;

  CareLog({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    this.notes = '',
    required this.date,
  });

  String get typeEmoji {
    switch (type) {
      case 'Vaccine':
        return '💉';
      case 'Weight':
        return '⚖️';
      case 'Grooming':
        return '✂️';
      case 'Medicine':
        return '💊';
      case 'Checkup':
      default:
        return '🩺';
    }
  }

  Color get typeColor {
    switch (type) {
      case 'Vaccine':
        return Colors.purple.shade400;
      case 'Weight':
        return Colors.teal.shade400;
      case 'Grooming':
        return Colors.orange.shade400;
      case 'Medicine':
        return Colors.blueAccent;
      case 'Checkup':
      default:
        return const Color(0xFFD81B60);
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'type': type,
      'title': title,
      'notes': notes,
      'date': date.toIso8601String(),
    };
  }

  factory CareLog.fromMap(Map<String, dynamic> map) {
    return CareLog(
      id: map['id'] ?? '',
      petId: map['petId'] ?? '',
      type: map['type'] ?? 'Checkup',
      title: map['title'] ?? '',
      notes: map['notes'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory CareLog.fromJson(String source) => CareLog.fromMap(json.decode(source));
}