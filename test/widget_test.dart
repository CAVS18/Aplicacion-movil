import 'package:flutter_test/flutter_test.dart';
import 'package:trip_wallet/models/expense.dart';
import 'package:trip_wallet/models/trip.dart';

void main() {
  test('Trip calculates spending totals and remaining budget', () {
    final trip = Trip(
      id: 'trip-1',
      name: 'Europa',
      destination: 'Madrid',
      baseCurrency: 'USD',
      budget: 100,
      createdAt: DateTime.utc(2026, 11, 27),
      expenses: [
        Expense(
          id: 'expense-1',
          title: 'Cena',
          category: 'Alimentacion',
          originalAmount: 20,
          originalCurrency: 'EUR',
          exchangeRate: 1.1,
          convertedAmount: 22,
          date: DateTime.utc(2026, 11, 27),
        ),
      ],
    );

    expect(trip.totalSpent, 22);
    expect(trip.remainingBudget, 78);
    expect(trip.spentPercentage, 22);
  });
}
