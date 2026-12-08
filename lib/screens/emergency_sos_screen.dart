import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../providers/profile_vet_provider.dart';

class EmergencySosScreen extends StatefulWidget {
  final Pet? initialPet;

  const EmergencySosScreen({super.key, this.initialPet});

  @override
  State<EmergencySosScreen> createState() => _EmergencySosScreenState();
}

class _EmergencySosScreenState extends State<EmergencySosScreen> {
  String? _selectedPetId;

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

  void _copyValue(String label, String value) {
    if (value.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: value.trim()));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF880E4F),
        content: Text('$label copied (${value.trim()})! 📋🚨'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final profileVetProvider = Provider.of<ProfileVetProvider>(context);

    final pets = petProvider.pets;
    final owner = profileVetProvider.ownerProfile;
    final vets = profileVetProvider.vets;

    Pet? activePet;
    if (pets.isNotEmpty) {
      if (_selectedPetId != null) {
        activePet = pets.firstWhere(
              (p) => p.id == _selectedPetId,
          orElse: () => pets.first,
        );
      } else if (widget.initialPet != null) {
        activePet = pets.firstWhere(
              (p) => p.id == widget.initialPet!.id,
          orElse: () => pets.first,
        );
      } else {
        activePet = pets.firstWhere(
              (p) => p.isFavorite,
          orElse: () => pets.first,
        );
      }
    }

    final emergencyPhone = owner.emergencyContact.trim().isNotEmpty
        ? owner.emergencyContact.trim()
        : owner.phone.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD81B60),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.sos_rounded, size: 28),
            SizedBox(width: 8),
            Text(
              'QUICK EMERGENCY SOS',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Close SOS Mode',
            icon: const Icon(Icons.close_rounded, size: 26),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // High-Visibility SOS Header Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD81B60), Color(0xFFFF6B8B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD81B60).withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🚨 EMERGENCY PET & CONTACT CARD',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap any phone number below to copy immediately for urgent vet visits or help.',
                      style: TextStyle(
                        color: Color(0xFFFFF0F5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pet Selector (if multiple pets exist)
              if (pets.length > 1) ...[
                const Text(
                  'Select Pet for SOS 🐾:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: pets.length,
                    itemBuilder: (context, index) {
                      final p = pets[index];
                      final isSel = activePet?.id == p.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${_categoryEmoji(p.category)} ${p.name}'),
                          selected: isSel,
                          selectedColor: const Color(0xFFD81B60),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSel ? Colors.white : const Color(0xFF880E4F),
                          ),
                          onSelected: (sel) {
                            if (sel) {
                              setState(() => _selectedPetId = p.id);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // 1. Large Pet Info Card
              const Text(
                '🐾 PET INFORMATION',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF880E4F),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFFF8DA1),
                    width: 1.5,
                  ),
                ),
                child: activePet == null
                    ? const Text(
                  'No pet profile added yet.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE5EC),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _categoryEmoji(activePet.category),
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activePet.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF880E4F),
                                ),
                              ),
                              Text(
                                '${activePet.category} • ${activePet.breed.isEmpty ? 'Mixed / Cute' : activePet.breed}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFD81B60),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _sosBadge(
                          'Weight: ${activePet.weight} kg',
                        ),
                        if (activePet.age > 0)
                          _sosBadge(
                            'Age: ${activePet.age} yrs',
                          ),
                        _sosBadge(
                          'Status: ${activePet.healthStatus}',
                        ),
                      ],
                    ),
                    if (activePet.careNotes.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF5F8),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '🩺 Care / Allergy Notes: ${activePet.careNotes.trim()}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5D1049),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Owner Emergency Contact Card
              const Text(
                '👩‍💼 OWNER EMERGENCY CONTACT',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF880E4F),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFFF8DA1),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      owner.name.trim().isNotEmpty
                          ? owner.name.trim()
                          : 'Owner Name Not Set',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (emergencyPhone.isNotEmpty)
                      InkWell(
                        onTap: () =>
                            _copyValue('Emergency Number', emergencyPhone),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE5EC),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '📞 $emergencyPhone',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFD81B60),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.copy_rounded,
                                color: Color(0xFFD81B60),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const Text(
                        'No emergency phone saved in Owner Profile.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (owner.phone.trim().isNotEmpty &&
                        owner.phone.trim() != emergencyPhone) ...[
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () =>
                            _copyValue('Owner Phone', owner.phone.trim()),
                        child: Text(
                          '📱 Primary Phone: ${owner.phone.trim()} (Tap to copy)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF880E4F),
                          ),
                        ),
                      ),
                    ],
                    if (owner.address.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '📍 Address: ${owner.address.trim()}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Nearby / Saved Vets Emergency Numbers
              const Text(
                '🩺 NEARBY & SAVED VETS (SOS)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF880E4F),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              if (vets.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Text(
                    'No vets saved yet. Add nearby vets in the Vets tab for quick SOS access.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ...vets.map((vet) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFFFC1CC),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vet.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF880E4F),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '🏥 ${vet.clinicName}${vet.specialty.trim().isNotEmpty ? ' • ${vet.specialty.trim()}' : ''}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5D1049),
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => _copyValue(vet.name, vet.phone),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '📞 ${vet.phone}',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.teal.shade800,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.copy_rounded,
                                  color: Colors.teal.shade800,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sosBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF880E4F),
        ),
      ),
    );
  }
}