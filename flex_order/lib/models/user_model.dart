class UserModel {
  final int? id; // <-- CORRECTION : Un ID SQLite auto-incrémenté est un 'int' et il est nul avant l'inscription
  final String nom;
  final String email;
  final String role; // <-- CORRECTION : Ajout du rôle métier ('admin', 'vendeur', 'client')

  UserModel({
    this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  // Traducteur JSON (Base de données SQLite) -> Objet Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?, // Extraction sécurisée de l'entier
      nom: json['nom'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'client', // 'client' par défaut si le champ est vide
    );
  }

  // Traducteur Objet Dart -> Map pour l'insertion SQL
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id, // On n'envoie l'id que s'il existe déjà
      'nom': nom,
      'email': email,
      'role': role, // Transmission du rôle vers SQLite
    };
  }
}