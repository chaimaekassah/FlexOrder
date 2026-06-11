import 'package:flutter/material.dart';
import 'views/connexion_screen.dart'; // On va créer ce fichier juste après

void main() {
  runApp(const FlexOrderApp());
}

class FlexOrderApp extends StatelessWidget {
  const FlexOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FlexOrder SaaS',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Le premier écran sur lequel l'utilisateur va atterrir
      home: const ConnexionScreen(), 
    );
  }
}