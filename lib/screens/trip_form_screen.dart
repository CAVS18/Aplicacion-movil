import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../models/trip.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip});

  final Trip? trip;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _destinationController;
  late final TextEditingController _budgetController;
  late String _currency;

  final currencies = const [
    'USD',
    'EUR',
    'COP',
    'MXN',
    'GBP',
    'JPY',
    'CAD',
    'AUD',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.trip?.name);
    _destinationController = TextEditingController(
      text: widget.trip?.destination,
    );
    _budgetController = TextEditingController(
      text: widget.trip == null
          ? ''
          : NumberFormat('#0.00', 'en_US').format(widget.trip!.budget),
    );
    _currency = widget.trip?.baseCurrency ?? 'USD';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final budget = double.parse(_budgetController.text.replaceAll(',', ''));
    final trip =
        widget.trip?.copyWith(
          name: _nameController.text.trim(),
          destination: _destinationController.text.trim(),
          baseCurrency: _currency,
          budget: budget,
        ) ??
        Trip(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          destination: _destinationController.text.trim(),
          baseCurrency: _currency,
          budget: budget,
          createdAt: DateTime.now(),
        );
    Navigator.pop(context, trip);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.trip != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar viaje' : 'Nuevo viaje')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del viaje',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa un nombre'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _destinationController,
              decoration: const InputDecoration(
                labelText: 'Destino',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa un destino'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(
                labelText: 'Moneda base',
                border: OutlineInputBorder(),
              ),
              items: currencies
                  .map(
                    (currency) => DropdownMenuItem(
                      value: currency,
                      child: Text(currency),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _currency = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budgetController,
              decoration: const InputDecoration(
                labelText: 'Presupuesto',
                prefixText: '\u20A4 ',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un presupuesto';
                }
                final budget = double.tryParse(value.replaceAll(',', '.'));
                if (budget == null || budget <= 0) {
                  return 'Ingresa un monto valido';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(isEditing ? 'GUARDAR CAMBIOS' : 'CREAR VIAJE'),
            ),
          ],
        ),
      ),
    );
  }
}
