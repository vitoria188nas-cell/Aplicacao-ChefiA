import 'package:flutter/material.dart';
import '../data/sample_recipes.dart';
import 'recipe_detail_page.dart';

/// Category Page - mostra receitas por categoria
class CategoryPage extends StatelessWidget {
  final String category;
  CategoryPage({required this.category});

  @override
  Widget build(BuildContext context) {
    final list = category == 'Tudo' ? sampleRecipes : sampleRecipes.where((r) {
      if (category == 'Pizzas') return r.category == 'Massas' || r.name.toLowerCase().contains('pizza');
      return r.category == category || r.category.toLowerCase().contains(category.toLowerCase());
    }).toList();
    
    // Sort recipes alphabetically by name
    list.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text(category), backgroundColor: Color(0xFF800020)),
      body: ListView.builder(
        itemCount: list.length,
        itemBuilder: (_, i) {
          final r = list[i];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text(r.name[0]), backgroundColor: Colors.grey.shade200, foregroundColor: Color(0xFF800020)),
              title: Text(r.name),
              subtitle: Text('${r.timeMinutes} min • ${r.difficulty}'),
              trailing: Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: r))),
            ),
          );
        },
      ),
    );
  }
}
