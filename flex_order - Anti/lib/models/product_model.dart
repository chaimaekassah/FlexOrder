class ProductModel {
  final int? id;
  final String nom;
  final double prix;
  final String imageUrl;
  final int quantite; // <-- CORRECTION : Ajout de la variable globale

  ProductModel({
    this.id,
    required this.nom,
    required this.prix,
    required this.imageUrl,
    required this.quantite, // <-- CORRECTION : Paramètre obligatoire requis au constructeur
  });

  // Traducteur JSON (Base de données SQLite) -> Objet Dart
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      nom: json['nom_produit'] ?? '',
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] ?? '',
      quantite: json['quantite'] ?? 0, // <-- CORRECTION : Récupération sécurisée de l'entier
    );
  }

  // Traducteur Objet Dart -> Map pour l'insertion SQL
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nom_produit': nom,
      'prix': prix,
      'image_url': imageUrl,
      'quantite': quantite, // <-- CORRECTION : Envoi de la valeur entière vers SQLite
    };
  }
}