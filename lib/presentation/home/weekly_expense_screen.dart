import 'package:flutter/material.dart';
import '../../data/db/expense_db_helper.dart';

class WeeklyExpenseScreen extends StatelessWidget {
  const WeeklyExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weeklyExpenses = ExpenseDBHelperHive.getWeeklyExpenses();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        title: Text(
          'Weekly Expenses',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color,
        ),
      ),
      body: weeklyExpenses.isEmpty
          ? const Center(
              child: Text('No weekly expense data available.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: weeklyExpenses.length,
              itemBuilder: (context, index) {
                final week = weeklyExpenses[index];
                return Card(
                  color: Theme.of(context).cardColor,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      week['period'],
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    trailing: Text(
                      '₹${week['total'].toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
