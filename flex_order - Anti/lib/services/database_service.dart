import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  // Instance unique (Singleton) pour éviter d'ouvrir plusieurs bases en même temps
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  // Fonction pour récupérer la base de données active
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flex_order.db');
    return _database!;
  }

  // Initialisation et création du fichier .db sur le téléphone
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Création des tables SQL (Validation directe du stockage local exigé !)
  Future _createDB(Database db, int version) async {
    // 1. Table Utilisateurs (pour l'authentification et session)
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'Acheteur'
      )
    ''');

    // 2. Table Panier (pour le CRUD des produits sélectionnés)
    await db.execute('''
      CREATE TABLE panier (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom_produit TEXT NOT NULL,
        prix REAL NOT NULL,
        quantite INTEGER NOT NULL,
        image_url TEXT NOT NULL
      )
    ''');

    // 3. Table Ventes (pour le suivi historique des ventes nominatives)
    await db.execute('''
      CREATE TABLE ventes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        acheteur_id INTEGER NOT NULL,
        produit_id INTEGER NOT NULL,
        nom_produit TEXT NOT NULL,
        quantite INTEGER NOT NULL,
        prix_unitaire REAL NOT NULL,
        date_transaction TEXT NOT NULL,
        FOREIGN KEY (acheteur_id) REFERENCES utilisateurs (id)
      )
    ''');
  }

  // Gestion des mises à niveau (Upgrade) de la base locale
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Ajout de la colonne rôle sur la table utilisateurs existante
      await db.execute("ALTER TABLE utilisateurs ADD COLUMN role TEXT NOT NULL DEFAULT 'Acheteur'");

      // Création de la table des ventes relationnelle
      await db.execute('''
        CREATE TABLE ventes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          acheteur_id INTEGER NOT NULL,
          produit_id INTEGER NOT NULL,
          nom_produit TEXT NOT NULL,
          quantite INTEGER NOT NULL,
          prix_unitaire REAL NOT NULL,
          date_transaction TEXT NOT NULL,
          FOREIGN KEY (acheteur_id) REFERENCES utilisateurs (id)
        )
      ''');
    }
  }

  // Fermer la base de données proprement quand l'application s'arrête
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}