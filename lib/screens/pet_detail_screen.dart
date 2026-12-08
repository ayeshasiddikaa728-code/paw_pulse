import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/care_log.dart';
import '../models/pet.dart';
import '../providers/care_log_provider.dart';
import '../providers/pet_provider.dart';
import '../providers/profile_vet_provider.dart';
import '../providers/reminder_provider.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  late TextEditingController _notesController;

  // Feeding Calculator controls
  late TextEditingController _calcWeightController;
  late TextEditingController _calcAgeController;
  String _activityLevel = 'Normal'; // Low, Normal, Active
  int _calorieDensityPer100g = 360; // kcal per 100g food (dry/mixed default)

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.pet.careNotes);
    final initialWeight = widget.pet.weight > 0 ? widget.pet.weight : 3.5;
    final initialAge = widget.pet.age > 0 ? widget.pet.age.toString() : '1.0';
    _calcWeightController = TextEditingController(
      text: initialWeight.toString(),
    );
    _calcAgeController = TextEditingController(text: initialAge);
    _applyCategoryDefaultDensity(widget.pet.category);
  }

  void _applyCategoryDefaultDensity(String category) {
    switch (category) {
      case 'Cat':
        _calorieDensityPer100g = 350;
        break;
      case 'Bird':
        _calorieDensityPer100g = 320;
        break;
      case 'Dog':
        _calorieDensityPer100g = 370;
        break;
      case 'Other':
      default:
        _calorieDensityPer100g = 350;
        break;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _calcWeightController.dispose();
    _calcAgeController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Cat':
        return '🐱';
      case 'Bird':
        return '🦜';
      case 'Other':
        return '✨';
      case 'Dog':
      default:
        return '🐶';
    }
  }

  double? _extractWeightValue(CareLog log) {
    if (log.type != 'Weight') return null;
    final combined = '${log.title} ${log.notes}';
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(combined);
    if (match == null) return null;
    return double.tryParse(match.group(1)!);
  }

  Map<String, dynamic> _calculateFeedingPlan(String category) {
    final weight = double.tryParse(_calcWeightController.text.trim()) ??
        (widget.pet.weight > 0 ? widget.pet.weight : 3.0);
    final age = double.tryParse(_calcAgeController.text.trim()) ??
        (widget.pet.age > 0 ? widget.pet.age.toDouble() : 1.0);

    final safeWeight = weight.clamp(0.1, 120.0);
    final safeAge = age.clamp(0.05, 30.0);
    final isYoung = safeAge < 1.0;

    // Resting energy requirement (RER) approximation: 70 * (kg ^ 0.75)
    final powVal = safeWeight < 1.0
        ? safeWeight
        : (safeWeight * safeWeight * safeWeight).clamp(0.1, 1000000.0);
    // Smooth power approximation for 0.75 exponent
    final double rer;
    if (category == 'Bird') {
      rer = safeWeight * 110;
    } else {
      final sqrtW = safeWeight > 0 ? _approxPow075(safeWeight) : 1.0;
      rer = 70.0 * sqrtW;
    }

    double lifeMultiplier;
    if (category == 'Bird') {
      lifeMultiplier = _activityLevel == 'Active'
          ? 1.2
          : (_activityLevel == 'Low' ? 0.85 : 1.0);
    } else if (isYoung) {
      lifeMultiplier = 1.65;
    } else {
      switch (_activityLevel) {
        case 'Low':
          lifeMultiplier = 0.85;
          break;
        case 'Active':
          lifeMultiplier = 1.3;
          break;
        case 'Normal':
        default:
          lifeMultiplier = 1.1;
          break;
      }
    }

    final dailyKcal = (rer * lifeMultiplier).round().clamp(15, 6000);
    final density = _calorieDensityPer100g.clamp(80, 900);
    final gramsPerDay = ((dailyKcal / density) * 100).round().clamp(5, 3000);

    int mealsPerDay;
    if (category == 'Bird') {
      mealsPerDay = 2;
    } else if (isYoung) {
      mealsPerDay = 3;
    } else {
      mealsPerDay = 2;
    }

    final gramsPerMeal = (gramsPerDay / mealsPerDay).round().clamp(2, 2000);

    return {
      'weight': safeWeight,
      'age': safeAge,
      'isYoung': isYoung,
      'dailyKcal': dailyKcal,
      'gramsPerDay': gramsPerDay,
      'mealsPerDay': mealsPerDay,
      'gramsPerMeal': gramsPerMeal,
      'density': density,
    };
  }

  double _approxPow075(double x) {
    // sqrt(x) * sqrt(sqrt(x)) == x^(0.5 + 0.25) == x^0.75
    final s1 = _approxSqrt(x);
    final s2 = _approxSqrt(s1);
    return s1 * s2;
  }

  double _approxSqrt(double value) {
    if (value <= 0) return 0;
    double guess = value / 2.0;
    if (guess == 0) guess = 0.5;
    for (int i = 0; i < 12; i++) {
      guess = 0.5 * (guess + value / guess);
    }
    return guess;
  }

  Widget _buildFeedingCalculatorSection(Pet currentPet) {
    final plan = _calculateFeedingPlan(currentPet.category);
    final int dailyKcal = plan['dailyKcal'] as int;
    final int gramsPerDay = plan['gramsPerDay'] as int;
    final int mealsPerDay = plan['mealsPerDay'] as int;
    final int gramsPerMeal = plan['gramsPerMeal'] as int;
    final bool isYoung = plan['isYoung'] as bool;

    final planSummary =
        '${currentPet.name} Feeding Plan: ~$gramsPerDay g/day ($gramsPerMeal g x $mealsPerDay meals, ~$dailyKcal kcal/day, $_activityLevel activity)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Feeding & Portion Calculator 🥣💖',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF880E4F),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFFFC1CC).withValues(alpha: 0.75),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8DA1).withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _calcWeightController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Weight (kg)',
                        filled: true,
                        fillColor: const Color(0xFFFFF5F8),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _calcAgeController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Age (years)',
                        filled: true,
                        fillColor: const Color(0xFFFFF5F8),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Activity Level ⚡',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF880E4F),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: ['Low', 'Normal', 'Active'].map((level) {
                  final isSel = _activityLevel == level;
                  return ChoiceChip(
                    label: Text(level),
                    selected: isSel,
                    selectedColor: const Color(0xFFFF8DA1),
                    backgroundColor: const Color(0xFFFFF5F8),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSel ? Colors.white : const Color(0xFF880E4F),
                    ),
                    onSelected: (sel) {
                      if (sel) setState(() => _activityLevel = level);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Food Calorie Density',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF880E4F),
                    ),
                  ),
                  Text(
                    '$_calorieDensityPer100g kcal / 100g',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD81B60),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _calorieDensityPer100g.toDouble(),
                min: 100,
                max: 550,
                divisions: 18,
                activeColor: const Color(0xFFD81B60),
                inactiveColor: const Color(0xFFFFC1CC),
                onChanged: (val) {
                  setState(() => _calorieDensityPer100g = val.round());
                },
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFE5EC), Color(0xFFFFF5F8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _portionMetricTile(
                          label: 'Daily Food',
                          value: '$gramsPerDay g',
                        ),
                        _portionMetricTile(
                          label: 'Calories',
                          value: '$dailyKcal kcal',
                        ),
                        _portionMetricTile(
                          label: 'Per Meal',
                          value: '$gramsPerMeal g',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isYoung
                          ? '🌱 Growing stage tip: Split into $mealsPerDay smaller meals across the day.'
                          : '🍽️ Suggested schedule: Serve in $mealsPerDay balanced portions per day.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF880E4F),
                        side: const BorderSide(color: Color(0xFFFFC1CC)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text(
                        'Copy Plan',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: planSummary));
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF880E4F),
                            content: Text('Feeding portion plan copied! 🥣📋'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8DA1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.bookmark_add_rounded, size: 16),
                      label: const Text(
                        'Save to Notes',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        final currentText = _notesController.text.trim();
                        final updatedText = currentText.isEmpty
                            ? planSummary
                            : '$currentText\n$planSummary';
                        _notesController.text = updatedText;
                        Provider.of<PetProvider>(context, listen: false)
                            .updatePet(currentPet.copyWith(careNotes: updatedText));
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF880E4F),
                            content: Text('Feeding plan added to Care Notes! 💖'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget _portionMetricTile({required String label, required String value}) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFFD81B60),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF880E4F),
          ),
        ),
      ],
    );
  }

  String _buildSummaryText(Pet currentPet, List<CareLog> petLogs) {
    final reminderProvider =
    Provider.of<ReminderProvider>(context, listen: false);
    final pvProvider =
    Provider.of<ProfileVetProvider>(context, listen: false);

    final petReminders = reminderProvider.reminders
        .where((r) =>
    r.petName.trim().toLowerCase() ==
        currentPet.name.trim().toLowerCase())
        .toList();

    final owner = pvProvider.ownerProfile;
    final vets = pvProvider.vets;
    final plan = _calculateFeedingPlan(currentPet.category);

    final buffer = StringBuffer();
    buffer.writeln('🐾 PAWPULSE PET CARE SUMMARY');
    buffer.writeln('==============================');
    buffer.writeln('Name: ${currentPet.name}');
    buffer.writeln(
      'Category & Breed: ${currentPet.category} • ${currentPet.breed.isEmpty ? 'Mixed / Cute' : currentPet.breed}',
    );
    if (currentPet.age > 0) {
      buffer.writeln('Age: ${currentPet.age} yrs');
    }
    buffer.writeln(
      'Weight & Status: ${currentPet.weight} kg (${currentPet.healthStatus})',
    );
    buffer.writeln(
      'Daily Feeding Target: ~${plan['gramsPerDay']} g/day (${plan['gramsPerMeal']} g x ${plan['mealsPerDay']} meals, ~${plan['dailyKcal']} kcal/day)',
    );
    if (currentPet.careNotes.trim().isNotEmpty) {
      buffer.writeln('Care Notes: ${currentPet.careNotes.trim()}');
    }

    buffer.writeln('\n📋 CARE & HEALTH LOGS (${petLogs.length})');
    if (petLogs.isEmpty) {
      buffer.writeln('• No health logs recorded.');
    } else {
      for (final log in petLogs.take(10)) {
        final notePart =
        log.notes.trim().isNotEmpty ? ' — ${log.notes.trim()}' : '';
        buffer.writeln(
          '• [${log.type}] ${log.title} (${_formatDate(log.date)})$notePart',
        );
      }
    }

    buffer.writeln(
      '\n⏰ REMINDERS FOR ${currentPet.name.toUpperCase()} (${petReminders.length})',
    );
    if (petReminders.isEmpty) {
      buffer.writeln('• No reminders for this pet.');
    } else {
      for (final rem in petReminders.take(8)) {
        final doneMark = rem.isCompleted ? '✅ Done' : '⏳ ${rem.statusLabel}';
        buffer.writeln(
          '• ${rem.title} [${rem.category}] — ${_formatDate(rem.dateTime)} ($doneMark)',
        );
      }
    }

    buffer.writeln('\n👩‍💼 OWNER & EMERGENCY INFO');
    buffer.writeln('• Owner: ${owner.name}');
    if (owner.phone.trim().isNotEmpty) {
      buffer.writeln('• Phone: ${owner.phone.trim()}');
    }
    if (owner.emergencyContact.trim().isNotEmpty) {
      buffer.writeln('• Emergency Contact: ${owner.emergencyContact.trim()}');
    }
    if (owner.address.trim().isNotEmpty) {
      buffer.writeln('• Address: ${owner.address.trim()}');
    }

    buffer.writeln('\n🩺 TRUSTED VETS (${vets.length})');
    if (vets.isEmpty) {
      buffer.writeln('• No vets saved.');
    } else {
      for (final vet in vets) {
        buffer.writeln(
          '• ${vet.name} (${vet.clinicName}) — ${vet.phone} [${vet.specialty}]',
        );
      }
    }

    return buffer.toString().trim();
  }

  void _openSummarySheet(Pet currentPet, List<CareLog> petLogs) {
    final summaryText = _buildSummaryText(currentPet, petLogs);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF0F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${currentPet.name}\'s Care Summary 📄💖',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD81B60),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF880E4F)),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFFFC1CC).withValues(alpha: 0.8),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SelectableText(
                      summaryText,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Color(0xFF4A0E2E),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8DA1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text(
                    'Copy Full Summary 📋',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: summaryText));
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF880E4F),
                        content: Text('Care summary copied to clipboard! 📋💖'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCareNotes(Pet currentPet) {
    final updatedPet = currentPet.copyWith(
      careNotes: _notesController.text.trim(),
    );
    Provider.of<PetProvider>(context, listen: false).updatePet(updatedPet);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF880E4F),
        content: Text('Care notes saved! 💕'),
      ),
    );
  }

  void _openAddCareLogSheet(Pet currentPet) {
    final titleController = TextEditingController();
    final logNotesController = TextEditingController();
    final types = ['Checkup', 'Vaccine', 'Weight', 'Grooming', 'Medicine'];
    String selectedType = 'Checkup';
    DateTime selectedDate = DateTime.now();
    bool syncPetWeight = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF0F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Care / Health Log 📋💖',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFFD81B60),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Log Type 🏷️:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: types.map((t) {
                    final isSel = selectedType == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: isSel,
                      selectedColor: const Color(0xFFFF8DA1),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : Colors.black87,
                        fontSize: 12,
                      ),
                      onSelected: (bool sel) {
                        if (sel) setSheetState(() => selectedType = t);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  keyboardType: selectedType == 'Weight'
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: selectedType == 'Weight'
                        ? 'Weight in kg (e.g., 3.6) *'
                        : 'Title (e.g., Rabies Vaccine, Checkup) *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: logNotesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Notes / Vet Remarks (Optional)',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (selectedType == 'Weight') ...[
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFFD81B60),
                    title: Text(
                      'Update ${currentPet.name}\'s current weight',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                    value: syncPetWeight,
                    onChanged: (val) {
                      setSheetState(() => syncPetWeight = val ?? true);
                    },
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF880E4F),
                    side: const BorderSide(color: Color(0xFFFFC1CC)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  ),
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text('Date: ${_formatDate(selectedDate)}'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: sheetContext,
                      initialDate: selectedDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setSheetState(() => selectedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8DA1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final rawTitle = titleController.text.trim();
                      if (rawTitle.isNotEmpty) {
                        final formattedTitle = selectedType == 'Weight' &&
                            !rawTitle.toLowerCase().contains('kg')
                            ? '$rawTitle kg'
                            : rawTitle;

                        final newLog = CareLog(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          petId: currentPet.id,
                          type: selectedType,
                          title: formattedTitle,
                          notes: logNotesController.text.trim(),
                          date: selectedDate,
                        );

                        Provider.of<CareLogProvider>(context, listen: false).addLog(newLog);

                        if (selectedType == 'Weight' && syncPetWeight) {
                          final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(rawTitle);
                          final parsedWeight = match != null
                              ? double.tryParse(match.group(1)!)
                              : null;
                          if (parsedWeight != null && parsedWeight > 0) {
                            Provider.of<PetProvider>(context, listen: false).updatePet(
                              currentPet.copyWith(weight: parsedWeight),
                            );
                          }
                        }

                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: const Text(
                      'Save Health Log 💕',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeightHistorySection(Pet currentPet, List<CareLog> petLogs) {
    final weightLogs = petLogs
        .where((l) => l.type == 'Weight' && _extractWeightValue(l) != null)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (weightLogs.isEmpty) {
      return const SizedBox.shrink();
    }

    final values = weightLogs.map((l) => _extractWeightValue(l)!).toList();
    final latestWeight = values.last;
    final previousWeight = values.length > 1 ? values[values.length - 2] : null;
    final diff = previousWeight != null ? latestWeight - previousWeight : null;

    double maxVal = values.reduce((a, b) => a > b ? a : b);
    if (maxVal <= 0) maxVal = 1;

    String deltaText = 'First entry';
    Color deltaColor = const Color(0xFFD81B60);
    if (diff != null) {
      if (diff > 0) {
        deltaText = '+${diff.toStringAsFixed(2)} kg vs prev';
        deltaColor = Colors.teal.shade700;
      } else if (diff < 0) {
        deltaText = '${diff.toStringAsFixed(2)} kg vs prev';
        deltaColor = Colors.orange.shade800;
      } else {
        deltaText = '0.00 kg (Same)';
        deltaColor = Colors.blueGrey.shade700;
      }
    }

    final recentChronological = weightLogs.length > 6
        ? weightLogs.sublist(weightLogs.length - 6)
        : weightLogs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weight History & Mini Trend ⚖️📈',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF880E4F),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8DA1).withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Latest Logged Weight',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '${latestWeight.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: deltaColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      deltaText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: deltaColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 88,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: recentChronological.map((entry) {
                    final w = _extractWeightValue(entry)!;
                    final ratio = (w / maxVal).clamp(0.18, 1.0);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              w.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Flexible(
                              child: FractionallySizedBox(
                                heightFactor: ratio,
                                widthFactor: 0.72,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFFF8DA1), Color(0xFFD81B60)],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${entry.date.day}/${entry.date.month}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final careLogProvider = Provider.of<CareLogProvider>(context);

    final Pet currentPet = petProvider.pets.firstWhere(
          (p) => p.id == widget.pet.id,
      orElse: () => widget.pet,
    );

    final petLogs = careLogProvider.logsForPet(currentPet.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${currentPet.name} ${_categoryEmoji(currentPet.category)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Export / Care Summary',
            icon: const Icon(Icons.summarize_rounded, color: Color(0xFF880E4F)),
            onPressed: () => _openSummarySheet(currentPet, petLogs),
          ),
          IconButton(
            icon: Icon(
              currentPet.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: currentPet.isFavorite ? Colors.amber : const Color(0xFFD81B60),
            ),
            onPressed: () => petProvider.toggleFavorite(currentPet.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pet Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFC1CC), Color(0xFFFF9EB5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _categoryEmoji(currentPet.category),
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentPet.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentPet.category} • ${currentPet.breed.isEmpty ? 'Mixed / Cute' : currentPet.breed}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF880E4F),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${currentPet.weight} kg • ${currentPet.healthStatus}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD81B60),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Quick Summary Export Strip
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF880E4F),
                  side: const BorderSide(color: Color(0xFFFFC1CC)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.ios_share_rounded, size: 18, color: Color(0xFFD81B60)),
                label: const Text(
                  'View & Copy Care Summary (Logs, Reminders & Vets)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                ),
                onPressed: () => _openSummarySheet(currentPet, petLogs),
              ),
            ),
            const SizedBox(height: 20),

            // Daily Feeding & Portion Calculator Section
            _buildFeedingCalculatorSection(currentPet),

            // Weight History & Mini Trend Section
            _buildWeightHistorySection(currentPet, petLogs),

            // Care Notes Section
            const Text(
              'Care Notes 📝💖',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF880E4F),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Write diet preferences, allergies, or daily care notes...',
                      filled: true,
                      fillColor: const Color(0xFFFFF0F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8DA1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _saveCareNotes(currentPet),
                      icon: const Icon(Icons.save_rounded, size: 18),
                      label: const Text('Save Notes', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Care & Health Log Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Care & Health Log 📋',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openAddCareLogSheet(currentPet),
                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD81B60), size: 18),
                  label: const Text(
                    'Add Log',
                    style: TextStyle(color: Color(0xFFD81B60), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (petLogs.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'No health or care logs recorded yet for ${currentPet.name}. Tap "Add Log" to track checkups, vaccines, or weight!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              )
            else
              ...petLogs.map((log) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8DA1).withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: log.typeColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(log.typeEmoji, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${log.type} • ${_formatDate(log.date)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: log.typeColor,
                              ),
                            ),
                            if (log.notes.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                log.notes,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.pinkAccent, size: 20),
                        onPressed: () {
                          final provider = Provider.of<CareLogProvider>(context, listen: false);
                          provider.deleteLog(log.id);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF880E4F),
                              content: Text('"${log.title}" deleted 🗑️'),
                              action: SnackBarAction(
                                label: 'UNDO ↩️',
                                textColor: const Color(0xFFFFC1CC),
                                onPressed: () => provider.restoreLog(log),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}