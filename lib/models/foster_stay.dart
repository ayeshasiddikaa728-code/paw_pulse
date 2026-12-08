import 'dart:convert';

class FosterChecklistItem {
  final String id;
  final String label;
  final bool isPacked;

  FosterChecklistItem({
    required this.id,
    required this.label,
    this.isPacked = false,
  });

  FosterChecklistItem copyWith({
    String? id,
    String? label,
    bool? isPacked,
  }) {
    return FosterChecklistItem(
      id: id ?? this.id,
      label: label ?? this.label,
      isPacked: isPacked ?? this.isPacked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'isPacked': isPacked,
    };
  }

  factory FosterChecklistItem.fromMap(Map<String, dynamic> map) {
    return FosterChecklistItem(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      isPacked: map['isPacked'] ?? false,
    );
  }
}

class FosterStay {
  final String id;
  final String petName;
  final String fosterHomeName;
  final String fosterPhone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final String emergencyInstructions;
  final List<FosterChecklistItem> checklist;
  final bool isCompleted;

  FosterStay({
    required this.id,
    required this.petName,
    required this.fosterHomeName,
    this.fosterPhone = '',
    required this.checkInDate,
    required this.checkOutDate,
    this.emergencyInstructions = '',
    required this.checklist,
    this.isCompleted = false,
  });

  int get stayDays {
    final start = DateTime(checkInDate.year, checkInDate.month, checkInDate.day);
    final end = DateTime(checkOutDate.year, checkOutDate.month, checkOutDate.day);
    final diff = end.difference(start).inDays;
    return diff < 1 ? 1 : diff;
  }

  int get packedCount => checklist.where((item) => item.isPacked).length;

  double get packingProgress =>
      checklist.isEmpty ? 0.0 : packedCount / checklist.length;

  static List<FosterChecklistItem> defaultChecklist() {
    final seed = DateTime.now().millisecondsSinceEpoch;
    return [
      FosterChecklistItem(id: '${seed}_1', label: 'খাবার (Food / Dry & Wet)'),
      FosterChecklistItem(id: '${seed}_2', label: 'লিটার ও স্কুপ (Litter & Scoop)'),
      FosterChecklistItem(id: '${seed}_3', label: 'খেলনা ও কমফোর্ট আইটেম (Toys)'),
      FosterChecklistItem(id: '${seed}_4', label: 'ভ্যাকসিন কার্ড (Vaccine Card)'),
    ];
  }

  FosterStay copyWith({
    String? id,
    String? petName,
    String? fosterHomeName,
    String? fosterPhone,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    String? emergencyInstructions,
    List<FosterChecklistItem>? checklist,
    bool? isCompleted,
  }) {
    return FosterStay(
      id: id ?? this.id,
      petName: petName ?? this.petName,
      fosterHomeName: fosterHomeName ?? this.fosterHomeName,
      fosterPhone: fosterPhone ?? this.fosterPhone,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      emergencyInstructions:
      emergencyInstructions ?? this.emergencyInstructions,
      checklist: checklist ?? this.checklist,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petName': petName,
      'fosterHomeName': fosterHomeName,
      'fosterPhone': fosterPhone,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'emergencyInstructions': emergencyInstructions,
      'checklist': checklist.map((c) => c.toMap()).toList(),
      'isCompleted': isCompleted,
    };
  }

  factory FosterStay.fromMap(Map<String, dynamic> map) {
    final rawList = (map['checklist'] as List?) ?? [];
    final parsedChecklist = rawList
        .map((item) => FosterChecklistItem.fromMap(
      Map<String, dynamic>.from(item as Map),
    ))
        .toList();

    return FosterStay(
      id: map['id'] ?? '',
      petName: map['petName'] ?? '',
      fosterHomeName: map['fosterHomeName'] ?? '',
      fosterPhone: map['fosterPhone'] ?? '',
      checkInDate: DateTime.tryParse(map['checkInDate'] ?? '') ?? DateTime.now(),
      checkOutDate: DateTime.tryParse(map['checkOutDate'] ?? '') ??
          DateTime.now().add(const Duration(days: 3)),
      emergencyInstructions: map['emergencyInstructions'] ?? '',
      checklist: parsedChecklist.isEmpty
          ? FosterStay.defaultChecklist()
          : parsedChecklist,
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory FosterStay.fromJson(String source) =>
      FosterStay.fromMap(json.decode(source));
}