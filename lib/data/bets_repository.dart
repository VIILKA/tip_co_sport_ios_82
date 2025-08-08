import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/bet.dart';

class BetsRepository {
  static const String _storageKey = 'bets_v1';

  Future<List<Bet>> loadBets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return <Bet>[];
    final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Bet.fromMap(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> saveBets(List<Bet> bets) async {
    final prefs = await SharedPreferences.getInstance();
    final String payload = jsonEncode(bets.map((b) => b.toMap()).toList());
    await prefs.setString(_storageKey, payload);
  }
}
