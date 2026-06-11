import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';

class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final AuthController _authController = AuthController();

  late TextEditingController _nomController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  String _roleSelectionne = 'client'; // <-- Valeur par défaut initiale

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Bouton retour natif géré par l'AppBar (Séance 3)
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        title: const Text('Inscription'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade600,
              Colors.blue.shade300,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Rejoindre FlexOrder',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // 1. Champ Nom
                    TextField(
                      controller: _nomController,
                      decoration: InputDecoration(
                        labelText: 'Nom complet du commerce',
                        prefixIcon: const Icon(Icons.storefront_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Champ Email
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Adresse Email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Champ Mot de passe
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe (6 caractères min)',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. CORRECTIONS : Ajout du menu déroulant pour la sélection du Rôle métier
                    DropdownButtonFormField<String>(
                      value: _roleSelectionne,
                      decoration: InputDecoration(
                        labelText: "Type de compte",
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'client',
                          child: Text('Client (Acheteur)'),
                        ),
                        DropdownMenuItem(
                          value: 'vendeur',
                          child: Text('Vendeur (Commerçant)'),
                        ),
                      ],
                      onChanged: (nouveauRole) {
                        setState(() {
                          _roleSelectionne = nouveauRole!;
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    // Bouton Enregistrer (Insert SQL)
                    ElevatedButton(
                      onPressed: () async {
                        String nom = _nomController.text.trim();
                        String email = _emailController.text.trim();
                        String password = _passwordController.text.trim();

                        if (nom.isEmpty || email.isEmpty || password.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Champs incomplets')),
                          );
                          return;
                        }

                        // CORRECTION : Transmission du rôle sélectionné au contrôleur d'authentification
                        bool succes = await _authController.inscrireUtilisateur(
                          nom: nom,
                          email: email,
                          password: password,
                          role: _roleSelectionne, // <-- Paramètre dynamique injecté
                        );

                        if (succes) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Compte créé ! Connectez-vous.')),
                            );
                            // Séance 3 : On ferme l'écran actuel pour revenir au formulaire de connexion
                            Navigator.pop(context);
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Erreur : Email peut-être déjà utilisé')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "S'inscrire",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}