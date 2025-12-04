import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/recipe.dart';
import '../utils/recipe_helpers.dart';

/// Recipe Detail Page
class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;
  RecipeDetailPage({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Scaffold(
      appBar:
          AppBar(title: Text(recipe.name), backgroundColor: Color(0xFF800020)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // header card
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(children: [
                Expanded(
                    child: Text(recipe.name,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${recipe.timeMinutes} min'),
                  SizedBox(height: 6),
                  Text(recipe.difficulty),
                ])
              ]),
            ),
          ),

          SizedBox(height: 10),
          Text('Ingredientes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...recipe.ingredients.map((ing) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(ing.name),
                subtitle: Text(ing.quantity,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                trailing: IconButton(
                  icon: Icon(Icons.add, color: Color(0xFF800020)),
                  onPressed: () {
                    app.addIngredient(ing.name);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            '${ing.name} adicionado à sua geladeira virtual')));
                  },
                ),
              )),
          SizedBox(height: 8),
          Text('Modo de preparo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...recipe.steps.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text('• $s'),
              )),
          SizedBox(height: 10),
          Text('Dicas & Substituições',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...recipe.subs.map((s) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${s.ingredient} → ${s.suggestion}'),
                subtitle: s.essential
                    ? Text('Essencial: não recomendado substituir')
                    : null,
              )),
          SizedBox(height: 10),
          if (AppState.instance.showMacros) ...[
            Text('Informações nutricionais',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Row(
              children: [
                NutritionChip('kcal', recipe.nutrition.calories.toString()),
                SizedBox(width: 8),
                NutritionChip('proteína', '${recipe.nutrition.protein}g'),
                SizedBox(width: 8),
                NutritionChip('carb', '${recipe.nutrition.carbs}g'),
                SizedBox(width: 8),
                NutritionChip('gord', '${recipe.nutrition.fats}g'),
              ],
            ),
            SizedBox(height: 10),
          ],
          Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF800020)),
                onPressed: () {
                  AppState.instance.addHistory(recipe.name);
                  AppState.instance.addFavorite(recipe.name);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text('Receita salva nos favoritos e histórico')));
                },
                icon: Icon(Icons.favorite),
                label: Text('Favoritar'),
              ),
              SizedBox(width: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: Colors.black),
                onPressed: () {
                  // show variations
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => VariationSheet(recipe: recipe),
                  );
                },
                icon: Icon(Icons.transform),
                label: Text('Transformar'),
              )
            ],
          ),
        ]),
      ),
    );
  }
}

class NutritionChip extends StatelessWidget {
  final String label;
  final String value;
  NutritionChip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}

/// Variations sheet (more healthy, proteica, vegetariana, barata)
class VariationSheet extends StatelessWidget {
  final Recipe recipe;
  VariationSheet({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Transformar "${recipe.name}"',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF800020)),
                onPressed: () {
                  final res = transformRecipe(recipe, 'Saudável', app);
                  Navigator.pop(context);
                  showDialog(
                      context: context,
                      builder: (_) => SimpleDialog(
                          contentPadding: EdgeInsets.all(12),
                          children: [Text(res)]));
                },
                child: Text('Versão saudável')),
            ElevatedButton(
                onPressed: () {
                  final res = transformRecipe(recipe, 'Proteica', app);
                  Navigator.pop(context);
                  showDialog(
                      context: context,
                      builder: (_) => SimpleDialog(
                          contentPadding: EdgeInsets.all(12),
                          children: [Text(res)]));
                },
                child: Text('Versão proteica')),
            ElevatedButton(
                onPressed: () {
                  final res = transformRecipe(recipe, 'Vegetariana', app);
                  Navigator.pop(context);
                  showDialog(
                      context: context,
                      builder: (_) => SimpleDialog(
                          contentPadding: EdgeInsets.all(12),
                          children: [Text(res)]));
                },
                child: Text('Versão vegetariana')),
            ElevatedButton(
                onPressed: () {
                  final res = transformRecipe(recipe, 'Barata', app);
                  Navigator.pop(context);
                  showDialog(
                      context: context,
                      builder: (_) => SimpleDialog(
                          contentPadding: EdgeInsets.all(12),
                          children: [Text(res)]));
                },
                child: Text('Versão barata')),
          ],
        ),
        SizedBox(height: 12),
      ]),
    );
  }
}
