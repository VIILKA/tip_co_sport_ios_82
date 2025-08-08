import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/bets_repository.dart';
import '../models/bet.dart';

class BetsProvider extends ChangeNotifier {
  BetsProvider(this._repository);

  final BetsRepository _repository;
  final List<Bet> _bets = <Bet>[];
  bool _isLoaded = false;

  List<Bet> get bets => List.unmodifiable(_bets);
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    if (_isLoaded) return;
    final loaded = await _repository.loadBets();
    _bets
      ..clear()
      ..addAll(loaded);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addBet({
    required DateTime date,
    required String event,
    required double odds,
    required BetOutcome outcome,
    double stake = 1.0,
  }) async {
    final bet = Bet(
      id: const Uuid().v4(),
      date: DateTime(date.year, date.month, date.day),
      event: event.trim(),
      odds: odds,
      outcome: outcome,
      stake: stake,
    );
    _bets.add(bet);
    await _repository.saveBets(_bets);
    notifyListeners();
  }

  Future<void> deleteBet(String id) async {
    _bets.removeWhere((b) => b.id == id);
    await _repository.saveBets(_bets);
    notifyListeners();
  }

  Future<void> clearAllBets() async {
    _bets.clear();
    await _repository.saveBets(_bets);
    notifyListeners();
  }

  // Metrics
  int get totalBets => _bets.length;
  int get wins => _bets.where((b) => b.outcome == BetOutcome.win).length;
  int get losses => _bets.where((b) => b.outcome == BetOutcome.loss).length;

  double get winRate {
    if (totalBets == 0) return 0.0;
    return wins / totalBets;
  }

  double get totalProfitUnits =>
      _bets.fold(0.0, (sum, b) => sum + b.profitUnits);

  double get roi {
    if (_bets.isEmpty) return 0.0;
    final double totalStaked = _bets.fold(0.0, (s, b) => s + b.stake);
    if (totalStaked <= 0) return 0.0;
    return totalProfitUnits / totalStaked;
  }

  // Balance over days for chart
  // Returns map of yyyy-MM-dd -> cumulative balance
  Map<String, double> get dailyBalance {
    final DateFormat df = DateFormat('yyyy-MM-dd');
    final List<Bet> sorted = List<Bet>.from(_bets)
      ..sort((a, b) => a.date.compareTo(b.date));
    final Map<String, double> byDay = <String, double>{};
    double cumulative = 0.0;
    for (final bet in sorted) {
      cumulative += bet.profitUnits;
      final key = df.format(bet.date);
      byDay[key] = cumulative;
    }
    return byDay;
  }

  // Extra metrics
  double get totalStaked => _bets.fold(0.0, (s, b) => s + b.stake);
  double get averageOdds => _bets.isEmpty
      ? 0.0
      : _bets.fold(0.0, (s, b) => s + b.odds) / _bets.length;

  // Filtering
  List<Bet> filterByDays(int days) {
    if (days <= 0) return List.unmodifiable(_bets);
    final DateTime threshold = DateTime.now().subtract(Duration(days: days));
    return _bets
        .where(
          (b) => !b.date.isBefore(
            DateTime(threshold.year, threshold.month, threshold.day),
          ),
        )
        .toList();
  }
}
