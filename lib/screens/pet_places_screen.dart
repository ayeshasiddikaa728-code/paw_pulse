import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/pet_place.dart';
import '../providers/pet_place_provider.dart';

class PetPlacesScreen extends StatefulWidget {
  const PetPlacesScreen({super.key});

  @override
  State<PetPlacesScreen> createState() => _PetPlacesScreenState();
}

class _PetPlacesScreenState extends State<PetPlacesScreen> {
  String _selectedFilter = 'All'; // All, Pet Shop, Foster Home
  String _searchQuery = '';

  void _copyNumber(String name, String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF880E4F),
        content: Text('Copied $name ($phone)! 📋'),
      ),
    );
  }

  void _openPlaceForm({PetPlace? existingPlace}) {
    final isEditing = existingPlace != null;
    final nameController =
    TextEditingController(text: isEditing ? existingPlace.name : '');
    final areaController =
    TextEditingController(text: isEditing ? existingPlace.area : '');
    final phoneController =
    TextEditingController(text: isEditing ? existingPlace.phone : '');
    final servicesController =
    TextEditingController(text: isEditing ? existingPlace.services : '');
    final hoursOrRateController =
    TextEditingController(text: isEditing ? existingPlace.hoursOrRate : '');
    final notesController =
    TextEditingController(text: isEditing ? existingPlace.notes : '');

    String selectedType = isEditing
        ? existingPlace.type
        : (_selectedFilter == 'Foster Home' ? 'Foster Home' : 'Pet Shop');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF0F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final isShop = selectedType == 'Pet Shop';
          return Padding(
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
                  Text(
                    isEditing
                        ? 'Edit Place ✏️💖'
                        : 'Add Pet Shop / Foster Home 💖',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFFD81B60),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Select Type 🏷️:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: ['Pet Shop', 'Foster Home'].map((type) {
                      final isSel = selectedType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(
                            type == 'Pet Shop'
                                ? '🛍️ Pet Shop'
                                : '🏡 Foster Home',
                          ),
                          selected: isSel,
                          selectedColor: const Color(0xFFFF8DA1),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : const Color(0xFF880E4F),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (sel) {
                            if (sel) setSheetState(() => selectedType = type);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: isShop
                          ? 'Pet Shop Name *'
                          : 'Foster Home / Host Name *',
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
                    controller: areaController,
                    decoration: InputDecoration(
                      labelText: 'Location / Area (e.g., Zindabazar, Sylhet) *',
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
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number *',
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
                    controller: servicesController,
                    decoration: InputDecoration(
                      labelText: isShop
                          ? 'Available Items (Food, Litter, Toys...)'
                          : 'Foster Facilities (Cat/Dog Boarding, AC Room...)',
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
                    controller: hoursOrRateController,
                    decoration: InputDecoration(
                      labelText: isShop
                          ? 'Opening Hours (e.g., 10 AM - 10 PM)'
                          : 'Daily Charge / Rate (e.g., 400 BDT/day)',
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
                    controller: notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Extra Notes / Rules (Optional)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8DA1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (nameController.text.trim().isNotEmpty &&
                            phoneController.text.trim().isNotEmpty) {
                          final provider = Provider.of<PetPlaceProvider>(
                            context,
                            listen: false,
                          );
                          final placeData = PetPlace(
                            id: isEditing
                                ? existingPlace.id
                                : DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            name: nameController.text.trim(),
                            type: selectedType,
                            area: areaController.text.trim().isEmpty
                                ? 'Local Area'
                                : areaController.text.trim(),
                            phone: phoneController.text.trim(),
                            services: servicesController.text.trim(),
                            hoursOrRate: hoursOrRateController.text.trim(),
                            notes: notesController.text.trim(),
                            isFavorite:
                            isEditing ? existingPlace.isFavorite : false,
                          );

                          if (isEditing) {
                            provider.updatePlace(placeData);
                          } else {
                            provider.addPlace(placeData);
                          }
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      child: Text(
                        isEditing ? 'Update Info 💖' : 'Save Place 💕',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _deleteWithUndo(PetPlace place) {
    final provider = Provider.of<PetPlaceProvider>(context, listen: false);
    provider.deletePlace(place.id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF880E4F),
        content: Text('"${place.name}" removed 🗑️'),
        action: SnackBarAction(
          label: 'UNDO ↩️',
          textColor: const Color(0xFFFFC1CC),
          onPressed: () => provider.restorePlace(place),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = Provider.of<PetPlaceProvider>(context);
    final q = _searchQuery.trim().toLowerCase();

    final filteredPlaces = placeProvider.places.where((p) {
      if (_selectedFilter != 'All' && p.type != _selectedFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        return p.name.toLowerCase().contains(q) ||
            p.area.toLowerCase().contains(q) ||
            p.services.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF6F9),
        title: const Text(
          'Pet Shops & Foster 🛍️🏡',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF880E4F),
          ),
        ),
      ),
      body: Column(
        children: [
          // Summary Strip
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE5EC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '🛍️ Pet Shops: ${placeProvider.petShops.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '🏡 Foster Homes: ${placeProvider.fosterHomes.length}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search by shop, foster home, area, or service... 🔍',
                prefixIcon: const Icon(Icons.search, color: Color(0xFFFF8DA1)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['All', 'Pet Shop', 'Foster Home'].map((filter) {
                final isSel = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      filter == 'Pet Shop'
                          ? '🛍️ Pet Shops'
                          : (filter == 'Foster Home'
                          ? '🏡 Foster Homes'
                          : 'All (${placeProvider.places.length})'),
                    ),
                    selected: isSel,
                    selectedColor: const Color(0xFFFF8DA1),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSel ? Colors.white : const Color(0xFF880E4F),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (sel) {
                      if (sel) setState(() => _selectedFilter = filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // List
          Expanded(
            child: filteredPlaces.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🛍️🏡', style: TextStyle(fontSize: 44)),
                    const SizedBox(height: 10),
                    const Text(
                      'No places found yet!',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap "+ Add Place" to save nearby pet shops and trusted foster homes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 84),
              itemCount: filteredPlaces.length,
              itemBuilder: (context, index) {
                final place = filteredPlaces[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFFFC1CC).withValues(alpha: 0.6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8DA1)
                            .withValues(alpha: 0.12),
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
                            decoration: BoxDecoration(
                              color: place.typeColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                place.typeEmoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF880E4F),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '📍 ${place.area}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              place.isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: place.isFavorite
                                  ? Colors.amber
                                  : Colors.grey.shade400,
                            ),
                            onPressed: () =>
                                placeProvider.toggleFavorite(place.id),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFF8DA1),
                              size: 20,
                            ),
                            onPressed: () =>
                                _openPlaceForm(existingPlace: place),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.pinkAccent,
                              size: 20,
                            ),
                            onPressed: () => _deleteWithUndo(place),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                              place.typeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${place.typeEmoji} ${place.type}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: place.typeColor,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () =>
                                _copyNumber(place.name, place.phone),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                Colors.teal.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '📞 ${place.phone} (Tap to copy)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal.shade700,
                                ),
                              ),
                            ),
                          ),
                          if (place.hoursOrRate.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0F5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                place.isPetShop
                                    ? '🕒 ${place.hoursOrRate}'
                                    : '💰 ${place.hoursOrRate}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF880E4F),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (place.services.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          place.isPetShop
                              ? '🛒 Items: ${place.services}'
                              : '🛏️ Facilities: ${place.services}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF5D1049),
                          ),
                        ),
                      ],
                      if (place.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '📝 ${place.notes}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF8DA1),
        foregroundColor: Colors.white,
        onPressed: () => _openPlaceForm(),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text(
          'Add Place',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}