import 'package:expense_tracker/presentation/home/add_income_screen.dart';
import 'package:expense_tracker/presentation/home/monthly_income_screen.dart';
import 'package:expense_tracker/presentation/home/weekly_expense_screen.dart';
import 'package:flutter/material.dart';
import '../../core/theme_notifier.dart';
import '../../data/db/expense_db_helper.dart';
import '../../data/models/expense_model.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _allExpenses = [];
  List<Expense> _filteredExpenses = [];
  String _selectedFilter = 'All'; // Default filter

  final Map<String, IconData> paymentIcons = {
    'Cash': Icons.money_rounded,
    'UPI': Icons.qr_code_2,
    'Bank': Icons.account_balance,
  };

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  void _loadExpenses() {
    _allExpenses = ExpenseDBHelperHive.getAllExpenses();
    _applyFilter();
  }

  void _applyFilter() {
    setState(() {
      if (_selectedFilter == 'All') {
        _filteredExpenses = _allExpenses;
      } else {
        _filteredExpenses = _allExpenses
            .where((expense) => expense.paymentType == _selectedFilter)
            .toList();
      }
    });
  }

  /// Navigate to AddExpenseScreen for editing
  void _editExpense(int index, Expense expense) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(expense: expense, index: index),
      ),
    );

    if (updated == true) {
      _loadExpenses();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        title: Text(
          'Home',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF6750A4)),
              child: Text(
                'Expense Tracker',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.list,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Recent Expense List',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(
                Icons.add,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Add Expense',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                ).then((_) => _loadExpenses());
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Add Income',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
                ).then((_) => _loadExpenses());
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.bar_chart,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Weekly Expenses',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WeeklyExpenseScreen()),
                ).then((_) => _loadExpenses());
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.attach_money,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Monthly Expenses',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MonthlyIncomeScreen()),
                ).then((_) => _loadExpenses());
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.brightness_6_sharp,
                color: Color(0xFF6750A4),
              ),
              title: Text(
                'Dark Mode',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              trailing: ValueListenableBuilder<ThemeMode>(
                valueListenable: themeNotifier,
                builder: (_, currentMode, __) {
                  return Switch(
                    value: currentMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeNotifier.value =
                          value ? ThemeMode.dark : ThemeMode.light;
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(
            height: 8,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value: _selectedFilter,
              items: ['All', 'Cash', 'UPI', 'Bank']
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(
                          type,
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                  _applyFilter();
                });
              },
              decoration: InputDecoration(
                labelText: 'Filter by Payment Type',
                labelStyle: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide(
                    color:
                        Theme.of(context).colorScheme.primary, // border color
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color:
                        Theme.of(context).colorScheme.primary, // border color
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .secondary, // focused border color
                    width: 2,
                  ),
                ),
              ),
              icon: Icon(
                Icons.arrow_drop_down,
                color: Theme.of(context)
                    .colorScheme
                    .primary, // dropdown arrow color
              ),
            ),
          ),

          // Expense list
          Expanded(
            child: _filteredExpenses.isEmpty
                ? const Center(child: Text('No expenses yet.'))
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ListView.builder(
                      itemCount: _filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = _filteredExpenses[index];
                        return Card(
                          color: Theme.of(context).cardColor,
                          child: ListTile(
                            leading: Icon(paymentIcons[expense.paymentType]),
                            title: Text(
                              expense.title,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            subtitle: Text(
                              '${expense.amount.toStringAsFixed(2)} • ${expense.date} • ${expense.paymentType}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () => _editExpense(
                                  _allExpenses.indexOf(expense), expense),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
