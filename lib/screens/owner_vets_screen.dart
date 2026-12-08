import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/profile_vet_models.dart';
import '../providers/pet_provider.dart';
import '../providers/profile_vet_provider.dart';

class OwnerVetsScreen extends StatefulWidget {
  const OwnerVetsScreen({super.key});

  @override
  State<OwnerVetsScreen> createState() => _OwnerVetsScreenState();
}

class _OwnerVetsScreenState extends State<OwnerVetsScreen> {
  String _vetSearchQuery = '';

  void _copyNumber(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF880E4F),
        content: Text('Copied $label ($value)! 📋'),
      ),
    );
  }

  Vet? _findQuickVet(List<Vet> allVets) {
    if (allVets.isEmpty) return null;
    for (final vet in allVets) {
      if (vet.specialty.toLowerCase().contains('emergency') || vet.isFavorite) {
        return vet;
      }
    }
    return allVets.first;
  }

  void _openEditOwnerDialog(OwnerProfile currentProfile) {
    final nameController = TextEditingController(text: currentProfile.name);
    final phoneController = TextEditingController(text: currentProfile.phone);
    final emailController = TextEditingController(text: currentProfile.email);
    final addressController = TextEditingController(text: currentProfile.address);
    final emergencyController = TextEditingController(text: currentProfile.emergencyContact);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF0F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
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
                'Edit Pet Owner Profile 👩‍💼💖',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFFD81B60),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Owner Name *',
                  prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: 'Home Address',
                  prefixIcon: const Icon(Icons.location_on_outlined, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emergencyController,
                decoration: InputDecoration(
                  labelText: 'Emergency Contact (Name & Phone)',
                  prefixIcon: const Icon(Icons.emergency_outlined, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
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
                    final updated = OwnerProfile(
                      name: nameController.text.trim().isEmpty ? 'Pet Parent' : nameController.text.trim(),
                      phone: phoneController.text.trim(),
                      email: emailController.text.trim(),
                      address: addressController.text.trim(),
                      emergencyContact: emergencyController.text.trim(),
                    );
                    Provider.of<ProfileVetProvider>(context, listen: false).updateOwnerProfile(updated);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF880E4F),
                        content: Text('Owner profile saved! 💕'),
                      ),
                    );
                  },
                  child: const Text('Save Profile 💖', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _openVetForm({Vet? existingVet}) {
    final isEditing = existingVet != null;
    final nameController = TextEditingController(text: isEditing ? existingVet.name : '');
    final clinicController = TextEditingController(text: isEditing ? existingVet.clinicName : '');
    final phoneController = TextEditingController(text: isEditing ? existingVet.phone : '');
    final addressController = TextEditingController(text: isEditing ? existingVet.address : '');
    final notesController = TextEditingController(text: isEditing ? existingVet.notes : '');

    final specialties = ['General Vet', 'Cat Specialist', 'Dog Specialist', 'Surgery & Care', 'Emergency'];
    String selectedSpecialty = isEditing && specialties.contains(existingVet.specialty)
        ? existingVet.specialty
        : 'General Vet';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF0F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Vet Doctor 🩺✏️' : 'Add Trusted Vet 🩺💖',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFFD81B60),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Specialty 🏷️:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: specialties.map((spec) {
                    final isSel = selectedSpecialty == spec;
                    return ChoiceChip(
                      label: Text(spec),
                      selected: isSel,
                      selectedColor: const Color(0xFFFF8DA1),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(color: isSel ? Colors.white : Colors.black87, fontSize: 12),
                      onSelected: (bool selected) {
                        if (selected) setSheetState(() => selectedSpecialty = spec);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Doctor Name (e.g., Dr. Rahman) *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: clinicController,
                  decoration: InputDecoration(
                    labelText: 'Clinic / Hospital Name *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: 'Clinic Address / Location',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Visiting Hours / Notes',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 20),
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
                      if (nameController.text.trim().isNotEmpty && phoneController.text.trim().isNotEmpty) {
                        final provider = Provider.of<ProfileVetProvider>(context, listen: false);
                        final vetData = Vet(
                          id: isEditing ? existingVet.id : DateTime.now().millisecondsSinceEpoch.toString(),
                          name: nameController.text.trim(),
                          clinicName: clinicController.text.trim().isEmpty ? 'Pet Care Clinic' : clinicController.text.trim(),
                          specialty: selectedSpecialty,
                          phone: phoneController.text.trim(),
                          address: addressController.text.trim(),
                          notes: notesController.text.trim(),
                          isFavorite: isEditing ? existingVet.isFavorite : false,
                        );

                        if (isEditing) {
                          provider.updateVet(vetData);
                        } else {
                          provider.addVet(vetData);
                        }
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      isEditing ? 'Update Vet Info 💖' : 'Save Vet Doctor 💕',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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

  void _deleteVetWithUndo(Vet vet) {
    final provider = Provider.of<ProfileVetProvider>(context, listen: false);
    provider.deleteVet(vet.id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF880E4F),
        content: Text('${vet.name} removed 🗑️'),
        action: SnackBarAction(
          label: 'UNDO ↩️',
          textColor: const Color(0xFFFFC1CC),
          onPressed: () => provider.restoreVet(vet),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pvProvider = Provider.of<ProfileVetProvider>(context);
    final petProvider = Provider.of<PetProvider>(context);
    final owner = pvProvider.ownerProfile;
    final quickVet = _findQuickVet(pvProvider.vets);

    final filteredVets = pvProvider.vets.where((v) {
      final q = _vetSearchQuery.toLowerCase();
      return v.name.toLowerCase().contains(q) ||
          v.clinicName.toLowerCase().contains(q) ||
          v.specialty.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner & Vets 👩‍💼🩺', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emergency SOS / Quick Access Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4E1),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.sos_rounded, color: Color(0xFFD81B60), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Emergency SOS & Quick Access 🚨',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (owner.emergencyContact.isNotEmpty)
                    InkWell(
                      onTap: () => _copyNumber('Emergency Contact', owner.emergencyContact),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '🆘 Backup Contact: ${owner.emergencyContact} (Tap to copy)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF880E4F),
                          ),
                        ),
                      ),
                    ),
                  if (quickVet != null)
                    InkWell(
                      onTap: () => _copyNumber(quickVet.name, quickVet.phone),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '🩺 Priority Vet: ${quickVet.name} • 📞 ${quickVet.phone} (Tap to copy)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD81B60),
                          ),
                        ),
                      ),
                    )
                  else if (owner.emergencyContact.isEmpty)
                    Text(
                      'Add an emergency contact in your profile or save a vet below for instant access.',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pet Owner Profile Card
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('👩‍💼', style: TextStyle(fontSize: 32)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PET OWNER PROFILE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              owner.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Parent to ${petProvider.pets.length} ${petProvider.pets.length == 1 ? 'pet' : 'pets'} 🐾',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(backgroundColor: Colors.white),
                        icon: const Icon(Icons.edit_rounded, color: Color(0xFFD81B60)),
                        onPressed: () => _openEditOwnerDialog(owner),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _buildOwnerInfoRow(Icons.phone_rounded, owner.phone.isEmpty ? 'Add phone number' : owner.phone),
                        const Divider(height: 14),
                        _buildOwnerInfoRow(Icons.email_rounded, owner.email.isEmpty ? 'Add email address' : owner.email),
                        const Divider(height: 14),
                        _buildOwnerInfoRow(Icons.location_on_rounded, owner.address.isEmpty ? 'Add home address' : owner.address),
                        if (owner.emergencyContact.isNotEmpty) ...[
                          const Divider(height: 14),
                          _buildOwnerInfoRow(Icons.emergency_rounded, 'Emergency: ${owner.emergencyContact}'),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Trusted Vets Directory Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Trusted Vets Directory 🩺',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                Text(
                  '${pvProvider.vets.length} Saved',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD81B60),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Search Vets Bar
            if (pvProvider.vets.isNotEmpty) ...[
              TextField(
                onChanged: (val) => setState(() => _vetSearchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search vet by name, clinic or specialty... 🔍',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFFF8DA1)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Vets List
            filteredVets.isEmpty
                ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Text('🏥', style: TextStyle(fontSize: 42)),
                  const SizedBox(height: 10),
                  const Text(
                    'No vets added yet!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF880E4F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Keep your vet contacts handy for quick checkups and emergencies.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredVets.length,
              itemBuilder: (context, index) {
                final vet = filteredVets[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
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
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFE4E1),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('🩺', style: TextStyle(fontSize: 24)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vet.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF880E4F),
                                  ),
                                ),
                                Text(
                                  vet.clinicName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              vet.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                              color: vet.isFavorite ? Colors.amber : Colors.grey.shade400,
                            ),
                            onPressed: () => pvProvider.toggleFavoriteVet(vet.id),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Color(0xFFFF8DA1), size: 20),
                            onPressed: () => _openVetForm(existingVet: vet),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.pinkAccent, size: 20),
                            onPressed: () => _deleteVetWithUndo(vet),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '🏷️ ${vet.specialty}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD81B60),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _copyNumber(vet.name, vet.phone),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.teal.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '📞 ${vet.phone} (Tap to copy)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal.shade700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (vet.address.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '📍 ${vet.address}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                      if (vet.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '📝 ${vet.notes}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 70),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openVetForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Vet 🩺', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildOwnerInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFD81B60)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF880E4F),
            ),
          ),
        ),
      ],
    );
  }
}