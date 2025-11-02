import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/db/expense_db_helper.dart';
import '../../data/models/income_model.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _monthlyIncome = [];

  bool _isEditing = false;
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadMonthlyIncome();
  }

  /// 📅 Pick income date
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// 💾 Save or update income
  Future<void> _saveIncome() async {
    if (_formKey.currentState!.validate()) {
      String monthName = DateFormat('MMM').format(_selectedDate);
      int year = _selectedDate.year;

      final income = Income(
        amount: double.parse(_amountController.text.trim()),
        description: _descriptionController.text.trim(),
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        month: monthName,
        year: year,
      );

      // ✅ Check for existing income (duplicate month/year)
      int? existingIndex = ExpenseDBHelperHive.findIncomeIndex(monthName, year);

      if (_isEditing) {
        // 🔹 Update existing record
        if (_editingIndex != null) {
          await ExpenseDBHelperHive.updateIncome(_editingIndex!, income);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Income for $monthName $year updated.')),
          );
        }
      } else {
        if (existingIndex != null) {
          // ❌ Duplicate month detected
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Income for $monthName $year already exists.'),
              backgroundColor: Colors.red,
            ),
          );

          // ✅ Clear all fields after duplicate attempt
          _amountController.clear();
          _descriptionController.clear();
          setState(() {
            _selectedDate = DateTime.now();
            _isEditing = false;
            _editingIndex = null;
          });
          return; // stop further execution
        } else {
          // ✅ Add new income
          await ExpenseDBHelperHive.insertIncome(income);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Income for $monthName $year added.')),
          );
        }
      }

      // ✅ Reset form after successful save/update
      _amountController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedDate = DateTime.now();
        _isEditing = false;
        _editingIndex = null;
      });

      _loadMonthlyIncome();
    }
  }

  /// 🔄 Load income list
  Future<void> _loadMonthlyIncome() async {
    final data = ExpenseDBHelperHive.getMonthlyIncome();
    setState(() {
      _monthlyIncome = data;
    });
  }

  /// ✏️ Edit income
  void _editIncome(int index) {
    final incomeData = _monthlyIncome[index];
    _amountController.text = incomeData['total'].toString();
    _descriptionController.text = incomeData['description'] ?? '';
    setState(() {
      _isEditing = true;
      _editingIndex = index;
      _selectedDate = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
          Text('Editing ${incomeData['month']} ${incomeData['year']}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme
          .of(context)
          .scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme
            .of(context)
            .appBarTheme
            .backgroundColor,
        foregroundColor: Theme
            .of(context)
            .appBarTheme
            .foregroundColor,
        title: Text(
          'Add Income',
          style: TextStyle(color: Theme
              .of(context)
              .textTheme
              .bodyLarge
              ?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme
              .of(context)
              .iconTheme
              .color,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Income Amount',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value == null || value.isEmpty ? 'Enter amount' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Date: ${DateFormat('yyyy-MM-dd').format(
                              _selectedDate)}",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today),
                        label: const Text('Pick Date'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(_isEditing ? Icons.update : Icons.save),
                      label: Text(_isEditing ? 'Update Income' : 'Save Income'),
                      onPressed: _saveIncome,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // 📊 Monthly Income List
            Expanded(
              child: _monthlyIncome.isEmpty
                  ? const Center(child: Text('No income yet.'))
                  : ListView.builder(
                itemCount: _monthlyIncome.length,
                itemBuilder: (context, index) {
                  final monthData = _monthlyIncome[index];
                  return Card(
                    color: Theme
                        .of(context)
                        .cardColor,
                    child: ListTile(
                      title: Text(
                        '${monthData['month']} ${monthData['year']}',
                        style: TextStyle(
                            color: Theme
                                .of(context)
                                .colorScheme
                                .primary),
                      ),
                      subtitle: Text(
                        monthData['description'] ?? 'No description',
                        style: TextStyle(
                          color: Theme
                              .of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('₹${monthData['total']}'),
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color:
                              Theme
                                  .of(context)
                                  .colorScheme
                                  .primary,
                            ),
                            onPressed: () => _editIncome(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
