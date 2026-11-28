import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../models/trip.dart';
import '../services/currency_api_service.dart';
import '../services/local_storage_service.dart';
import 'expense_form_screen.dart';
import 'trip_form_screen.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({
    super.key,
    required this.trip,
    required this.currencyService,
  });

  final Trip trip;
  final CurrencyApiService currencyService;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Trip _trip;
  final _storage = LocalStorageService();

  @override
  void initState() {
    super.initState();
    _trip = widget.trip;
  }

  Future<void> _saveTrip() async {
    final trips = await _storage.loadTrips();
    final index = trips.indexWhere((item) => item.id == _trip.id);
    if (index >= 0) {
      trips[index] = _trip;
    } else {
      trips.add(_trip);
    }
    await _storage.saveTrips(
      trips,
      cachedRates: widget.currencyService.cachedRates,
    );
  }

  Future<void> _editTrip() async {
    final result = await Navigator.push<Trip>(
      context,
      MaterialPageRoute(builder: (_) => TripFormScreen(trip: _trip)),
    );
    if (result == null) return;
    final edited = Trip(
      id: result.id,
      name: result.name,
      destination: result.destination,
      baseCurrency: result.baseCurrency,
      budget: result.budget,
      createdAt: result.createdAt,
      expenses: _trip.expenses,
    );
    setState(() => _trip = edited);
    await _saveTrip();
  }

  Future<void> _openExpense({Expense? expense}) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseFormScreen(
          baseCurrency: _trip.baseCurrency,
          currencyService: widget.currencyService,
          expense: expense,
        ),
      ),
    );
    if (result == null) return;
    setState(() {
      if (expense == null) {
        _trip.expenses.insert(0, result);
      } else {
        final index = _trip.expenses.indexWhere(
          (item) => item.id == expense.id,
        );
        if (index >= 0) _trip.expenses[index] = result;
      }
    });
    await _saveTrip();
  }

  Future<void> _deleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: Text('Se eliminara "${expense.title}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _trip.expenses.removeWhere((item) => item.id == expense.id);
    });
    await _saveTrip();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '', decimalDigits: 2);
    return Scaffold(
      appBar: AppBar(
        title: Text(_trip.name),
        actions: [
          IconButton(
            tooltip: 'Editar viaje',
            onPressed: _editTrip,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              border: Border.all(color: Colors.teal),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Destino: ${_trip.destination}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Total gastado: ${currencyFormat.format(_trip.totalSpent)} ${_trip.baseCurrency}',
                ),
                Text(
                  'Presupuesto: ${currencyFormat.format(_trip.budget)} ${_trip.baseCurrency}',
                ),
                Text(
                  'Saldo: ${currencyFormat.format(_trip.remainingBudget)} ${_trip.baseCurrency}',
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _trip.spentPercentage / 100,
                    minHeight: 8,
                    color: _trip.spentPercentage >= 100
                        ? Colors.red
                        : Colors.teal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Gastos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_trip.expenses.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Aun no hay gastos registrados.'),
              ),
            )
          else
            ..._trip.expenses.map(
              (expense) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      expense.category == 'Transporte'
                          ? Icons.train
                          : expense.category == 'Alojamiento'
                          ? Icons.hotel
                          : expense.category == 'Ocio'
                          ? Icons.confirmation_number
                          : Icons.receipt_long,
                    ),
                  ),
                  title: Text(expense.title),
                  subtitle: Text(
                    '${expense.category}\n'
                    '${DateFormat('dd/MM/yyyy').format(expense.date)}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openExpense(expense: expense);
                      } else if (value == 'delete') {
                        _deleteExpense(expense);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${currencyFormat.format(expense.originalAmount)} ${expense.originalCurrency}',
                          ),
                          Text(
                            'Convertido: ${currencyFormat.format(expense.convertedAmount)} ${_trip.baseCurrency}',
                          ),
                          Text(
                            'Tasa: ${expense.exchangeRate.toStringAsFixed(4)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExpense(),
        icon: const Icon(Icons.add),
        label: const Text('Registrar gasto'),
      ),
    );
  }
}
