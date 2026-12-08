import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet_place.dart';

class PetPlaceProvider with ChangeNotifier {
  List<PetPlace> _places = [];
  static const String _storageKey = 'paw_pulse_pet_places_v1';

  PetPlaceProvider() {
    loadPlaces();
  }

  List<PetPlace> get places => _places;

  List<PetPlace> get petShops =>
      _places.where((p) => p.type == 'Pet Shop').toList();

  List<PetPlace> get fosterHomes =>
      _places.where((p) => p.type == 'Foster Home').toList();

  Future<void> loadPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? placeStrings = prefs.getStringList(_storageKey);
    if (placeStrings != null) {
      _places = placeStrings.map((s) => PetPlace.fromJson(s)).toList();
    } else {
      _places = [
        PetPlace(
          id: 'sample_shop_1',
          name: 'Sylhet Pet Corner',
          type: 'Pet Shop',
          area: 'Zindabazar, Sylhet',
          phone: '01700-000001',
          services: 'Cat Food, Litter, Toys, Grooming Items',
          hoursOrRate: '10:00 AM - 10:00 PM',
          notes: 'Home delivery available inside city',
          isFavorite: true,
        ),
        PetPlace(
          id: 'sample_foster_1',
          name: 'Cozy Paws Foster Care',
          type: 'Foster Home',
          area: 'Amberkhana, Sylhet',
          phone: '01700-000002',
          services: 'Cat & Kitten Boarding, Daily Updates',
          hoursOrRate: '400 BDT / day',
          notes: 'Vaccination card required before check-in',
          isFavorite: true,
        ),
      ];
      await _savePlaces();
    }
    notifyListeners();
  }

  Future<void> _savePlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> placeStrings = _places.map((p) => p.toJson()).toList();
    await prefs.setStringList(_storageKey, placeStrings);
  }

  void addPlace(PetPlace place) {
    _places.insert(0, place);
    _savePlaces();
    notifyListeners();
  }

  void updatePlace(PetPlace updated) {
    final index = _places.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _places[index] = updated;
      _savePlaces();
      notifyListeners();
    }
  }

  void toggleFavorite(String id) {
    final index = _places.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = _places[index];
      _places[index] = current.copyWith(isFavorite: !current.isFavorite);
      _savePlaces();
      notifyListeners();
    }
  }

  void deletePlace(String id) {
    _places.removeWhere((p) => p.id == id);
    _savePlaces();
    notifyListeners();
  }

  void restorePlace(PetPlace place) {
    _places.insert(0, place);
    _savePlaces();
    notifyListeners();
  }
}