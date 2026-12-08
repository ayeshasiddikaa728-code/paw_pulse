import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet_expense.dart';

class ExpenseProvider with ChangeNotifier {
  List<PetExpense> _expenses = [];
  static const String _storageKey = 'paw_pulse_expenses_v1';

  ExpenseProvider() {
    loadExpenses();
  }

  List<PetExpense> get expenses => List.unmodifiable(_expenses);

  List<PetExpense> expensesForMonth(int year, int month) {
    return _expenses
        .where((e) => e.date.year == year && e.date.month == month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double totalForMonth(int year, int month) {
    return expensesForMonth(year, month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<String, double> categoryTotalsForMonth(int year, int month) {
    final map = <String, double>{};
    for (final item in expensesForMonth(year, month)) {
      map[item.category] = (map[item.category] ?? 0.0) + item.amount;
    }
    return map;
  }

  Future<void> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? items = prefs.getStringList(_storageKey);
    if (items != null) {
      _expenses = items.map((s) => PetExpense.fromJson(s)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = _expenses.map((e) => e.toJson()).toList();
    await prefs.setStringList(_storageKey, items);
  }

  void addExpense(PetExpense expense) {
    _expenses.insert(0, expense);
    _saveExpenses();
    notifyListeners();
  }

  void updateExpense(PetExpense updated) {
    final idx = _expenses.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _expenses[idx] = updated;
      _saveExpenses();
      notifyListeners();
    }
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    _saveExpenses();
    notifyListeners();
  }

  void restoreExpense(PetExpense expense) {
    _expenses.insert(0, expense);
    _saveExpenses();
    notifyListeners();
  }
}