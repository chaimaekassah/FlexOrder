import '../services/database_service.dart';
import '../models/product_model.dart';
import '../models/vente_model.dart';

class ProductController {
  final DatabaseService _dbService = DatabaseService.instance;

  // C - CREATE : Ajouter un produit dans SQLite
  Future<bool> ajouterProduit(ProductModel produit) async {
    final db = await _dbService.database;
    try {
      await db.insert('panier', produit.toJson()); // On utilise la table panier pour stocker nos items
      return true;
    } catch (e) {
      print("Erreur d'ajout de produit : $e");
      return false;
    }
  }

  // R - READ : Récupérer tous les produits de la base de données
  Future<List<ProductModel>> recupererProduits() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query('panier');
    
    return List.generate(maps.length, (i) {
      return ProductModel.fromJson(maps[i]);
    });
  }

  // U - UPDATE : Modifier un produit
  Future<void> modifierProduit(ProductModel produit) async {
    final db = await _dbService.database;
    await db.update(
      'panier',
      produit.toJson(),
      where: 'id = ?',
      whereArgs: [produit.id],
    );
  }

  // D - DELETE : Supprimer un produit
  Future<void> supprimerProduit(int id) async {
    final db = await _dbService.database;
    await db.delete(
      'panier',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Action de vente : Diminue la quantité de stock et insère un enregistrement dans la table ventes (Transaction SQL)
  Future<bool> vendreProduit(ProductModel produit, int quantiteAchetee, int acheteurId) async {
    final db = await _dbService.database;
    
    // Sécurité : On vérifie qu'on ne vend pas plus que ce qu'on a en stock
    if (produit.quantite < quantiteAchetee) {
      print("Stock insuffisant !");
      return false; 
    }

    try {
      // Exécution de l'opération dans une transaction SQLite pour assurer la cohérence
      await db.transaction((txn) async {
        // 1. Calcul et mise à jour du nouveau stock restant
        int nouvelleQuantite = produit.quantite - quantiteAchetee;
        await txn.update(
          'panier',
          {'quantite': nouvelleQuantite},
          where: 'id = ?',
          whereArgs: [produit.id],
        );

        // 2. Enregistrement de la transaction nominative
        await txn.insert('ventes', {
          'acheteur_id': acheteurId,
          'produit_id': produit.id,
          'nom_produit': produit.nom,
          'quantite': quantiteAchetee,
          'prix_unitaire': produit.prix,
          'date_transaction': DateTime.now().toIso8601String(),
        });
      });
      return true; 
    } catch (e) {
      print("Erreur lors de la vente : $e");
      return false;
    }
  }

  // Récupérer l'historique complet des ventes (pour Vendeurs & Admins) avec le nom de l'acheteur
  Future<List<VenteModel>> recupererVentes() async {
    final db = await _dbService.database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT ventes.*, utilisateurs.nom AS acheteur_nom
      FROM ventes
      INNER JOIN utilisateurs ON ventes.acheteur_id = utilisateurs.id
      ORDER BY date_transaction DESC
    ''');

    return List.generate(maps.length, (i) {
      return VenteModel.fromJson(maps[i]);
    });
  }

  // Récupérer les achats spécifiques d'un client (pour l'écran "Mes Achats" de l'Acheteur)
  Future<List<VenteModel>> recupererVentesPourAcheteur(int acheteurId) async {
    final db = await _dbService.database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT ventes.*, utilisateurs.nom AS acheteur_nom
      FROM ventes
      INNER JOIN utilisateurs ON ventes.acheteur_id = utilisateurs.id
      WHERE ventes.acheteur_id = ?
      ORDER BY date_transaction DESC
    ''', [acheteurId]);

    return List.generate(maps.length, (i) {
      return VenteModel.fromJson(maps[i]);
    });
  }
}