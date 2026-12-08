import 'dart:convert';
import 'package:flutter/material.dart';

class Reminder {
  final String id;
  final String petId;
  final String petName;
  final String title;
  final String category; // Feeding, Vaccine, Vet Visit, Medicine, Grooming
  final DateTime dateTime;
  final bool isCompleted;
  final String notes;

  Reminder({
    required this.id,
    this.petId = '',
    required this.petName,
    required this.title,
    this.category = 'Feeding',
    required this.dateTime,
    this.isCompleted = false,
    this.notes = '',
    String? type,
    DateTime? dueDate,
  })  : assert(true);

  String get type => category;

  DateTime get dueDate => dateTime;

  bool get isOverdue {
    if (isCompleted) return false;
    return dateTime.isBefore(DateTime.now());
  }

  bool get isDueSoon {
    if (isCompleted || isOverdue) return false;
    final diff = dateTime.difference(DateTime.now());
    return !diff.isNegative && diff.inHours <= 48;
  }

  String get statusLabel {
    if (isCompleted) return 'Completed';
    if (isOverdue) return 'Overdue';
    if (isDueSoon) return 'Due Soon';
    return 'Upcoming';
  }

  Color get statusBadgeColor {
    if (isCompleted) return Colors.teal;
    if (isOverdue) return Colors.redAccent;
    if (isDueSoon) return Colors.orange.shade700;
    return const Color(0xFFD81B60);
  }

  Color get badgeColor => statusBadgeColor;

  String get categoryEmoji {
    switch (category) {
      case 'Vaccine':
        return '💉';
      case 'Medicine':
        return '💊';
      case 'Grooming':
        return '✂️';
      case 'Vet Visit':
        return '🩺';
      case 'Feeding':
      default:
        return '🍖';
    }
  }

  String get typeEmoji => categoryEmoji;

  Color get categoryColor {
    switch (category) {
      case 'Vaccine':
        return Colors.purple.shade400;
      case 'Medicine':
        return Colors.blueAccent;
      case 'Grooming':
        return Colors.orange.shade400;
      case 'Vet Visit':
        return Colors.teal.shade500;
      case 'Feeding':
      default:
        return const Color(0xFFD81B60);
    }
  }

  Reminder copyWith({
    String? id,
    String? petId,
    String? petName,
    String? title,
    String? category,
    DateTime? dateTime,
    bool? isCompleted,
    String? notes,
    String? type,
    DateTime? dueDate,
  }) {
    return Reminder(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      title: title ?? this.title,
      category: category ?? type ?? this.category,
      dateTime: dateTime ?? dueDate ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'petName': petName,
      'title': title,
      'category': category,
      'type': category,
      'dateTime': dateTime.toIso8601String(),
      'dueDate': dateTime.toIso8601String(),
      'isCompleted': isCompleted,
      'notes': notes,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    final rawCategory = map['category'] ?? map['type'] ?? 'Feeding';
    final rawDate = map['dateTime'] ?? map['dueDate'] ?? map['date'] ?? '';
    return Reminder(
      id: map['id'] ?? '',
      petId: map['petId'] ?? '',
      petName: map['petName'] ?? '',
      title: map['title'] ?? '',
      category: rawCategory.toString(),
      dateTime: DateTime.tryParse(rawDate.toString()) ?? DateTime.now(),
      isCompleted: map['isCompleted'] ?? false,
      notes: map['notes'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Reminder.fromJson(String source) => Reminder.fromMap(json.decode(source));
}