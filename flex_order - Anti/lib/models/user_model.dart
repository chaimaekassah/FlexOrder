class UserModel {
  final String id;
  final String email;
  final String nom;
  final String role; // 'Admin', 'Vendeur', 'Acheteur'

  UserModel({
    required this.id,
    required this.email,
    required this.nom,
    required this.role,
  });

  // Pour transformer les données reçues de la base de données (JSON) en objet Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      nom: json['nom'] ?? '',
      role: json['role'] ?? 'Acheteur',
    );
  }

  // Pour transformer notre objet Dart en JSON si on veut l'enregistrer localement
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nom': nom,
      'role': role,
    };
  }
}