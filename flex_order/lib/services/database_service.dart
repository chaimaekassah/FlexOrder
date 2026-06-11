import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flex_order.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Table Utilisateurs avec le champ ROLE
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL -- 'admin', 'vendeur' ou 'client'
      )
    ''');

    // 2. Table Produits (panier)
    await db.execute('''
      CREATE TABLE panier (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom_produit TEXT NOT NULL,
        prix REAL NOT NULL,
        image_url TEXT NOT NULL,
        quantite INTEGER NOT NULL
      )
    ''');

    // 3. Table Ventes (Pour le Journal des Transactions visible sur tes écrans)
    await db.execute('''
      CREATE TABLE ventes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_produit INTEGER NOT NULL,
        nom_produit TEXT NOT NULL,
        prix_unitaire REAL NOT NULL,
        quantite_vendue INTEGER NOT NULL,
        nom_acheteur TEXT NOT NULL,
        date_vente TEXT NOT NULL,
        FOREIGN KEY (id_produit) REFERENCES panier (id)
      )
    ''');
    // À la fin de ta fonction _createDB, juste après la création des tables :
      await db.insert('utilisateurs', {
        'nom': 'ADMINISTRATEUR',
        'email': 'admin@flexorder.ma',
        'password': 'adminpassword', // Tu choisiras le mot de passe de ton choix
        'role': 'admin', // <-- Injecté en dur de manière sécurisée
      });
      // Dans la méthode _createDB de ton DatabaseService, ajoute :

// 1. Table Entête de Commande (La facture générale)
await db.execute('''
  CREATE TABLE commandes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_client INTEGER NOT NULL,
    nom_client TEXT NOT NULL,
    date_commande TEXT NOT NULL,
    total_commande REAL NOT NULL,
    FOREIGN KEY (id_client) REFERENCES utilisateurs (id)
  )
''');

// 2. Table Lignes de Commande (Le détail de chaque produit de la facture)
await db.execute('''
  CREATE TABLE lignes_commande (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_commande INTEGER NOT NULL,
    id_produit INTEGER NOT NULL,
    nom_produit TEXT NOT NULL,
    quantite INTEGER NOT NULL,
    prix_unitaire REAL NOT NULL,
    FOREIGN KEY (id_commande) REFERENCES commandes (id),
    FOREIGN KEY (id_produit) REFERENCES panier (id)
  )
''');
  }
}