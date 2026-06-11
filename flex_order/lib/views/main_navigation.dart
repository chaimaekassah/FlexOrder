import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'journal_ventes_screen.dart';
import 'stats_screen.dart';
import 'connexion_screen.dart';

class MainNavigation extends StatefulWidget {
  final Map<String, dynamic> utilisateurConnecte;

  const MainNavigation({super.key, required this.utilisateurConnecte});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  late String _role;
  late String _nomUtilisateur;

  @override
  void initState() {
    super.initState();
    _role = widget.utilisateurConnecte['role'] ?? 'client';
    _nomUtilisateur = widget.utilisateurConnecte['nom'] ?? 'Utilisateur';
  }

  List<Widget> _obtenirEcrans() {
    if (_role == 'admin') {
      return [
        DashboardScreen(utilisateurConnecte: widget.utilisateurConnecte),
        const JournalVentesScreen(),
        const StatsScreen()
      ];
    } else if (_role == 'vendeur') {
      return [
        DashboardScreen(utilisateurConnecte: widget.utilisateurConnecte),
        const JournalVentesScreen()
      ];
    } else {
      return [
        DashboardScreen(utilisateurConnecte: widget.utilisateurConnecte),
        JournalVentesScreen(clientUnique: _nomUtilisateur), 
      ];
    }
  }

  List<BottomNavigationBarItem> _obtenirItems() {
    return [
      const BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Catalogue'),
      if (_role == 'admin' || _role == 'vendeur')
        const BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Ventes'),
      if (_role == 'client')
        const BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Mes Achats'),
      if (_role == 'admin')
        const BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ecrans = _obtenirEcrans();
    final itemsNav = _obtenirItems();

    return Scaffold(
      appBar: AppBar(
        title: Text('FlexOrder — $_nomUtilisateur ($_role)'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Se déconnecter',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const ConnexionScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
      body: ecrans[_currentIndex],
      bottomNavigationBar: itemsNav.length > 1
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              selectedItemColor: Colors.blue.shade900,
              unselectedItemColor: Colors.grey.shade400,
              type: BottomNavigationBarType.fixed,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: itemsNav,
            )
          : null,
    );
  }
}