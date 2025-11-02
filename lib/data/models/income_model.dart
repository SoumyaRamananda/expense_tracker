class Income {
  final int? id;
  final double amount;
  final String description;
  final String date;
  final String month;
  final int year;

  Income({
    this.id,
    required this.amount,
    required this.description,
    required this.date,
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'date': date,
      'month': month,
      'year': year,
    };
  }

  factory Income.fromMap(Map<String, dynamic> map) {
    return Income(
      id: map['id'],
      amount: map['amount'],
      description: map['description'],
      date: map['date'],
      month: map['month'],
      year: map['year'],
    );
  }
}
