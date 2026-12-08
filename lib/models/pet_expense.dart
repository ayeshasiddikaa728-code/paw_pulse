import 'dart:convert';
import 'package:flutter/material.dart';

class PetExpense {
  final String id;
  final String petName;
  final String category; // Food, Vaccine, Litter, Vet Visit, Foster Home, Other
  final String title;
  final double amount;
  final DateTime date;
  final String notes;

  PetExpense({
    required this.id,
    required this.petName,
    required this.category,
    required this.title,
    required this.amount,
    required this.date,
    this.notes = '',
  });

  String get categoryEmoji {
    switch (category) {
      case 'Food':
        return '🥣';
      case 'Vaccine':
        return '💉';
      case 'Litter':
        return '🧹';
      case 'Vet Visit':
        return '🩺';
      case 'Foster Home':
        return '🏡';
      case 'Other':
      default:
        return '🛍️';
    }
  }

  Color get categoryColor {
    switch (category) {
      case 'Food':
        return const Color(0xFFD81B60);
      case 'Vaccine':
        return Colors.purple.shade600;
      case 'Litter':
        return Colors.teal.shade700;
      case 'Vet Visit':
        return Colors.redAccent;
      case 'Foster Home':
        return Colors.indigo.shade600;
      case 'Other':
      default:
        return const Color(0xFF880E4F);
    }
  }

  PetExpense copyWith({
    String? id,
    String? petName,
    String? category,
    String? title,
    double? amount,
    DateTime? date,
    String? notes,
  }) {
    return PetExpense(
      id: id ?? this.id,
      petName: petName ?? this.petName,
      category: category ?? this.category,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petName': petName,
      'category': category,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory PetExpense.fromMap(Map<String, dynamic> map) {
    return PetExpense(
      id: map['id'] ?? '',
      petName: map['petName'] ?? '',
      category: map['category'] ?? 'Food',
      title: map['title'] ?? '',
      amount: (map['amount'] is num)
          ? (map['amount'] as num).toDouble()
          : double.tryParse('${map['amount']}') ?? 0.0,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      notes: map['notes'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory PetExpense.fromJson(String source) =>
      PetExpense.fromMap(json.decode(source));
}