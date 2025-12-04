class Recipe {
  final String id;
  final String name;
  final String category; // e.g. 'Padaria', 'Massas', 'Doces'
  final List<Ingredient> ingredients;
  final List<String> steps;
  final int timeMinutes;
  final String difficulty;
  final Nutrition nutrition;
  final List<Substitution> subs;

  Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.ingredients,
    required this.steps,
    required this.timeMinutes,
    required this.difficulty,
    required this.nutrition,
    this.subs = const [],
  });
}

class Ingredient {
  final String name;
  final String quantity;

  const Ingredient({
    required this.name,
    required this.quantity,
  });
}

class Nutrition {
  final int calories;
  final int protein; // grams
  final int carbs;
  final int fats;

  const Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

class Substitution {
  final String ingredient;
  final String suggestion;
  final bool essential; // if true, not substitutable

  Substitution(this.ingredient, this.suggestion, {this.essential = false});
}

class RecipeMatch {
  final Recipe recipe;
  final List<String> missing;
  final double matchPercent;
  RecipeMatch(
      {required this.recipe,
      required this.missing,
      required this.matchPercent});
}
