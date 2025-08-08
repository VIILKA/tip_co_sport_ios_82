import 'dart:convert';

enum BetOutcome { win, loss }

class Bet {
  final String id;
  final DateTime date;
  final String event;
  final double odds;
  final BetOutcome outcome;
  final double stake; // units

  const Bet({
    required this.id,
    required this.date,
    required this.event,
    required this.odds,
    required this.outcome,
    this.stake = 1.0,
  });

  double get profitUnits {
    // Profit in units considering stake
    if (outcome == BetOutcome.win) {
      return (odds - 1.0) * stake;
    }
    return -1.0 * stake;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'date': date.toIso8601String(),
    'event': event,
    'odds': odds,
    'outcome': outcome.name,
    'stake': stake,
  };

  factory Bet.fromMap(Map<String, dynamic> map) => Bet(
    id: map['id'] as String,
    date: DateTime.parse(map['date'] as String),
    event: map['event'] as String,
    odds: (map['odds'] as num).toDouble(),
    outcome: (map['outcome'] as String) == 'win'
        ? BetOutcome.win
        : BetOutcome.loss,
    stake: (map['stake'] == null) ? 1.0 : (map['stake'] as num).toDouble(),
  );

  String toJson() => jsonEncode(toMap());

  factory Bet.fromJson(String source) =>
      Bet.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
