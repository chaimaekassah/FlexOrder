# FlexOrder — Système de Gestion Commerciale Connecté

FlexOrder est une application mobile moderne de commerce et de gestion des stocks développée avec **Flutter** et **SQLite** (`sqflite`). L'application utilise une architecture stricte **MVC (Modèle-Vue-Contrôleur)** pour séparer la logique métier, la persistance des données et l'interface utilisateur graphique.

---

## 📱 Fonctionnalités de l'Application Réelle

### 1. Authentification & Gestion des Rôles (RBAC)
* **Inscription & Connexion Sécurisées :** Persistance des données utilisateurs en base de données locale, opérationnelle hors-ligne.
* **Contrôle d'Accès basé sur les Rôles :**
    * **Acheteur (Client) :** Navigue sur le catalogue, recherche des articles, configure son panier et valide ses achats réels.
    * **Vendeur (Commerçant) :** Gère son catalogue personnel, ajuste ses prix, suit ses niveaux de stock et enregistre des ventes physiques.
    * **Administrateur (Gérant) :** Modère les utilisateurs, accède aux statistiques globales du commerce et gère le dictionnaire des catégories.

### 2. Gestion du Catalogue Produits (CRUD)
* **Création (Create) :** Formulaire d'ajout de produit avec validation en temps réel (nom obligatoire, prix strictement supérieur à 0, quantité initiale positive, URL de l'image).
* **Lecture (Read) :** Affichage asynchrone des produits via `FutureBuilder` sous forme de grille ou de liste responsive avec gestion native des images réseau manquantes.
* **Mise à jour (Update) :** Modification des fiches produits et ajustement dynamique des stocks lors des ventes.
* **Suppression (Delete) :** Retrait d'un article du catalogue avec vérification des contraintes d'intégrité.

### 3. Cycle de Vente Réelle & Traçabilité
* **Boîte de Dialogue Interactive :** Lors du clic sur l'achat, un pop-up sécurisé demande la quantité exacte souhaitée.
* **Vérification des Stocks :** Blocage automatique de la transaction si la quantité demandée excède le stock disponible, avec affichage visuel des ruptures de stock.
* **Table des Transactions :** Chaque vente génère une ligne historique liant explicitement l'identifiant de l'acheteur, l'identifiant du produit, la quantité vendue et l'horodatage de la commande.

---

## 🏗️ Architecture du Projet (Design Pattern MVC)

Le code est structuré de manière modulaire pour garantir sa maintenabilité et sa conformité aux standards de l'ingénierie logicielle :

```text
lib/
├── models/          # Représentation des données (ProductModel, UserModel)
├── controllers/     # Logique métier et requêtes SQL (ProductController, AuthController)
├── services/        # Initialisation BDD et Singleton (DatabaseService)
└── views/           # Interface utilisateur graphique (Screens, Popups, Widgets)