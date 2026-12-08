import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_vet_models.dart';

class ProfileVetProvider with ChangeNotifier {
  OwnerProfile _ownerProfile = OwnerProfile();
  List<Vet> _vets = [];

  static const String _ownerKey = 'paw_pulse_owner_profile_v1';
  static const String _vetsKey = 'paw_pulse_vets_v1';

  OwnerProfile get ownerProfile => _ownerProfile;

  List<Vet> get vets {
    final sorted = [..._vets];
    sorted.sort((a, b) => (b.isFavorite ? 1 : 0).compareTo(a.isFavorite ? 1 : 0));
    return sorted;
  }

  ProfileVetProvider() {
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final ownerJson = prefs.getString(_ownerKey);
    if (ownerJson != null) {
      _ownerProfile = OwnerProfile.fromJson(ownerJson);
    }

    final vetStrings = prefs.getStringList(_vetsKey);
    if (vetStrings != null) {
      _vets = vetStrings.map((s) => Vet.fromJson(s)).toList();
    }

    notifyListeners();
  }

  Future<void> updateOwnerProfile(OwnerProfile profile) async {
    _ownerProfile = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ownerKey, profile.toJson());
    notifyListeners();
  }

  Future<void> _saveVets() async {
    final prefs = await SharedPreferences.getInstance();
    final vetStrings = _vets.map((v) => v.toJson()).toList();
    await prefs.setStringList(_vetsKey, vetStrings);
  }

  void addVet(Vet vet) {
    _vets.add(vet);
    _saveVets();
    notifyListeners();
  }

  void updateVet(Vet updatedVet) {
    final index = _vets.indexWhere((v) => v.id == updatedVet.id);
    if (index != -1) {
      _vets[index] = updatedVet;
      _saveVets();
      notifyListeners();
    }
  }

  void toggleFavoriteVet(String id) {
    final index = _vets.indexWhere((v) => v.id == id);
    if (index != -1) {
      _vets[index] = _vets[index].copyWith(isFavorite: !_vets[index].isFavorite);
      _saveVets();
      notifyListeners();
    }
  }

  void deleteVet(String id) {
    _vets.removeWhere((v) => v.id == id);
    _saveVets();
    notifyListeners();
  }

  void restoreVet(Vet vet) {
    _vets.add(vet);
    _saveVets();
    notifyListeners();
  }
}