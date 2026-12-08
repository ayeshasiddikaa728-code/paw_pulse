import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/foster_stay.dart';
import '../providers/foster_stay_provider.dart';
import '../providers/pet_place_provider.dart';
import '../providers/pet_provider.dart';

class FosterStayScreen extends StatefulWidget {
  const FosterStayScreen({super.key});

  @override
  State<FosterStayScreen> createState() => _FosterStayScreenState();
}

class _FosterStayScreenState extends State<FosterStayScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _statusFilter = 'Active'; // Active, Completed, All

  String _formatDate(DateTime dt) {
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  void _copyStaySummary(FosterStay stay) {
    final buf = StringBuffer();
    buf.writeln('🏡 PAWPULSE FOSTER STAY & CHECKLIST');
    buf.writeln('====================================');
    buf.writeln('Pet: ${stay.petName}');
    buf.writeln('Foster Home: ${stay.fosterHomeName}');
    if (stay.fosterPhone.trim().isNotEmpty) {
      buf.writeln('Foster Phone: ${stay.fosterPhone.trim()}');
    }
    buf.writeln(
      'Check-in: ${_formatDate(stay.checkInDate)}  →  Check-out: ${_formatDate(stay.checkOutDate)} (${stay.stayDays} ${stay.stayDays == 1 ? 'day' : 'days'})',
    );
    buf.writeln('Status: ${stay.isCompleted ? 'Completed ✅' : 'Active / Upcoming 🏡'}');

    if (stay.emergencyInstructions.trim().isNotEmpty) {
      buf.writeln('\n🚨 EMERGENCY INSTRUCTIONS:');
      buf.writeln(stay.emergencyInstructions.trim());
    }

    buf.writeln(
      '\n🎒 PACKING CHECKLIST (${stay.packedCount}/${stay.checklist.length} packed):',
    );
    for (final item in stay.checklist) {
      final mark = item.isPacked ? '✅' : '⬜';
      buf.writeln('$mark ${item.label}');
    }

    Clipboard.setData(ClipboardData(text: buf.toString().trim()));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF880E4F),
        content: Text('Foster stay & checklist copied! 🏡📋'),
      ),
    );
  }

  void _openAddChecklistItemDialog(FosterStay stay) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFF5F8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Add Packing Item 🎒',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF880E4F),
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'e.g., Medicine, Collar, Bed...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8DA1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Provider.of<FosterStayProvider>(context, listen: false)
                    .addChecklistItem(stay.id, controller.text);
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openStayForm({FosterStay? existing}) {
    final isEditing = existing != null;
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    final placeProvider = Provider.of<PetPlaceProvider>(context, listen: false);

    final petNames = petProvider.pets.map((p) => p.name).toList();
    final fosterPlaces = placeProvider.fosterHomes;

    final petController = TextEditingController(
      text: isEditing
          ? existing.petName
          : (petNames.isNotEmpty ? petNames.first : ''),
    );
    final fosterNameController = TextEditingController(
      text: isEditing
          ? existing.fosterHomeName
          : (fosterPlaces.isNotEmpty ? fosterPlaces.first.name : ''),
    );
    final fosterPhoneController = TextEditingController(
      text: isEditing
          ? existing.fosterPhone
          : (fosterPlaces.isNotEmpty ? fosterPlaces.first.phone : ''),
    );
    final emergencyController = TextEditingController(
      text: isEditing ? existing.emergencyInstructions : '',
    );

    DateTime checkIn = isEditing ? existing.checkInDate : DateTime.now();
    DateTime checkOut = isEditing
        ? existing.checkOutDate
        : DateTime.now().add(const Duration(days: 3));

    List<FosterChecklistItem> editableChecklist = isEditing
        ? existing.checklist
        .map((c) => FosterChecklistItem(
      id: c.id,
      label: c.label,
      isPacked: c.isPacked,
    ))
        .toList()
        : FosterStay.defaultChecklist();

    final newItemController = TextEditingController();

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
                Text(
                  isEditing
                      ? 'Edit Foster Stay ✏️🏡'
                      : 'New Foster Stay Booking 🏡💖',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFFD81B60),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: petController,
                  decoration: InputDecoration(
                    labelText: 'Pet Name *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (petNames.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: petNames.map((name) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            backgroundColor: Colors.white,
                            label: Text(
                              '🐾 $name',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            onPressed: () {
                              setSheetState(() => petController.text = name);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: fosterNameController,
                  decoration: InputDecoration(
                    labelText: 'Foster Home / Host Name *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (fosterPlaces.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: fosterPlaces.map((place) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            backgroundColor: Colors.white,
                            label: Text(
                              '🏡 ${place.name}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            onPressed: () {
                              setSheetState(() {
                                fosterNameController.text = place.name;
                                if (place.phone.isNotEmpty) {
                                  fosterPhoneController.text = place.phone;
                                }
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: fosterPhoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Foster Host Phone (Optional)',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF880E4F),
                          side: const BorderSide(color: Color(0xFFFFC1CC)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 10,
                          ),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 16),
                        label: Text(
                          'In: ${_formatDate(checkIn)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: sheetContext,
                            initialDate: checkIn,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              checkIn = picked;
                              if (checkOut.isBefore(checkIn)) {
                                checkOut = checkIn.add(const Duration(days: 1));
                              }
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF880E4F),
                          side: const BorderSide(color: Color(0xFFFFC1CC)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 10,
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: Text(
                          'Out: ${_formatDate(checkOut)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: sheetContext,
                            initialDate: checkOut.isBefore(checkIn)
                                ? checkIn
                                : checkOut,
                            firstDate: checkIn,
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setSheetState(() => checkOut = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emergencyController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText:
                    'Emergency Instructions (Diet, Allergy, Vet Info)',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Packing Checklist 🎒:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF880E4F),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ...editableChecklist.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: const Color(0xFFD81B60),
                          title: Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF880E4F),
                              decoration: item.isPacked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          value: item.isPacked,
                          onChanged: (val) {
                            setSheetState(() {
                              editableChecklist[idx] = item.copyWith(
                                isPacked: val ?? false,
                              );
                            });
                          },
                        );
                      }),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: newItemController,
                              decoration: InputDecoration(
                                hintText: 'Add extra item...',
                                isDense: true,
                                filled: true,
                                fillColor: const Color(0xFFFFF5F8),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle_rounded,
                              color: Color(0xFFD81B60),
                            ),
                            onPressed: () {
                              final txt = newItemController.text.trim();
                              if (txt.isNotEmpty) {
                                setSheetState(() {
                                  editableChecklist.add(
                                    FosterChecklistItem(
                                      id: '${DateTime.now().millisecondsSinceEpoch}_${editableChecklist.length}',
                                      label: txt,
                                      isPacked: false,
                                    ),
                                  );
                                  newItemController.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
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
                      final petName = petController.text.trim();
                      final fosterName = fosterNameController.text.trim();
                      if (petName.isNotEmpty && fosterName.isNotEmpty) {
                        final provider = Provider.of<FosterStayProvider>(
                          context,
                          listen: false,
                        );
                        final data = FosterStay(
                          id: isEditing
                              ? existing.id
                              : DateTime.now()
                              .millisecondsSinceEpoch
                              .toString(),
                          petName: petName,
                          fosterHomeName: fosterName,
                          fosterPhone: fosterPhoneController.text.trim(),
                          checkInDate: checkIn,
                          checkOutDate: checkOut.isBefore(checkIn)
                              ? checkIn
                              : checkOut,
                          emergencyInstructions: emergencyController.text.trim(),
                          checklist: editableChecklist,
                          isCompleted:
                          isEditing ? existing.isCompleted : false,
                        );

                        if (isEditing) {
                          provider.updateStay(data);
                        } else {
                          provider.addStay(data);
                        }
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(
                      isEditing ? 'Update Stay 💖' : 'Save Foster Stay 💕',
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stayProvider = Provider.of<FosterStayProvider>(context);

    final filteredStays = stayProvider.stays.where((s) {
      if (_statusFilter == 'Active') return !s.isCompleted;
      if (_statusFilter == 'Completed') return s.isCompleted;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF6F9),
        title: const Text(
          'Foster Stay & Checklist 🏡💖',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF880E4F),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: ['Active', 'Completed', 'All'].map((tab) {
                final isSel = _statusFilter == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tab),
                    selected: isSel,
                    selectedColor: const Color(0xFFFF8DA1),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSel ? Colors.white : const Color(0xFF880E4F),
                    ),
                    onSelected: (sel) {
                      if (sel) setState(() => _statusFilter = tab);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: filteredStays.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🏡🎒', style: TextStyle(fontSize: 44)),
                    const SizedBox(height: 10),
                    const Text(
                      'No foster stay bookings here yet!',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap "+ New Stay" to track check-in/out dates, emergency instructions, and packing items.',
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
              itemCount: filteredStays.length,
              itemBuilder: (context, index) {
                final stay = filteredStays[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFFFC1CC).withValues(alpha: 0.7),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8DA1)
                            .withValues(alpha: 0.14),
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
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0F5),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('🏡',
                                  style: TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${stay.petName} @ ${stay.fosterHomeName}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF880E4F),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '📅 ${_formatDate(stay.checkInDate)} → ${_formatDate(stay.checkOutDate)} (${stay.stayDays}d)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy Stay Summary',
                            icon: const Icon(
                              Icons.copy_rounded,
                              size: 19,
                              color: Color(0xFFD81B60),
                            ),
                            onPressed: () => _copyStaySummary(stay),
                          ),
                          IconButton(
                            tooltip: 'Edit Stay',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: Color(0xFFFF8DA1),
                            ),
                            onPressed: () =>
                                _openStayForm(existing: stay),
                          ),
                          IconButton(
                            tooltip: 'Delete Stay',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: Colors.pinkAccent,
                            ),
                            onPressed: () {
                              final prov =
                              Provider.of<FosterStayProvider>(
                                context,
                                listen: false,
                              );
                              prov.deleteStay(stay.id);
                              ScaffoldMessenger.of(context)
                                  .clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: const Color(0xFF880E4F),
                                  content: Text(
                                    'Stay for "${stay.petName}" deleted 🗑️',
                                  ),
                                  action: SnackBarAction(
                                    label: 'UNDO ↩️',
                                    textColor: const Color(0xFFFFC1CC),
                                    onPressed: () =>
                                        prov.restoreStay(stay),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      if (stay.fosterPhone.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '📞 Host Phone: ${stay.fosterPhone.trim()}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.teal.shade700,
                          ),
                        ),
                      ],

                      if (stay.emergencyInstructions.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE5EC),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '🚨 Emergency Instructions: ${stay.emergencyInstructions.trim()}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF880E4F),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '🎒 Packing Checklist (${stay.packedCount}/${stay.checklist.length})',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF880E4F),
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 26),
                            ),
                            onPressed: () =>
                                _openAddChecklistItemDialog(stay),
                            icon: const Icon(
                              Icons.add,
                              size: 16,
                              color: Color(0xFFD81B60),
                            ),
                            label: const Text(
                              'Add Item',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD81B60),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: stay.packingProgress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFFFF0F5),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFD81B60),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      ...stay.checklist.map((item) {
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity:
                          ListTileControlAffinity.leading,
                          activeColor: const Color(0xFFD81B60),
                          title: Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 13,
                              color: const Color(0xFF5D1049),
                              decoration: item.isPacked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          value: item.isPacked,
                          onChanged: (_) => stayProvider
                              .toggleChecklistItem(stay.id, item.id),
                        );
                      }),

                      const Divider(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            stay.isCompleted
                                ? 'Status: Completed ✅'
                                : 'Status: Active Stay',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: stay.isCompleted
                                  ? Colors.teal.shade700
                                  : const Color(0xFFD81B60),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                stayProvider.toggleCompleted(stay.id),
                            child: Text(
                              stay.isCompleted
                                  ? 'Reopen Stay'
                                  : 'Mark Completed',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                          ),
                        ],
                      ),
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
        onPressed: () => _openStayForm(),
        icon: const Icon(Icons.add_home_work_rounded),
        label: const Text(
          'New Stay',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}