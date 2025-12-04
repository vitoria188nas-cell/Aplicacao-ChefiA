import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../data/sample_recipes.dart';
import 'category_page.dart';
import 'recipe_detail_page.dart';

/// PAGE: Recipes Home (categories grid + suggestion tiles)
class RecipesHomePage extends StatelessWidget {
  final List<CategoryItem> categories = [
    CategoryItem('Bolos', Icons.celebration),
    CategoryItem('Cozinha rápida', Icons.timer),
    CategoryItem('Doces', Icons.cake),
    CategoryItem('Lanches', Icons.fastfood),
    CategoryItem('Marmitas', Icons.lunch_dining),
    CategoryItem('Massas', Icons.ramen_dining),
    CategoryItem('Padaria', Icons.bakery_dining),
    CategoryItem('Pizzas', Icons.local_pizza),
    CategoryItem('Salgados', Icons.set_meal),
    CategoryItem('Sopas e caldos', Icons.soup_kitchen),
    CategoryItem('Festividades', Icons.celebration_outlined),
    CategoryItem('Tudo', Icons.grid_view),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Sugestão do dia (IA)
          SuggestionBanner(),

          SizedBox(height: 12),
          // Grid de categorias
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: categories
                  .map((c) => GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryPage(category: c.title),
                              ));
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(c.icon, size: 32, color: Color(0xFF800020)),
                              SizedBox(height: 8),
                              Text(c.title, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryItem {
  final String title;
  final IconData icon;
  CategoryItem(this.title, this.icon);
}

class SuggestionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Sugestão aleatória com base no perfil
    final rnd = Random();
    final sample = sampleRecipes[rnd.nextInt(sampleRecipes.length)];
    return Card(
      color: Color(0xFF800020),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(Icons.star, color: Colors.white),
        title: Text('Sugestão do dia', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('${sample.name} • ${sample.timeMinutes} min', style: TextStyle(color: Colors.white70)),
        trailing: Text('Ver', style: TextStyle(color: Colors.white)),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: sample)));
        },
      ),
    );
  }
}
