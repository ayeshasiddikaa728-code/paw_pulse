import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/foster_stay.dart';

class FosterStayProvider with ChangeNotifier {
  List<FosterStay> _stays = [];
  static const String _storageKey = 'paw_pulse_foster_stays_v1';

  FosterStayProvider() {
    loadStays();
  }

  List<FosterStay> get stays => List.unmodifiable(_stays);

  List<FosterStay> get activeStays =>
      _stays.where((s) => !s.isCompleted).toList();

  Future<void> loadStays() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? items = prefs.getStringList(_storageKey);
    if (items != null) {
      _stays = items.map((s) => FosterStay.fromJson(s)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveStays() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = _stays.map((s) => s.toJson()).toList();
    await prefs.setStringList(_storageKey, items);
  }

  void addStay(FosterStay stay) {
    _stays.insert(0, stay);
    _saveStays();
    notifyListeners();
  }

  void updateStay(FosterStay updated) {
    final idx = _stays.indexWhere((s) => s.id == updated.id);
    if (idx != -1) {
      _stays[idx] = updated;
      _saveStays();
      notifyListeners();
    }
  }

  void toggleChecklistItem(String stayId, String itemId) {
    final idx = _stays.indexWhere((s) => s.id == stayId);
    if (idx == -1) return;

    final stay = _stays[idx];
    final updatedList = stay.checklist.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isPacked: !item.isPacked);
      }
      return item;
    }).toList();

    _stays[idx] = stay.copyWith(checklist: updatedList);
    _saveStays();
    notifyListeners();
  }

  void addChecklistItem(String stayId, String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;

    final idx = _stays.indexWhere((s) => s.id == stayId);
    if (idx == -1) return;

    final stay = _stays[idx];
    final newItem = FosterChecklistItem(
      id: '${DateTime.now().millisecondsSinceEpoch}_${stay.checklist.length}',
      label: trimmed,
      isPacked: false,
    );

    _stays[idx] = stay.copyWith(checklist: [...stay.checklist, newItem]);
    _saveStays();
    notifyListeners();
  }

  void toggleCompleted(String stayId) {
    final idx = _stays.indexWhere((s) => s.id == stayId);
    if (idx == -1) return;

    final stay = _stays[idx];
    _stays[idx] = stay.copyWith(isCompleted: !stay.isCompleted);
    _saveStays();
    notifyListeners();
  }

  void deleteStay(String stayId) {
    _stays.removeWhere((s) => s.id == stayId);
    _saveStays();
    notifyListeners();
  }

  void restoreStay(FosterStay stay) {
    _stays.insert(0, stay);
    _saveStays();
    notifyListeners();
  }
}