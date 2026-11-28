import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../models/expense.dart';
import '../services/currency_api_service.dart';

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    required this.baseCurrency,
    required this.currencyService,
    this.expense,
  });

  final String baseCurrency;
  final CurrencyApiService currencyService;
  final Expense? expense;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _currency = 'EUR';
  String _category = 'Alimentacion';
  DateTime _date = DateTime.now();
  CurrencyResult? _conversion;
  bool _loadingRate = false;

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
  final categories = const [
    'Alimentacion',
    'Transporte',
    'Alojamiento',
    'Ocio',
    'Compras',
    'Otros',
  ];

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    if (expense != null) {
      _titleController.text = expense.title;
      _amountController.text = NumberFormat(
        '#0.00',
        'en_US',
      ).format(expense.originalAmount);
      _currency = expense.originalCurrency;
      _category = expense.category;
      _date = expense.date;
      _conversion = CurrencyResult(rate: expense.exchangeRate, updated: false);
    } else {
      _currency = widget.baseCurrency == 'USD' ? 'EUR' : widget.baseCurrency;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _fetchRate() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      setState(() => _conversion = null);
      return;
    }
    setState(() => _loadingRate = true);
    try {
      final result = await widget.currencyService.fetchRate(
        from: _currency,
        to: widget.baseCurrency,
      );
      if (!mounted) return;
      setState(() {
        _conversion = result;
        _loadingRate = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _conversion = null;
        _loadingRate = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No hay tasa disponible. Configura FASTFOREX_API_KEY o recupera conectividad.',
          ),
        ),
      );
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_conversion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Consulta una tasa antes de guardar.')),
      );
      return;
    }
    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    final converted = double.parse(
      (amount * _conversion!.rate).toStringAsFixed(2),
    );
    final expense = Expense(
      id: widget.expense?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      category: _category,
      originalAmount: amount,
      originalCurrency: _currency,
      exchangeRate: _conversion!.rate,
      convertedAmount: converted,
      date: _date,
    );
    Navigator.pop(context, expense);
  }

  @override
  Widget build(BuildContext context) {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;
    final converted = _conversion == null ? null : amount * _conversion!.rate;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Nuevo gasto' : 'Editar gasto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Concepto',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa un concepto'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Monto',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => _fetchRate(),
                    validator: (value) {
                      final amount = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );
                      return amount == null || amount <= 0
                          ? 'Monto invalido'
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _currency,
                    decoration: const InputDecoration(
                      labelText: 'Moneda',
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
                    onChanged: (value) {
                      setState(() => _currency = value!);
                      _fetchRate();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Fecha'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_date)),
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (selected != null) setState(() => _date = selected);
              },
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _loadingRate
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : converted == null
                  ? const Text('Ingresa el monto para calcular la conversion.')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Conversion automatica (fastFOREX)',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${NumberFormat.currency(symbol: '', decimalDigits: 2).format(converted)} ${widget.baseCurrency}',
                        ),
                        Text(
                          'Tasa: ${_conversion!.rate.toStringAsFixed(4)}'
                          '${_conversion!.updated ? '' : ' (cached)'}',
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(
                widget.expense == null
                    ? 'GUARDAR GASTO EN JSON'
                    : 'GUARDAR CAMBIOS',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
