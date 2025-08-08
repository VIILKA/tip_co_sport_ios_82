import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/bet.dart';
import '../../state/bets_provider.dart';

class AddBetScreen extends StatefulWidget {
  const AddBetScreen({super.key});

  @override
  State<AddBetScreen> createState() => _AddBetScreenState();
}

class _AddBetScreenState extends State<AddBetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _eventController = TextEditingController();
  final _oddsController = TextEditingController();
  final _stakeController = TextEditingController(text: '1');
  DateTime _date = DateTime.now();
  BetOutcome _outcome = BetOutcome.win;

  @override
  void dispose() {
    _eventController.dispose();
    _oddsController.dispose();
    _stakeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime first = DateTime(now.year - 2);
    final DateTime last = DateTime(now.year + 2);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      lastDate: last,
      helpText: 'Select date',
      builder: (context, child) {
        return Theme(data: Theme.of(context), child: child!);
      },
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final odds = double.parse(_oddsController.text.replaceAll(',', '.'));
    final stake = double.parse(_stakeController.text.replaceAll(',', '.'));
    await context.read<BetsProvider>().addBet(
      date: _date,
      event: _eventController.text,
      odds: odds,
      outcome: _outcome,
      stake: stake,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('dd MMM yyyy');
    return Scaffold(
      appBar: AppBar(title: const Text('Add Tip')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _eventController,
                decoration: const InputDecoration(
                  labelText: 'Event',
                  hintText: 'Team A vs Team B',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter event' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _oddsController,
                decoration: const InputDecoration(
                  labelText: 'Odds',
                  hintText: 'e.g. 1.85',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter odds';
                  final value = double.tryParse(v.replaceAll(',', '.'));
                  if (value == null || value <= 1.0) {
                    return 'Odds must be > 1.0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stakeController,
                decoration: const InputDecoration(
                  labelText: 'Stake (units)',
                  hintText: '1',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter stake';
                  final value = double.tryParse(v.replaceAll(',', '.'));
                  if (value == null || value <= 0.0) {
                    return 'Stake must be > 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickDate,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.date_range),
                          const SizedBox(width: 8),
                          Text(df.format(_date)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<BetOutcome>(
                      value: _outcome,
                      decoration: const InputDecoration(labelText: 'Result'),
                      items: const [
                        DropdownMenuItem(
                          value: BetOutcome.win,
                          child: Text('Win'),
                        ),
                        DropdownMenuItem(
                          value: BetOutcome.loss,
                          child: Text('Loss'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _outcome = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _submit, child: const Text('Save Tip')),
              const SizedBox(height: 8),
              Text(
                'Profit = (odds - 1) × stake for wins, −stake for losses.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
