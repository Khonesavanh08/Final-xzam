import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DrinkMode { chill, hardcore }

class GameProvider extends ChangeNotifier {
  final List<String> _players = [];
  DrinkMode _drinkMode = DrinkMode.chill;
  bool isLoading = true;
  List<String> get players => List.unmodifiable(_players);
  DrinkMode get drinkMode => _drinkMode;
  bool get canStartGame => _players.length >= 2;
  Future<void> loadPlayers() async { final prefs = await SharedPreferences.getInstance(); _players..clear()..addAll(prefs.getStringList('players') ?? const []); isLoading = false; notifyListeners(); }
  Future<bool> addPlayer(String name) async { final clean = name.trim(); if (clean.isEmpty || _players.any((p) => p.toLowerCase() == clean.toLowerCase())) return false; _players.add(clean); await _save(); notifyListeners(); return true; }
  Future<void> removePlayer(int index) async { if (index < 0 || index >= _players.length) return; _players.removeAt(index); await _save(); notifyListeners(); }
  void setDrinkMode(DrinkMode mode) { if (_drinkMode == mode) return; _drinkMode = mode; notifyListeners(); }
  String getRandomPlayer() => _players.isEmpty ? '' : _players[Random().nextInt(_players.length)];
  Future<void> _save() async => (await SharedPreferences.getInstance()).setStringList('players', _players);
}
