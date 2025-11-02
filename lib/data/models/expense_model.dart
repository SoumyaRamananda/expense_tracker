class Expense {
  final String title;
  final double amount;
  final String date;
  final String paymentType;

  Expense({required this.title, required this.amount, required this.date, required this.paymentType});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'date': date,
      'paymentType': paymentType,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      title: map['title'],
      amount: map['amount'],
      date: map['date'],
      paymentType: map['paymentType'],
    );
  }
}
