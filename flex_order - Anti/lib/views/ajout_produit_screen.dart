import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';

class AjoutProduitScreen extends StatefulWidget {
  const AjoutProduitScreen({super.key});

  @override
  State<AjoutProduitScreen> createState() => _AjoutProduitScreenState();
}

class _AjoutProduitScreenState extends State<AjoutProduitScreen> {
  // Clé globale pour contrôler et valider le formulaire (Séance 1)
  final _formKey = GlobalKey<FormState>();
  final ProductController _productController = ProductController();

  late TextEditingController _nomController;
  late TextEditingController _prixController;
  late TextEditingController _imageController;
  late TextEditingController _quantiteController; // <-- MODIFICATION : Déclaration du contrôleur pour la quantité

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController();
    _prixController = TextEditingController();
    _imageController = TextEditingController();
    _quantiteController = TextEditingController(); // <-- MODIFICATION : Initialisation
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prixController.dispose();
    _imageController.dispose();
    _quantiteController.dispose(); // <-- MODIFICATION : Libération de la mémoire
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un Producit'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey, // Liaison de la clé de validation
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Nouveau produit',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // 1. Champ Nom du Produit avec validation
              TextFormField(
                controller: _nomController,
                decoration: InputDecoration(
                  labelText: 'Nom du produit',
                  prefixIcon: const Icon(Icons.shopping_bag_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer un nom de produit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. Champ Prix avec validation numérique
              TextFormField(
                controller: _prixController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Prix (DH)',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un prix';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un chiffre valide';
                  }
                  if (double.parse(value) <= 0) {
                    return 'Le prix doit être supérieur à 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. MODIFICATION : Champ Quantité en stock avec validation
              TextFormField(
                controller: _quantiteController,
                keyboardType: TextInputType.number, // Clavier numérique standard
                decoration: InputDecoration(
                  labelText: 'Quantité disponible en stock',
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer une quantité';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre entier valide';
                  }
                  if (int.parse(value) < 0) {
                    return 'La quantité ne peut pas être négative';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 4. Champ URL de l'image
              TextFormField(
                controller: _imageController,
                decoration: InputDecoration(
                  labelText: "URL de l'image du produit",
                  prefixIcon: const Icon(Icons.link_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: 'https://example.com/image.png',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Veuillez entrer l'url d'une image";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Bouton Enregistrer en Base de Données (C du CRUD)
              ElevatedButton(
                onPressed: () async {
                  // Déclenche la validation automatique de tous les champs !
                  if (_formKey.currentState!.validate()) {
                    
                    // MODIFICATION : Création de l'objet modèle incluant la quantité
                    final nouveauProduit = ProductModel(
                      nom: _nomController.text.trim(),
                      prix: double.parse(_prixController.text.trim()),
                      imageUrl: _imageController.text.trim(),
                      quantite: int.parse(_quantiteController.text.trim()), // <-- Transmission ici
                    );

                    // Appel du contrôleur pour l'insertion SQLite
                    bool succes = await _productController.ajouterProduit(nouveauProduit);

                     if (succes) {
                       if (context.mounted) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text('Produit ajouté avec succès !')),
                         );
                         // On ferme l'écran d'ajout et on retourne 'true' pour dire au Dashboard de se rafraîchir
                         Navigator.pop(context, true);
                       }
                     } else {
                       if (context.mounted) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text("Erreur lors de l'ajout")),
                         );
                       }
                     }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Enregistrer le produit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}