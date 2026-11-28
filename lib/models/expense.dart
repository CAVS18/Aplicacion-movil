class Expense {
  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.originalAmount,
    required this.originalCurrency,
    required this.exchangeRate,
    required this.convertedAmount,
    required this.date,
  });

  final String id;
  final String title;
  final String category;
  final double originalAmount;
  final String originalCurrency;
  final double exchangeRate;
  final double convertedAmount;
  final DateTime date;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      originalAmount: (json['original_amount'] as num).toDouble(),
      originalCurrency: json['original_currency'] as String,
      exchangeRate: (json['exchange_rate'] as num).toDouble(),
      convertedAmount: (json['converted_amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'original_amount': originalAmount,
      'original_currency': originalCurrency,
      'exchange_rate': exchangeRate,
      'converted_amount': convertedAmount,
      'date': date.toUtc().toIso8601String(),
    };
  }
}
