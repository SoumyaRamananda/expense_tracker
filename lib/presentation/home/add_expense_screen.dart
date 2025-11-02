import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/db/expense_db_helper.dart';
import '../../data/models/expense_model.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  final int? index;

  const AddExpenseScreen({super.key, this.expense, this.index});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  String _selectedPaymentType = 'Cash';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    // Pre-fill fields if editing an existing expense
    if (widget.expense != null) {
      _titleController = TextEditingController(text: widget.expense!.title);
      _amountController =
          TextEditingController(text: widget.expense!.amount.toString());
      _selectedPaymentType = widget.expense!.paymentType;
      _selectedDate = DateTime.parse(widget.expense!.date);
    } else {
      _titleController = TextEditingController();
      _amountController = TextEditingController();
    }
  }

  /// Opens date picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Save or update expense
  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      final expense = Expense(
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        paymentType: _selectedPaymentType,
      );

      if (widget.expense != null && widget.index != null) {
        // Update existing expense
        await ExpenseDBHelperHive.updateExpense(widget.index!, expense);
      } else {
        // Add new expense
        await ExpenseDBHelperHive.insertExpense(expense);
      }

      // Close screen and indicate update/add completed
      Navigator.pop(context, true);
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
          widget.expense != null ? 'Edit Expense' : 'Add Expense',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Expense Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter title' : null,
                ),
                const SizedBox(height: 16),

                // Amount
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter amount' : null,
                ),
                const SizedBox(height: 16),

                // Payment Type Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedPaymentType,
                  items: const [
                    DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                    DropdownMenuItem(value: 'Bank', child: Text('Bank')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedPaymentType = value!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Payment Type',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Date picker
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}",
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

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: Text(widget.expense != null
                        ? 'Update Expense'
                        : 'Save Expense'),
                    onPressed: _saveExpense,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
