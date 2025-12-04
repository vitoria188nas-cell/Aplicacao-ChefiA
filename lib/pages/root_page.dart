import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../pages/recipes_home_page.dart';
import '../pages/ingredients_page.dart';
import '../pages/tips_page.dart';
import '../pages/profile_page.dart';

/// Root with Bottom Navigation
class RootPage extends StatefulWidget {
  @override
  _RootPageState createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _index = 0;
  final pages = [
    RecipesHomePage(),
    IngredientsPage(),
    TipsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text('ChefIA', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Color(0xFF800020),
      ),
      body: pages[_index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white54, width: 1)),
          color: Colors.white,
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          selectedItemColor: Color(0xFF800020),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Receitas'),
            BottomNavigationBarItem(icon: Icon(Icons.kitchen), label: 'Ingredientes'),
            BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'Dicas'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}
