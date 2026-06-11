class VenteModel {
  final int? id;
  final int acheteurId;
  final String acheteurNom; // Sera alimenté par la jointure SQL lors de la lecture
  final int produitId;
  final String nomProduit;
  final int quantite;
  final double prixUnitaire;
  final String dateTransaction;

  VenteModel({
    this.id,
    required this.acheteurId,
    this.acheteurNom = '',
    required this.produitId,
    required this.nomProduit,
    required this.quantite,
    required this.prixUnitaire,
    required this.dateTransaction,
  });

  // Traducteur JSON (SQLite) -> Objet Dart
  factory VenteModel.fromJson(Map<String, dynamic> json) {
    return VenteModel(
      id: json['id'],
      acheteurId: json['acheteur_id'] ?? 0,
      acheteurNom: json['acheteur_nom'] ?? '', // Récupéré de la jointure avec la table utilisateurs
      produitId: json['produit_id'] ?? 0,
      nomProduit: json['nom_produit'] ?? '',
      quantite: json['quantite'] ?? 0,
      prixUnitaire: (json['prix_unitaire'] as num?)?.toDouble() ?? 0.0,
      dateTransaction: json['date_transaction'] ?? '',
    );
  }

  // Traducteur Objet Dart -> Map pour SQLite
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'acheteur_id': acheteurId,
      'produit_id': produitId,
      'nom_produit': nomProduit,
      'quantite': quantite,
      'prix_unitaire': prixUnitaire,
      'date_transaction': dateTransaction,
    };
  }

  // Prix total de cette ligne de vente
  double get total => quantite * prixUnitaire;
}
