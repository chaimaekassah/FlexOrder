import '../services/database_service.dart';
import '../models/user_model.dart';

class AuthController {
  final DatabaseService _dbService = DatabaseService.instance;

  // Validation de l'email
  String? validerEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre adresse email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Veuillez entrer un email valide';
    }
    return null;
  }

  // Validation du mot de passe
  String? validerMotDePasse(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }

  // LOGIQUE REELLE : Inscription (Sign Up) - Écriture dans SQLite avec rôle
  Future<bool> inscrireUtilisateur({
    required String nom,
    required String email,
    required String password,
    required String role,
  }) async {
    final db = await _dbService.database;

    try {
      // Insertion brute SQL sécurisée contre les injections
      await db.insert('utilisateurs', {
        'nom': nom,
        'email': email,
        'password': password, // Note pour plus tard : idéalement à crypter
        'role': role,
      });
      return true; // Inscription réussie
    } catch (e) {
      print("Erreur d'inscription SQLite : $e");
      return false; // Échec (ex: email déjà existant)
    }
  }

  // LOGIQUE REELLE : Connexion (Sign In) - Lecture dans SQLite (retourne UserModel)
  Future<UserModel?> connecterUtilisateur({
    required String email,
    required String password,
  }) async {
    final db = await _dbService.database;

    // Requête de sélection avec filtres WHERE
    final List<Map<String, dynamic>> resultat = await db.query(
      'utilisateurs',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (resultat.isNotEmpty) {
      return UserModel.fromJson(resultat.first); // On renvoie l'utilisateur typé
    }
    return null; // Utilisateur introuvable ou mauvais mot de passe
  }

  // Récupérer tous les comptes acheteurs pour les lister lors des ventes faites par un Vendeur/Admin
  Future<List<UserModel>> recupererAcheteurs() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> resultat = await db.query(
      'utilisateurs',
      where: 'role = ?',
      whereArgs: ['Acheteur'],
    );
    return List.generate(resultat.length, (i) {
      return UserModel.fromJson(resultat[i]);
    });
  }
}