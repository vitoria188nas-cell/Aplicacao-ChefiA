import 'package:flutter/material.dart';
import 'widgets/app_state_provider.dart';
import 'pages/root_page.dart';

void main() {
  runApp(ChefIAApp());
}

class ChefIAApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChefIA',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: Color(0xFF800020),
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF800020)),
      ),
      home: AppStateProvider(child: RootPage()),
      debugShowCheckedModeBanner: false,
    );
  }
}
