import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import '../../data/db/expense_db_helper.dart';
import '../../data/models/expense_model.dart';

class RecentExpensesScreen extends StatefulWidget {
  const RecentExpensesScreen({super.key});

  @override
  State<RecentExpensesScreen> createState() => _RecentExpensesScreenState();
}

class _RecentExpensesScreenState extends State<RecentExpensesScreen> {
  @override
  Widget build(BuildContext context) {
    final expenseBox = ExpenseDBHelperHive.expenseBox;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        title: Text(
          'Recent Expenses',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color,
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: expenseBox.listenable(),
        builder: (context, box, _) {
          final expenses = box.values
              .map((e) => Expense.fromMap(Map<String, dynamic>.from(e)))
              .toList()
              .reversed // show latest first
              .toList();

          if (expenses.isEmpty) {
            return const Center(child: Text('No expenses added yet.'));
          }

          return ListView.builder(
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return Card(
                color: Theme.of(context).cardColor,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.money),
                  title: Text(expense.title),
                  subtitle: Text(
                    '${expense.paymentType} • ${expense.date}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  trailing: Text(
                    '₹${expense.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
