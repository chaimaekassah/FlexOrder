import '../services/database_service.dart';
import '../models/user_model.dart';

class AuthController {
  final DatabaseService _dbService = DatabaseService.instance;

  // 1. CORRECTION INSCRIPTION : Ajout du paramètre nommé 'role' requis
  Future<bool> inscrireUtilisateur({
    required String nom,
    required String email,
    required String password,
    required String role, // <-- Requis pour l'étape 3
  }) async {
    final db = await _dbService.database;
    try {
      // Insertion persistante dans SQLite avec le rôle choisi
      await db.insert('utilisateurs', {
        'nom': nom,
        'email': email,
        'password': password,
        'role': role, // <-- Ici, 'role' est bien le paramètre reçu par la méthode !
      });
      return true;
    } catch (e) {
      print("Erreur d'inscription dans SQLite : $e");
      return false;
    }
  }

  // 2. CORRECTION CONNEXION : Renvoie un UserModel complet contenant le rôle
  Future<Map<String, dynamic>?> connecterUtilisateur({
    required String email,
    required String password,
  }) async {
    final db = await _dbService.database;
    try {
      // Requête de vérification des identifiants (Séance 4 du cours)
      final List<Map<String, dynamic>> resultats = await db.query(
        'utilisateurs',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (resultats.isNotEmpty) {
        // On renvoie la Map brute du premier utilisateur trouvé
        // Elle sera lue par main_navigation.dart pour extraire le rôle
        return resultats.first;
      }
      return null; // Aucun utilisateur correspondant trouvé
    } catch (e) {
      print("Erreur de connexion SQLite : $e");
      return null;
    }
  }
}