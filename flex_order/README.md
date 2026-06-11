# 📱 FlexOrder — Application de Gestion de Stock & E-Commerce

FlexOrder est une application mobile cross-platform développée avec **Flutter** et **Dart**. Elle implémente un système complet de gestion de catalogue, de suivi des transactions et d'analyses statistiques en temps réel, s'appuyant sur une base de données locale **SQLite** (`sqflite`).

L'application intègre une architecture **MVC (Modèle-Vue-Contrôleur)** rigoureuse et un système de **cloisonnement des rôles (RBAC)** pour offrir une expérience sur mesure selon le profil de l'utilisateur connecté.

---

## 🎯 Fonctionnalités Principales par Rôle

L'application adapte dynamiquement ses menus, ses fonctionnalités et son interface graphique (`AppBar` et `BottomNavigationBar`) selon trois profils métiers distincts :

### 👤 Profil : Client (Acheteur)
* **Recherche en temps réel :** Filtrage instantané des articles du catalogue via une barre de recherche prédictive.
* **Processus d'Achat Réel (Workflow métier) :** * Ajout d'articles au **Panier Virtuel** en mémoire locale (vérification des stocks en direct).
  * Consultation de la facture globale avec possibilité d'ajuster les quantités.
  * Validation de la commande groupée : écriture automatique des transactions et mise à jour des stocks.
* **Espace "Mes Achats" :** Historique personnel des commandes passées et calcul automatisé du cumul des dépenses.

### 🏪 Profil : Vendeur (Commerçant)
* **CRUD Complet du Catalogue :** Création, lecture, modification et suppression définitive des articles du stock.
* **Enregistrement de Vente Directe :** Interface dédiée pour enregistrer des ventes physiques directement en magasin en sélectionnant un acheteur dans la base de données.
* **Journal des Ventes :** Accès global à l'historique complet des transactions du commerce.

### 👑 Profil : Administrateur (Gestionnaire)
* **Contrôle Total (Super-User) :** Accès complet aux fonctionnalités du catalogue et au journal de toutes les ventes.
* **Tableau de Bord Statistique (Stats) :** * Grille d'indicateurs clés : Revenu Total, Nombre total de transactions, Volume de produits.
  * **Alertes de Stock Bas :** Système de détection automatique affichant un bandeau orange critique pour tout produit dont la quantité est strictement inférieure à 5 unités.

---

## 🏗️ Architecture du Projet (MVC)

Le projet est structuré selon le design pattern **Modèle-Vue-Contrôleur** pour séparer proprement la logique métier de l'interface graphique :

```text
lib/
│
├── models/               # Représentation et conversion des données (JSON <-> Dart)
│   ├── product_model.dart
│   └── user_model.dart
│
├── controllers/          # Logique métier et requêtes SQL relationnelles
│   ├── auth_controller.dart
│   └── product_controller.dart
│
├── services/             # Configuration et initialisation de la base de données
│   └── database_service.dart
│
└── views/                # Interface utilisateur (UI / Composants Material 3)
    ├── connexion_screen.dart
    ├── inscription_screen.dart
    ├── main_navigation.dart
    ├── dashboard_screen.dart
    ├── journal_ventes_screen.dart
    └── stats_screen.dart