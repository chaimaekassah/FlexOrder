import '../services/database_service.dart';
import '../models/product_model.dart';

class ProductController {
  final DatabaseService _dbService = DatabaseService.instance;

  // Récupérer tous les produits
  Future<List<ProductModel>> recupererProduits() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query('panier');
    return List.generate(maps.length, (i) => ProductModel.fromJson(maps[i]));
  }

  // Récupérer la liste de tous les utilisateurs (pour le Dropdown du choix de l'acheteur)
  Future<List<Map<String, dynamic>>> recupererAcheteurs() async {
    final db = await _dbService.database;
    return await db.query('utilisateurs', where: "role = 'client'");
  }

  // ENREGISTRER UNE VENTE (Action du bouton bleu "Confirmer la vente" sur ton écran 5)
  Future<bool> enregistrerVente({
    required ProductModel produit,
    required int quantiteAchetee,
    required String nomAcheteur,
  }) async {
    final db = await _dbService.database;

    if (produit.quantite < quantiteAchetee) return false;

    try {
      // Début d'une transaction manuelle SQLite pour garantir la cohérence
      await db.transaction((txn) async {
        // 1. Mettre à jour le stock du produit (U du CRUD)
        int nouveauStock = produit.quantite - quantiteAchetee;
        await txn.update(
          'panier',
          {'quantite': nouveauStock},
          where: 'id = ?',
          whereArgs: [produit.id],
        );

        // 2. Insérer la ligne dans le journal des ventes
        await txn.insert('ventes', {
          'id_produit': produit.id,
          'nom_produit': produit.nom,
          'prix_unitaire': produit.prix,
          'quantite_vendue': quantiteAchetee,
          'nom_acheteur': nomAcheteur,
          'date_vente': DateTime.now().toString(), // Stocke la date du jour
        });
      });
      return true;
    } catch (e) {
      print("Erreur transactionnelle : $e");
      return false;
    }
  }

  // OBTENIR LES STATS (Pour l'écran numéro 1 "Indicateurs Clés")
  Future<Map<String, dynamic>> recupererStatsGlobales() async {
    final db = await _dbService.database;

    // Calcul du revenu total (SUM)
    final revenuResult = await db.rawQuery('SELECT SUM(prix_unitaire * quantite_vendue) as total FROM ventes');
    double revenuTotal = (revenuResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // Nombre de transactions (COUNT)
    final transacResult = await db.rawQuery('SELECT COUNT(*) as total FROM ventes');
    int totalTransactions = transacResult.first['total'] as int? ?? 0;

    // Nombre total de produits différents en catalogue
    final prodResult = await db.rawQuery('SELECT COUNT(*) as total FROM panier');
    int totalProduits = prodResult.first['total'] as int? ?? 0;

    // Alerte Stock bas (< 5)
    final alerteResult = await db.rawQuery('SELECT COUNT(*) as total FROM panier WHERE quantite < 5');
    int alertesStock = alerteResult.first['total'] as int? ?? 0;

    return {
      'revenuTotal': revenuTotal,
      'totalTransactions': totalTransactions,
      'totalProduits': totalProduits,
      'alertesStock': alertesStock,
    };
  }

  // Récupérer le journal complet des transactions (Pour ton écran numéro 2)
  Future<List<Map<String, dynamic>>> recupererJournalVentes() async {
    final db = await _dbService.database;
    return await db.query('ventes', orderBy: 'id DESC'); // Les plus récentes en premier
  }
  // Action de suppression : Retire définitivement le produit de la table panier (D du CRUD)
  Future<bool> supprimerProduit(int id) async {
    final db = await _dbService.database;
    try {
      // Commande native DELETE de sqflite (comme vu en cours lors de la Séance 4)
      await db.delete(
        'panier',
        where: 'id = ?', // On cible le produit par son ID unique
        whereArgs: [id], // Protection contre les injections SQL
      );
      return true; // La suppression a réussi
    } catch (e) {
      print("Erreur lors de la suppression du produit : $e");
      return false;
    }
  }
  // C - CREATE : Insérer un produit dans la table panier (SQLite)
  Future<bool> ajouterProduit(ProductModel produit) async {
    final db = await _dbService.database;
    try {
      // Insertion de la Map générée par le modèle (contenant la quantité)
      await db.insert('panier', produit.toJson());
      return true; // L'insertion a réussi !
    } catch (e) {
      print("Erreur lors de l'insertion du produit dans SQLite : $e");
      return false;
    }
  }
  // 1. RECHERCHE : Filtrer les produits par nom
  Future<List<ProductModel>> rechercherProduits(String requete) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'panier',
      where: 'nom_produit LIKE ?',
      whereArgs: ['%$requete%'],
    );
    return List.generate(maps.length, (i) => ProductModel.fromJson(maps[i]));
  }

  // 2. CLIENT : Récupérer uniquement les achats d'un client précis
  Future<List<Map<String, dynamic>>> recupererAchatsClient(String nomClient) async {
    final db = await _dbService.database;
    return await db.query(
      'ventes',
      where: 'nom_acheteur = ?',
      whereArgs: [nomClient],
      orderBy: 'id DESC',
    );
  }
  // VRAI PROCESSUS : Valider une commande groupée avec gestion relationnelle
  Future<bool> validerCommandeReelle({
    required int idClient,
    required String nomClient,
    required Map<ProductModel, int> panierAchat, // Reçoit { Produit: Quantité_Choisie }
    required double totalFacture,
  }) async {
    final db = await _dbService.database;

    try {
      // On utilise une transaction SQLite unifiée. Si une seule étape échoue, tout est annulé !
      await db.transaction((txn) async {
        
        // A. Insertion de l'entête de la commande
        int idCommandeGenere = await txn.insert('commandes', {
          'id_client': idClient,
          'nom_client': nomClient,
          'date_commande': DateTime.now().toString(),
          'total_commande': totalFacture,
        });

        // B. Parcours de tous les articles du panier pour créer les lignes et baisser les stocks
        for (var entree in panierAchat.entries) {
          ProductModel produit = entree.key;
          int quantiteAchetee = entree.value;

          // 1. Sécurité : Vérification du stock en direct
          if (produit.quantite < quantiteAchetee) {
            throw Exception("Stock insuffisant pour le produit : ${produit.nom}");
          }

          // 2. Écriture de la ligne de facture attachée à notre ID de commande
          await txn.insert('lignes_commande', {
            'id_commande': idCommandeGenere,
            'id_produit': produit.id,
            'nom_produit': produit.nom,
            'quantite': quantiteAchetee,
            'prix_unitaire': produit.prix,
          });

          // 3. Mise à jour physique du stock restant (U du CRUD)
          int nouveauStock = produit.quantite - quantiteAchetee;
          await txn.update(
            'panier',
            {'quantite': nouveauStock},
            where: 'id = ?',
            whereArgs: [produit.id],
          );
        }
      });
      return true; // Tout s'est déroulé avec succès
    } catch (e) {
      print("Échec critique de la transaction de commande : $e");
      return false;
    }
  }
}