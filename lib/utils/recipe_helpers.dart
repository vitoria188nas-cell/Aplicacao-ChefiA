import '../models/recipe.dart';
import '../models/app_state.dart';
import '../data/sample_recipes.dart';

/// UTIL HELPERS
bool containsAllLower(List<String> source, List<Ingredient> need) {
  final s = source.map((e) => e.toLowerCase()).toSet();
  return need.every((i) => s.contains(i.name.toLowerCase()));
}

List<String> missingIngredients(List<String> source, List<Ingredient> need) {
  final s = source.map((e) => e.toLowerCase()).toSet();
  return need
      .map((i) => i.name)
      .where((n) => !s.contains(n.toLowerCase()))
      .toList();
}

/// Find recipes that match the fridge (exact or almost)
List<RecipeMatch> findPossibleRecipes(List<String> fridge) {
  final List<RecipeMatch> out = [];
  for (final r in sampleRecipes) {
    final missing = missingIngredients(fridge, r.ingredients);
    final matchPercent = 1 - (missing.length / r.ingredients.length);
    out.add(
        RecipeMatch(recipe: r, missing: missing, matchPercent: matchPercent));
  }
  out.sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
  return out;
}

List<String> generateQuickIdeas(List<String> fridge) {
  final s = fridge.map((e) => e.toLowerCase()).toSet();
  final ideas = <String>[];
  if (s.containsAll({'pão', 'manteiga'}))
    ideas.add('Pão na manteiga simples e rápido');
  if (s.containsAll({'pão', 'ovo', 'manteiga'})) ideas.add('Omelete no pão');
  if (s.containsAll({'leite', 'achocolatado'}))
    ideas.add('Achocolatado quente');
  if (s.containsAll({'ovo', 'açúcar', 'manteiga'}))
    ideas.add('Bolo simples (pode faltar farinha)');
  if (ideas.isEmpty)
    ideas.add('Tente combinar pão, ovo ou leite para receitas rápidas.');
  return ideas;
}

/// Recipe generation logic (mock IA)
Future<String> generateRecipeSuggestion(
    List<String> fridge, AppState app) async {
  await Future.delayed(Duration(milliseconds: 800));
  // First try exact match
  for (final r in sampleRecipes) {
    if (containsAllLower(fridge, r.ingredients)) {
      return composeRecipeText(r, matched: true);
    }
  }
  // Try best match
  RecipeMatch best = findPossibleRecipes(fridge).first;
  if (best.matchPercent >= 0.6) {
    return composeRecipeText(best.recipe, matched: best.missing.isEmpty);
  }
  // Otherwise give creative suggestions based on fridge
  final ideas = generateQuickIdeas(fridge);
  final buff = StringBuffer();
  buff.writeln('Não encontrei uma receita exata, mas aqui vão ideias:');
  for (final i in ideas) buff.writeln('- $i');
  buff.writeln(
      '\nTambém posso transformar uma receita que você gostar (ex.: Lanche do Max) em versão mais saudável, proteica ou vegetariana.');
  return buff.toString();
}

String composeRecipeText(Recipe r, {bool matched = false}) {
  final buff = StringBuffer();
  buff.writeln('🍽 ${r.name}');
  buff.writeln('Tempo: ${r.timeMinutes} min • Dificuldade: ${r.difficulty}');
  buff.writeln('');
  buff.writeln('Ingredientes:');
  for (final ing in r.ingredients) {
    buff.writeln('- ${ing.name}: ${ing.quantity}');
  }
  buff.writeln('');
  buff.writeln('Modo de preparo:\n${r.steps.map((s) => '- $s').join('\n')}');
  if (r.subs.isNotEmpty) {
    buff.writeln('\nSubstituições possíveis:');
    for (final s in r.subs) {
      buff.writeln(
          '- ${s.ingredient} → ${s.suggestion}${s.essential ? ' (essencial, cuidado)' : ''}');
    }
  }
  buff.writeln(
      '\nDica da IA: ajuste porções conforme sua meta de calorias/proteína.');
  return buff.toString();
}

/// Very simple transformation - returned as text explanation
String transformRecipe(Recipe r, String mode, AppState app) {
  // This is a mocked transformation for demo purposes.
  final buffer = StringBuffer();
  buffer.writeln('Transformação: $mode');
  buffer.writeln('Receita original: ${r.name}');
  buffer.writeln('Ingredientes base:');
  for (final ing in r.ingredients) {
    buffer.writeln('- ${ing.name}: ${ing.quantity}');
  }
  buffer.writeln('');
  if (mode == 'Saudável') {
    buffer.writeln(
        '- Substituir açúcar por adoçante natural ou reduzir a quantidade.');
    buffer.writeln('- Usar farinha integral quando possível.');
    buffer.writeln('- Reduzir manteiga e usar óleo em menor quantidade.');
  } else if (mode == 'Proteica') {
    buffer.writeln(
        '- Acrescentar ovos, peito de frango desfiado ou proteína em pó se for doce.');
    buffer.writeln(
        '- Substituir parte dos carboidratos por fonte proteica (ex: ricota, queijo cottage).');
  } else if (mode == 'Vegetariana') {
    buffer.writeln(
        '- Retirar ingredientes animais e substituir por leguminosas ou tofu conforme a receita.');
  } else if (mode == 'Barata') {
    buffer.writeln(
        '- Usar ingredientes locais e de baixo custo; substituir queijos caros por versões mais simples.');
  }
  buffer.writeln('');
  buffer.writeln('Modo de preparo ajustado:');
  buffer.writeln(r.steps.map((s) => s).join('\n'));
  return buffer.toString();
}
