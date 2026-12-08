import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/pet_expense.dart';
import '../providers/expense_provider.dart';
import '../providers/pet_provider.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static const List<String> _categories = [
    'Food',
    'Vaccine',
    'Litter',
    'Vet Visit',
    'Foster Home',
    'Other',
  ];

  DateTime _selectedMonth = DateTime.now();
  String _selectedCategory = 'All';
  double _monthlyBudget = 5000.0;

  String _formatDate(DateTime dt) {
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  String _formatMoney(double value) {
    if (value == value.roundToDouble()) {
      return '৳${value.toStringAsFixed(0)}';
    }
    return '৳${value.toStringAsFixed(2)}';
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
        1,
      );
    });
  }

  void _openBudgetDialog() {
    final controller =
    TextEditingController(text: _monthlyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFF5F8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Set Monthly Pet Budget 💰',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: Color(0xFF880E4F),
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Monthly Budget (৳)',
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
              final parsed = double.tryParse(controller.text.trim());
              if (parsed != null && parsed > 0) {
                setState(() => _monthlyBudget = parsed);
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openExpenseForm({PetExpense? existing}) {
    final isEditing = existing != null;
    final petNames = Provider.of<PetProvider>(context, listen: false)
        .pets
        .map((p) => p.name)
        .toList();

    final petController = TextEditingController(
      text: isEditing
          ? existing.petName
          : (petNames.isNotEmpty ? petNames.first : 'All Pets'),
    );
    final titleController =
    TextEditingController(text: isEditing ? existing.title : '');
    final amountController = TextEditingController(
      text: isEditing ? existing.amount.toString() : '',
    );
    final notesController =
    TextEditingController(text: isEditing ? existing.notes : '');

    String selectedCat =
    isEditing && _categories.contains(existing.category)
        ? existing.category
        : (_selectedCategory != 'All' ? _selectedCategory : 'Food');
    DateTime pickedDate = isEditing ? existing.date : DateTime.now();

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
                  isEditing ? 'Edit Expense ✏️💰' : 'Add Pet Expense 💰💖',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFFD81B60),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Category 🏷️:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _categories.map((cat) {
                    final isSel = selectedCat == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSel,
                      selectedColor: const Color(0xFFFF8DA1),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : const Color(0xFF880E4F),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (sel) {
                        if (sel) setSheetState(() => selectedCat = cat);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText:
                    'Item / Reason (e.g., Cat Food, Rabies Shot, Litter) *',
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
                      child: TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Amount (৳) *',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: petController,
                        decoration: InputDecoration(
                          labelText: 'Pet Name',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (petNames.isNotEmpty) ...[
                  const SizedBox(height: 8),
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
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF880E4F),
                    side: const BorderSide(color: Color(0xFFFFC1CC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                  ),
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text('Date: ${_formatDate(pickedDate)}'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: sheetContext,
                      initialDate: pickedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setSheetState(() => pickedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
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
                      final title = titleController.text.trim();
                      final amount =
                      double.tryParse(amountController.text.trim());
                      if (title.isNotEmpty && amount != null && amount > 0) {
                        final provider = Provider.of<ExpenseProvider>(
                          context,
                          listen: false,
                        );
                        final data = PetExpense(
                          id: isEditing
                              ? existing.id
                              : DateTime.now()
                              .millisecondsSinceEpoch
                              .toString(),
                          petName: petController.text.trim().isEmpty
                              ? 'All Pets'
                              : petController.text.trim(),
                          category: selectedCat,
                          title: title,
                          amount: amount,
                          date: pickedDate,
                          notes: notesController.text.trim(),
                        );

                        if (isEditing) {
                          provider.updateExpense(data);
                        } else {
                          provider.addExpense(data);
                        }
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(
                      isEditing ? 'Update Expense 💖' : 'Save Expense 💕',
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

  void _copyMonthlySummary(
      String monthLabel,
      double totalSpent,
      Map<String, double> catTotals,
      int itemCount,
      ) {
    final remaining = _monthlyBudget - totalSpent;
    final buf = StringBuffer();
    buf.writeln('🐾 PAWPULSE MONTHLY EXPENSE SUMMARY ($monthLabel)');
    buf.writeln('==========================================');
    buf.writeln('Total Spent: ${_formatMoney(totalSpent)} ($itemCount items)');
    buf.writeln('Monthly Budget: ${_formatMoney(_monthlyBudget)}');
    buf.writeln(
      remaining >= 0
          ? 'Remaining Budget: ${_formatMoney(remaining)}'
          : 'Over Budget By: ${_formatMoney(remaining.abs())}',
    );
    buf.writeln('\n📊 CATEGORY BREAKDOWN:');
    if (catTotals.isEmpty) {
      buf.writeln('• No expenses recorded this month.');
    } else {
      catTotals.forEach((cat, amt) {
        buf.writeln('• $cat: ${_formatMoney(amt)}');
      });
    }

    Clipboard.setData(ClipboardData(text: buf.toString().trim()));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF880E4F),
        content: Text('Monthly expense summary copied! 📋💖'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final monthLabel = '${_months[month - 1]} $year';

    final monthExpenses = expenseProvider.expensesForMonth(year, month);
    final totalSpent = expenseProvider.totalForMonth(year, month);
    final catTotals = expenseProvider.categoryTotalsForMonth(year, month);

    final filteredList = _selectedCategory == 'All'
        ? monthExpenses
        : monthExpenses.where((e) => e.category == _selectedCategory).toList();

    final progress =
    _monthlyBudget > 0 ? (totalSpent / _monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final remaining = _monthlyBudget - totalSpent;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF6F9),
        title: const Text(
          'Pet Expense & Budget 💰💖',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF880E4F),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Set Monthly Budget',
            icon: const Icon(Icons.account_balance_wallet_outlined,
                color: Color(0xFF880E4F)),
            onPressed: _openBudgetDialog,
          ),
          IconButton(
            tooltip: 'Copy Monthly Summary',
            icon: const Icon(Icons.copy_rounded, color: Color(0xFF880E4F)),
            onPressed: () => _copyMonthlySummary(
              monthLabel,
              totalSpent,
              catTotals,
              monthExpenses.length,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded,
                      color: Color(0xFF880E4F)),
                ),
                Text(
                  '📅 $monthLabel',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                IconButton(
                  onPressed: () => _changeMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF880E4F)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Total Summary & Budget Progress Card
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
                  const Text(
                    'Total Monthly Spending',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF880E4F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatMoney(totalSpent),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.55),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        remaining < 0
                            ? Colors.red.shade700
                            : const Color(0xFF880E4F),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Budget: ${_formatMoney(_monthlyBudget)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                      Text(
                        remaining >= 0
                            ? 'Left: ${_formatMoney(remaining)}'
                            : 'Over by: ${_formatMoney(remaining.abs())}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: remaining < 0
                              ? Colors.red.shade900
                              : const Color(0xFF880E4F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Category Summary Chips
            if (catTotals.isNotEmpty) ...[
              const Text(
                'Category Summary 📊',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF880E4F),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: catTotals.entries.map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFC1CC).withValues(alpha: 0.8),
                      ),
                    ),
                    child: Text(
                      '${entry.key}: ${_formatMoney(entry.value)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF880E4F),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Filter Chips
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: ['All', ..._categories].length,
                itemBuilder: (context, index) {
                  final filter = ['All', ..._categories][index];
                  final isSel = _selectedCategory == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSel,
                      selectedColor: const Color(0xFFFF8DA1),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSel ? Colors.white : const Color(0xFF880E4F),
                      ),
                      onSelected: (sel) {
                        if (sel) setState(() => _selectedCategory = filter);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Expenses List
            if (filteredList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'No expenses recorded for this month/category yet. Tap "+ Add Expense" to start tracking! 💕',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              )
            else
              ...filteredList.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFFFC1CC).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: item.categoryColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            item.categoryEmoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.category} • 🐾 ${item.petName} • ${_formatDate(item.date)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            if (item.notes.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                item.notes,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatMoney(item.amount),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD81B60),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: Color(0xFFFF8DA1),
                                ),
                                onPressed: () =>
                                    _openExpenseForm(existing: item),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.pinkAccent,
                                ),
                                onPressed: () {
                                  final prov = Provider.of<ExpenseProvider>(
                                    context,
                                    listen: false,
                                  );
                                  prov.deleteExpense(item.id);
                                  ScaffoldMessenger.of(context)
                                      .clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: const Color(0xFF880E4F),
                                      content: Text(
                                        '"${item.title}" deleted 🗑️',
                                      ),
                                      action: SnackBarAction(
                                        label: 'UNDO ↩️',
                                        textColor: const Color(0xFFFFC1CC),
                                        onPressed: () =>
                                            prov.restoreExpense(item),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF8DA1),
        foregroundColor: Colors.white,
        onPressed: () => _openExpenseForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Expense',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}