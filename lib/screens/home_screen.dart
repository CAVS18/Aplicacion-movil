import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../services/currency_api_service.dart';
import '../services/local_storage_service.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = LocalStorageService();
  List<Trip> _trips = [];
  CurrencyApiService? _currencyService;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final trips = await _storage.loadTrips();
    final rates = await _storage.loadCachedRates();
    if (!mounted) return;
    setState(() {
      _trips = trips;
      _currencyService = CurrencyApiService(cachedRates: rates);
      _loading = false;
    });
  }

  Future<void> _openTripForm({Trip? trip}) async {
    final result = await Navigator.push<Trip>(
      context,
      MaterialPageRoute(builder: (_) => TripFormScreen(trip: trip)),
    );
    if (result == null) return;
    setState(() {
      final existingIndex = _trips.indexWhere((item) => item.id == result.id);
      if (existingIndex >= 0) {
        _trips[existingIndex] = result;
      } else {
        _trips.insert(0, result);
      }
    });
    await _persist();
  }

  Future<void> _persist() async {
    await _storage.saveTrips(
      _trips,
      cachedRates: _currencyService?.cachedRates,
    );
  }

  Future<void> _deleteTrip(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar viaje'),
        content: Text('Se eliminara "${trip.name}" y todos sus gastos.'),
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
    setState(() => _trips.removeWhere((item) => item.id == trip.id));
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TripWallet'),
        actions: [
          if (_trips.isNotEmpty)
            IconButton(
              tooltip: 'Nuevo viaje',
              onPressed: () => _openTripForm(),
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _trips.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.flight_takeoff,
                      size: 72,
                      color: Colors.teal,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sin viajes registrados',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Crea tu primer viaje y comienza a controlar tus gastos.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: _trips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final trip = _trips[index];
                final percentage = trip.spentPercentage;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripDetailScreen(
                            trip: trip,
                            currencyService: _currencyService!,
                          ),
                        ),
                      );
                      await _load();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      trip.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(trip.destination),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _openTripForm(trip: trip);
                                  } else if (value == 'delete') {
                                    _deleteTrip(trip);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Editar'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Eliminar'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Presupuesto: ${trip.budget.toStringAsFixed(2)} ${trip.baseCurrency}',
                          ),
                          Text(
                            'Gastado: ${trip.totalSpent.toStringAsFixed(2)} ${trip.baseCurrency} '
                            '(${percentage.toStringAsFixed(0)}%)',
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: percentage / 100,
                              minHeight: 8,
                              color: percentage >= 100
                                  ? Colors.red
                                  : Colors.teal,
                              backgroundColor: Colors.teal.shade50,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTripForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo viaje'),
      ),
    );
  }
}
