import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/care_log.dart';

class CareLogProvider with ChangeNotifier {
  List<CareLog> _logs = [];
  static const String _storageKey = 'paw_pulse_care_logs_v1';

  CareLogProvider() {
    loadLogs();
  }

  List<CareLog> logsForPet(String petId) {
    final petLogs = _logs.where((l) => l.petId == petId).toList();
    petLogs.sort((a, b) => b.date.compareTo(a.date));
    return petLogs;
  }

  Future<void> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? logStrings = prefs.getStringList(_storageKey);
    if (logStrings != null) {
      _logs = logStrings.map((s) => CareLog.fromJson(s)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> logStrings = _logs.map((l) => l.toJson()).toList();
    await prefs.setStringList(_storageKey, logStrings);
  }

  void addLog(CareLog log) {
    _logs.add(log);
    _saveLogs();
    notifyListeners();
  }

  void deleteLog(String id) {
    _logs.removeWhere((l) => l.id == id);
    _saveLogs();
    notifyListeners();
  }

  void restoreLog(CareLog log) {
    _logs.add(log);
    _saveLogs();
    notifyListeners();
  }
}