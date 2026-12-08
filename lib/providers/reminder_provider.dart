import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder.dart';

class ReminderProvider with ChangeNotifier {
  List<Reminder> _reminders = [];
  static const String _storageKey = 'paw_pulse_reminders_v1';

  ReminderProvider() {
    loadReminders();
  }

  List<Reminder> get reminders => _reminders;

  List<Reminder> get upcomingReminders {
    final pending = _reminders.where((r) => !r.isCompleted).toList();
    pending.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return pending;
  }

  int get upcomingCount => upcomingReminders.length;

  int get urgentCount {
    return _reminders
        .where((r) => !r.isCompleted && (r.isOverdue || r.isDueSoon))
        .length;
  }

  Future<void> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? reminderStrings = prefs.getStringList(_storageKey);
    if (reminderStrings != null) {
      _reminders = reminderStrings.map((s) => Reminder.fromJson(s)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> reminderStrings = _reminders.map((r) => r.toJson()).toList();
    await prefs.setStringList(_storageKey, reminderStrings);
  }

  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    _saveReminders();
    notifyListeners();
  }

  void updateReminder(Reminder updated) {
    final index = _reminders.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _reminders[index] = updated;
      _saveReminders();
      notifyListeners();
    }
  }

  void toggleCompleted(String id) {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      final current = _reminders[index];
      _reminders[index] = current.copyWith(isCompleted: !current.isCompleted);
      _saveReminders();
      notifyListeners();
    }
  }

  void toggleComplete(String id) => toggleCompleted(id);

  void deleteReminder(String id) {
    _reminders.removeWhere((r) => r.id == id);
    _saveReminders();
    notifyListeners();
  }

  void restoreReminder(Reminder reminder) {
    _reminders.add(reminder);
    _saveReminders();
    notifyListeners();
  }
}