import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';

class ExpenseDBHelperHive {
  static late Box _expenseBox;
  static late Box _incomeBox;

  /// ✅ Getter for accessing expense box (if needed outside)
  static Box get expenseBox => _expenseBox;

  /// 🏁 Initialize Hive and open boxes
  static Future<void> init() async {
    await Hive.initFlutter();
    _expenseBox = await Hive.openBox('expenses');
    _incomeBox = await Hive.openBox('income');
  }

  // ---------------------------------------------------------------------------
  // 🧾 EXPENSE METHODS
  // ---------------------------------------------------------------------------

  /// 📤 Insert a new expense
  static Future<void> insertExpense(Expense expense) async {
    await _expenseBox.add(expense.toMap());
  }

  /// 📋 Get all expenses
  static List<Expense> getAllExpenses() {
    return _expenseBox.values
        .map((e) => Expense.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// ✏️ Update expense at given index
  static Future<void> updateExpense(int index, Expense expense) async {
    await _expenseBox.putAt(index, expense.toMap());
  }

  /// 📆 Weekly Expense Summary grouped by Month + Week
  static List<Map<String, dynamic>> getWeeklyExpenses() {
    final expenses = getAllExpenses();
    final Map<String, double> weeklyTotals = {};

    for (var exp in expenses) {
      final date = DateTime.parse(exp.date);
      final monthName = DateFormat('MMMM').format(date);
      final weekNumber = ((date.day - 1) ~/ 7) + 1; // Week 1,2,3,...
      final key = "$monthName ${date.year} - Week $weekNumber";

      weeklyTotals[key] = (weeklyTotals[key] ?? 0) + exp.amount;
    }

    final result = weeklyTotals.entries.map((entry) {
      return {
        'period': entry.key,
        'total': entry.value,
      };
    }).toList();

    // Sort by period for consistent UI order
    result.sort((a, b) =>
        (b['period'] as String).compareTo(a['period'] as String));

    return result;
  }

  // ---------------------------------------------------------------------------
  // 💰 INCOME METHODS
  // ---------------------------------------------------------------------------

  /// 📤 Insert new income
  static Future<void> insertIncome(Income income) async {
    await _incomeBox.add(income.toMap());
  }

  /// ✏️ Update existing income record by index
  static Future<void> updateIncome(int index, Income income) async {
    await _incomeBox.putAt(index, income.toMap());
  }

  /// 🔍 Find income record by month + year
  static int? findIncomeIndex(String month, int year) {
    for (int i = 0; i < _incomeBox.length; i++) {
      final data = Map<String, dynamic>.from(_incomeBox.getAt(i));
      if (data['month'] == month && data['year'] == year) {
        return i;
      }
    }
    return null;
  }

  /// 📊 Get monthly income summary
  static List<Map<String, dynamic>> getMonthlyIncome() {
    final Map<String, double> summary = {};

    for (var entry in _incomeBox.values) {
      final data = Map<String, dynamic>.from(entry);
      final month = data['month'] ?? '';
      final year = data['year'] ?? 0;
      final amount = (data['amount'] ?? 0).toDouble();

      final key = "$month $year";
      summary[key] = (summary[key] ?? 0) + amount;
    }

    // Convert map → list
    return summary.entries.map((entry) {
      final parts = entry.key.split(' ');
      return {
        'month': parts[0],
        'year': int.tryParse(parts[1]) ?? 0,
        'total': entry.value,
      };
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // 🧹 UTILS
  // ---------------------------------------------------------------------------

  /// 🧹 Clear all data (for testing / debugging)
  static Future<void> clearAll() async {
    await _expenseBox.clear();
    await _incomeBox.clear();
  }
}
