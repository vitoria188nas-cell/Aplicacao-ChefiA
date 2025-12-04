import 'package:flutter/material.dart';
import '../models/app_state.dart';

/// PAGE: Profile
class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final List<String> dietOptions = [
    'Nenhuma',
    'Vegetariana',
    'Vegana',
    'Low Carb',
    'Proteica',
    'Sem lactose',
    'Sem glúten',
  ];

  final List<String> restrictionOptions = [
    'Lactose',
    'Glúten',
    'Castanhas',
    'Ovo',
    'Frutos do mar',
  ];

  late TextEditingController _nameController;
  final TextEditingController _calController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final app = AppState.instance;
    _nameController = TextEditingController(text: app.name);
    _calController.text = app.calGoal.toString();
    _proteinController.text = app.proteinGoal.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _calController.dispose();
    _proteinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          Text('Perfil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(labelText: 'Nome'),
            controller: _nameController,
            onChanged: (v) {
              app.name = v;
            },
          ),
          SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: app.skill,
                items: ['Iniciante', 'Médio', 'Avançado'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {
                  if (v != null) app.skill = v;
                  setState(() {});
                },
                decoration: InputDecoration(labelText: 'Nível de habilidade'),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: app.diet,
                items: dietOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {
                  if (v != null) app.setDiet(v);
                  setState(() {});
                },
                decoration: InputDecoration(labelText: 'Tipo de dieta'),
              ),
            ),
          ]),
          SizedBox(height: 12),
          Text('Restrições alimentares', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: restrictionOptions
                .map((r) => FilterChip(
                      label: Text(r),
                      selected: app.restrictions.contains(r),
                      onSelected: (_) {
                        app.toggleRestriction(r);
                        setState(() {});
                      },
                    ))
                .toList(),
          ),
          SizedBox(height: 12),
          Text('Metas (opcional)', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            Expanded(
                child: TextField(
              controller: _calController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Calorias/dia'),
            )),
            SizedBox(width: 8),
            Expanded(
                child: TextField(
              controller: _proteinController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Proteína (g/dia)'),
            )),
          ]),
          SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF800020)),
            onPressed: () {
              final cal = int.tryParse(_calController.text) ?? AppState.instance.calGoal;
              final p = int.tryParse(_proteinController.text) ?? AppState.instance.proteinGoal;
              app.setGoals(cal: cal, p: p);
              app.name = _nameController.text;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Metas salvas')));
            },
            child: Text('Salvar metas'),
          ),
          SizedBox(height: 12),
          Text('Portfólio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          ElevatedButton.icon(
            icon: Icon(Icons.add_a_photo),
            label: Text('Adicionar criação ao portfólio'),
            onPressed: () {
              // Para simplificar, pedimos o nome e comentário numa dialog
              showDialog(
                context: context,
                builder: (_) {
                  final nameC = TextEditingController();
                  final commentC = TextEditingController();
                  int rating = 5;
                  return StatefulBuilder(builder: (context, setStateDialog) {
                    return AlertDialog(
                      title: Text('Nova criação'),
                      content: SingleChildScrollView(
                        child: Column(children: [
                          TextField(controller: nameC, decoration: InputDecoration(labelText: 'Nome da receita')),
                          TextField(controller: commentC, decoration: InputDecoration(labelText: 'Comentário')),
                          SizedBox(height: 8),
                          Row(children: [
                            Text('Avaliação:'),
                            SizedBox(width: 8),
                            DropdownButton<int>(
                                value: rating,
                                items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                                onChanged: (v) {
                                  rating = v ?? 5;
                                  setStateDialog(() {});
                                })
                          ])
                        ]),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF800020)),
                            onPressed: () {
                              final entry = UserRecipeEntry(
                                  recipeName: nameC.text.isEmpty ? 'Minha receita' : nameC.text,
                                  comment: commentC.text,
                                  rating: rating);
                              AppState.instance.addPortfolio(entry);
                              Navigator.pop(context);
                            },
                            child: Text('Salvar'))
                      ],
                    );
                  });
                },
              );
            },
          ),
          SizedBox(height: 8),
          ...AppState.instance.portfolio.map((e) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(e.rating.toString()), backgroundColor: Colors.grey.shade200, foregroundColor: Color(0xFF800020)),
                  title: Text(e.recipeName),
                  subtitle: Text('${e.comment}\n${e.date.toLocal().toString().split('T').first}'),
                ),
              )),
          SizedBox(height: 12),
          Text('Histórico', style: TextStyle(fontWeight: FontWeight.bold)),
          ...AppState.instance.history.reversed.take(6).map((h) {
            final parts = h.split('|');
            final dt = parts[0];
            final name = parts[1];
            return ListTile(title: Text(name), subtitle: Text(dt));
          }),
        ],
      ),
    );
  }
}
