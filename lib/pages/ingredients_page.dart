import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/recipe.dart';
import '../utils/recipe_helpers.dart';
import 'recipe_detail_page.dart';

/// PAGE: Ingredients
class IngredientsPage extends StatefulWidget {
  @override
  _IngredientsPageState createState() => _IngredientsPageState();
}

class _IngredientsPageState extends State<IngredientsPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> commonSuggestions = [
    'pão',
    'ovo',
    'manteiga',
    'açúcar',
    'achocolatado',
    'leite',
    'farinha de trigo',
    'arroz',
    'feijão',
    'queijo',
    'banana',
    'fermento',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(children: [
        // Botão Gerar Receita com IA no topo
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF800020),
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 50),
          ),
          icon: Icon(Icons.auto_awesome),
          label: Text('Gerar Receita com IA'),
          onPressed: () {
            final ingredients = app.fridge;
            showDialog(
              context: context,
              builder: (_) => FutureBuilder<String>(
                future: generateRecipeSuggestion(ingredients, app),
                builder: (context, snap) {
                  return AlertDialog(
                    title: Text('Receita sugerida pela IA', style: TextStyle(color: Color(0xFF800020))),
                    content: snap.connectionState == ConnectionState.waiting
                        ? SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
                        : SingleChildScrollView(child: Text(snap.data ?? 'Nenhuma sugestão')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Fechar', style: TextStyle(color: Color(0xFF800020))),
                      )
                    ],
                  );
                },
              ),
            );
          },
        ),
        SizedBox(height: 12),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: 'Adicionar ingrediente',
            hintText: 'ex: pão, ovo, manteiga',
            suffixIcon: IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                final t = _controller.text.trim();
                if (t.isNotEmpty) {
                  app.addIngredient(t);
                  _controller.clear();
                  setState(() {});
                }
              },
            ),
          ),
          onChanged: (v) => setState(() {}),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              app.addIngredient(v.trim());
              _controller.clear();
              setState(() {});
            }
          },
        ),
        SizedBox(height: 8),
        // suggestions
        Wrap(
          spacing: 8,
          children: commonSuggestions
              .where((s) => _controller.text.isEmpty ? true : s.contains(_controller.text.toLowerCase()))
              .take(8)
              .map((s) => ActionChip(
                    label: Text(s),
                    onPressed: () {
                      app.addIngredient(s);
                      _controller.clear();
                      setState(() {});
                    },
                  ))
              .toList(),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Text('Sua geladeira virtual:', style: TextStyle(fontWeight: FontWeight.bold)),
            Spacer(),
            Text('${app.fridge.length} itens'),
          ],
        ),
        SizedBox(height: 8),
        Expanded(
          child: app.fridge.isEmpty
              ? Center(child: Text('Nenhum ingrediente adicionado 🍅'))
              : ListView.builder(
                  itemCount: app.fridge.length,
                  itemBuilder: (_, i) {
                    final ing = app.fridge[i];
                    return ListTile(
                      title: Text(ing),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          app.removeIngredientAt(i);
                          setState(() {});
                        },
                      ),
                    );
                  },
                ),
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF800020)),
                icon: Icon(Icons.search),
                label: Text('Procurar receitas possíveis'),
                onPressed: () {
                  final list = app.fridge;
                  final possible = findPossibleRecipes(list);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => PossibleRecipesPage(recipes: possible, fridge: list)));
                },
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade700),
              child: Text('Limpar'),
              onPressed: () {
                app.clearFridge();
                setState(() {});
              },
            ),
          ],
        ),
      ]),
    );
  }
}

/// Page showing possible recipes from ingredients
class PossibleRecipesPage extends StatelessWidget {
  final List<RecipeMatch> recipes;
  final List<String> fridge;
  PossibleRecipesPage({required this.recipes, required this.fridge});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Receitas Possíveis'), backgroundColor: Color(0xFF800020)),
      body: ListView.builder(
        itemCount: recipes.length,
        itemBuilder: (_, i) {
          final m = recipes[i];
          final r = m.recipe;
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              title: Text(r.name),
              subtitle: Text('${(m.matchPercent * 100).toStringAsFixed(0)}% • falta: ${m.missing.join(', ')}'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF800020)),
                child: Text('Ver'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: r))),
              ),
            ),
          );
        },
      ),
    );
  }
}
