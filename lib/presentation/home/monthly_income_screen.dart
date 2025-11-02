import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/db/expense_db_helper.dart';

class MonthlyIncomeScreen extends StatefulWidget {
  const MonthlyIncomeScreen({super.key});

  @override
  State<MonthlyIncomeScreen> createState() => _MonthlyIncomeScreenState();
}

class _MonthlyIncomeScreenState extends State<MonthlyIncomeScreen> {
  List<Map<String, dynamic>> _monthlySummary = [];

  @override
  void initState() {
    super.initState();
    _loadMonthlySummary();
  }

  void _loadMonthlySummary() {
    final incomes = ExpenseDBHelperHive.getMonthlyIncome();
    final expenses = ExpenseDBHelperHive.getAllExpenses();

    // Map to store per-month totals
    Map<String, Map<String, dynamic>> summaryMap = {};

    // Process incomes
    for (var income in incomes) {
      final key = '${income['month']} ${income['year']}';
      summaryMap[key] = {
        'income': income['total'],
        'expense': 0.0,
      };
    }

    // Process expenses
    for (var exp in expenses) {
      final date = DateTime.parse(exp.date);
      final monthName = DateFormat('MMM').format(date);
      final key = '$monthName ${date.year}';
      if (!summaryMap.containsKey(key)) {
        summaryMap[key] = {
          'income': 0.0,
          'expense': exp.amount,
        };
      } else {
        summaryMap[key]!['expense'] += exp.amount;
      }
    }

    // Convert map to list
    final list = summaryMap.entries.map((e) {
      final income = e.value['income'] as double;
      final expense = e.value['expense'] as double;
      return {
        'monthYear': e.key,
        'income': income,
        'expense': expense,
        'balance': income - expense,
      };
    }).toList();

    // Sort by year/month descending
    list.sort((a, b) {
      final aDate = DateFormat('MMM yyyy').parse(a['monthYear'] as String);
      final bDate = DateFormat('MMM yyyy').parse(b['monthYear'] as String);
      return bDate.compareTo(aDate);
    });

    setState(() {
      _monthlySummary = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        title: Text(
          'Monthly Income Summary',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color,
        ),
      ),
      body: _monthlySummary.isEmpty
          ? const Center(child: Text('No data available'))
          : ListView.builder(
              itemCount: _monthlySummary.length,
              itemBuilder: (context, index) {
                final data = _monthlySummary[index];
                return Card(
                  color: Theme.of(context).cardColor,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(
                      data['monthYear'],
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Income: \$${data['income'].toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        Text(
                          'Expense: \$${data['expense'].toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    trailing: Text(
                      'Balance: \$${data['balance'].toStringAsFixed(2)}',
                      style: TextStyle(
                        color: data['balance'] >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
