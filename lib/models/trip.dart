import 'expense.dart';

class Trip {
  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.baseCurrency,
    required this.budget,
    required this.createdAt,
    List<Expense>? expenses,
  }) : expenses = expenses ?? [];

  final String id;
  final String name;
  final String destination;
  final String baseCurrency;
  final double budget;
  final DateTime createdAt;
  final List<Expense> expenses;

  double get totalSpent =>
      expenses.fold(0, (sum, expense) => sum + expense.convertedAmount);

  double get remainingBudget => budget - totalSpent;

  double get spentPercentage =>
      budget == 0 ? 0 : (totalSpent / budget * 100).clamp(0, 100).toDouble();

  Trip copyWith({
    String? name,
    String? destination,
    String? baseCurrency,
    double? budget,
  }) {
    return Trip(
      id: id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      budget: budget ?? this.budget,
      createdAt: createdAt,
      expenses: expenses,
    );
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      name: json['name'] as String,
      destination: json['destination'] as String,
      baseCurrency: json['base_currency'] as String,
      budget: (json['budget'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      expenses: (json['expenses'] as List<dynamic>? ?? [])
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'destination': destination,
      'base_currency': baseCurrency,
      'budget': budget,
      'created_at': createdAt.toUtc().toIso8601String(),
      'expenses': expenses.map((expense) => expense.toJson()).toList(),
    };
  }
}
