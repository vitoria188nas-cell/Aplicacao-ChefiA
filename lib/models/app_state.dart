import 'package:flutter/material.dart';

/// APP STATE (simples singleton)
class AppState extends ChangeNotifier {
  static final AppState instance = AppState._internal();
  AppState._internal();

  // Ingredientes adicionados pela usuária (lowercase)
  final List<String> fridge = [];

  // Perfil
  String name = 'Vitoria';
  int age = 18;
  String skill = 'Iniciante';
  String diet = 'Nenhuma'; // Vegetariana, Vegana, Low Carb, Proteica, etc.
  final Set<String> restrictions = {};
  bool showMacros = true;
  int calGoal = 2000;
  int proteinGoal = 80;

  // Portfólio - lista simples de criações
  final List<UserRecipeEntry> portfolio = [];

  // Favoritos / histórico
  final List<String> favorites = [];
  final List<String> history = [];

  // Notify helpers
  void addIngredient(String s) {
    final v = s.trim().toLowerCase();
    if (v.isEmpty) return;
    if (!fridge.contains(v)) {
      fridge.add(v);
      notifyListeners();
    }
  }

  void removeIngredientAt(int index) {
    fridge.removeAt(index);
    notifyListeners();
  }

  void clearFridge() {
    fridge.clear();
    notifyListeners();
  }

  void setDiet(String d) {
    diet = d;
    notifyListeners();
  }

  void toggleRestriction(String r) {
    if (restrictions.contains(r)) {
      restrictions.remove(r);
    } else {
      restrictions.add(r);
    }
    notifyListeners();
  }

  void addPortfolio(UserRecipeEntry e) {
    portfolio.add(e);
    notifyListeners();
  }

  void addHistory(String recipeName) {
    history.add('${DateTime.now().toIso8601String()}|$recipeName');
    notifyListeners();
  }

  void addFavorite(String name) {
    if (!favorites.contains(name)) favorites.add(name);
    notifyListeners();
  }

  void setGoals({int? cal, int? p}) {
    if (cal != null) calGoal = cal;
    if (p != null) proteinGoal = p;
    notifyListeners();
  }
}

class UserRecipeEntry {
  final String recipeName;
  final String comment;
  final int rating; // 1-5
  final DateTime date;

  UserRecipeEntry({
    required this.recipeName,
    required this.comment,
    required this.rating,
    DateTime? date,
  }) : date = date ?? DateTime.now();
}
