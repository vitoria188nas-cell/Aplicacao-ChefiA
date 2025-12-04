import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../utils/recipe_helpers.dart';

/// PAGE: Tips (Dicas)
class TipsPage extends StatelessWidget {
  final List<String> quickTips = [
    'Se o arroz grudar, coloque uma cebola no fundo enquanto cozinha.',
    'Para medir sem balança, 1 xícara = 240 ml (aprox).',
    'Evite mexer massa de bolo demais para não perder leveza.',
    'Congelar porções pequenas ajuda na praticidade.',
    'Se o macarrão ficou salgado, adicione batata durante o cozimento.',
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(children: [
        Text('Dicas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF800020)),
            icon: Icon(Icons.swap_horiz),
            label: Text('Substituição de ingredientes'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubstitutionPage())),
          ),
          ElevatedButton.icon(
            icon: Icon(Icons.kitchen),
            label: Text('Dicas gerais de cozinha'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GeneralTipsPage(tips: quickTips))),
          ),
          ElevatedButton.icon(
            icon: Icon(Icons.person),
            label: Text('Dicas personalizadas (perfil)'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileTipsPage())),
          ),
          ElevatedButton.icon(
            icon: Icon(Icons.lightbulb),
            label: Text('Dicas por ingredientes (sua geladeira)'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => IngredientTipsForFridge())),
          ),
        ]),
        SizedBox(height: 12),
        Expanded(child: ListView.builder(itemCount: quickTips.length, itemBuilder: (_, i) => Card(child: ListTile(title: Text(quickTips[i]))))),
      ]),
    );
  }
}

/// Substitution page (queries simple)
class SubstitutionPage extends StatefulWidget {
  @override
  _SubstitutionPageState createState() => _SubstitutionPageState();
}

class _SubstitutionPageState extends State<SubstitutionPage> {
  final TextEditingController _controller = TextEditingController();
  final Map<String, List<String>> subs = {
    'açúcar': ['adoçante', 'mel', 'açúcar de coco'],
    'manteiga': ['óleo vegetal', 'margarina'],
    'leite': ['leite vegetal', 'água + um pouco de manteiga'],
    'ovo': ['linhaça + água (liga)', 'banana amassada (em bolos)'],
    'farinha de trigo': ['farinha de aveia', 'farinha integral'],
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String query = _controller.text.trim().toLowerCase();
    final results = subs.entries.where((e) => e.key.contains(query) || query.isEmpty).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Substituições'), backgroundColor: Color(0xFF800020)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          TextField(controller: _controller, decoration: InputDecoration(labelText: 'Qual ingrediente?', hintText: 'ex: açúcar'), onChanged: (_) => setState(() {})),
          SizedBox(height: 12),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text('Sem sugestões para "$query"'))
                : ListView(children: results.map((e) {
                    return Card(
                      child: ListTile(
                        title: Text(e.key),
                        subtitle: Text('Sugestões: ${e.value.join(', ')}'),
                      ),
                    );
                  }).toList()),
          )
        ]),
      ),
    );
  }
}

class GeneralTipsPage extends StatelessWidget {
  final List<String> tips;
  GeneralTipsPage({required this.tips});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dicas Gerais'), backgroundColor: Color(0xFF800020)),
      body: ListView.builder(itemCount: tips.length, itemBuilder: (_, i) => Card(child: ListTile(title: Text(tips[i])))),
    );
  }
}

class ProfileTipsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Scaffold(
      appBar: AppBar(title: Text('Dicas pelo perfil'), backgroundColor: Color(0xFF800020)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Baseado no seu perfil:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Dieta: ${app.diet}'),
          Text('Restrições: ${app.restrictions.join(', ')}'),
          SizedBox(height: 12),
          if (app.diet == 'Proteica' || app.diet == 'Proteica (pra quem treina igual cavala)') ...[
            Card(child: ListTile(title: Text('Dica proteica'), subtitle: Text('Adicione ovos, frango e leguminosas nas refeições.'))),
          ] else if (app.diet == 'Vegana') ...[
            Card(child: ListTile(title: Text('Dica vegana'), subtitle: Text('Use tofu, grãos e fábrica de proteínas vegetais.'))),
          ] else ...[
            Card(child: ListTile(title: Text('Dica geral'), subtitle: Text('Varie legumes e cereais para ter refeições equilibradas.'))),
          ],
        ]),
      ),
    );
  }
}

class IngredientTipsForFridge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final fridge = app.fridge;
    return Scaffold(
      appBar: AppBar(title: Text('Dicas com seus ingredientes'), backgroundColor: Color(0xFF800020)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: fridge.isEmpty
            ? Center(child: Text('Adicione ingredientes na aba Ingredientes primeiro'))
            : ListView(children: [
                Text('Com o que você tem:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(fridge.join(', ')),
                SizedBox(height: 12),
                Card(child: ListTile(title: Text('Ideias rápidas'), subtitle: Text(generateQuickIdeas(fridge).join('\n')))),
              ]),
      ),
    );
  }
}
