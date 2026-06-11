import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final ProductController _productController = ProductController();
  
  late Future<Map<String, dynamic>> _futureStats;
  late Future<List<ProductModel>> _futureProduits;

  @override
  void initState() {
    super.initState();
    _chargerToutesLesDonnees();
  }

  void _chargerToutesLesDonnees() {
    setState(() {
      _futureStats = _productController.recupererStatsGlobales();
      _futureProduits = _productController.recupererProduits();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _chargerToutesLesDonnees(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TITRE 1 : INDICATEURS
              const Text(
                'Indicateurs Clés',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),

              // GRID DES COMPOSANTS CARDS STATS (Écran 1)
              FutureBuilder<Map<String, dynamic>>(
                future: _futureStats,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final stats = snapshot.data ?? {
                    'revenuTotal': 0.0,
                    'totalTransactions': 0,
                    'totalProduits': 0,
                    'alertesStock': 0,
                  };

                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStatCard(
                        icon: Icons.monetization_on,
                        iconColor: Colors.green,
                        title: "${stats['revenuTotal'].toStringAsFixed(2)} DH",
                        subtitle: "Revenu Total",
                      ),
                      _buildStatCard(
                        icon: Icons.shopping_cart,
                        iconColor: Colors.orange,
                        title: "${stats['totalTransactions']}",
                        subtitle: "Transactions",
                      ),
                      _buildStatCard(
                        icon: Icons.inventory_2,
                        iconColor: Colors.blue,
                        title: "${stats['totalProduits']}",
                        subtitle: "Produits",
                      ),
                      _buildStatCard(
                        icon: Icons.warning_amber_rounded,
                        iconColor: Colors.red,
                        title: "${stats['alertesStock']}",
                        subtitle: "Alerte Stock",
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),

              // TITRE 2 : ALERTES STOCK BAS
              const Text(
                'Alertes de Stock Bas (< 5)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),

              // ZONE DES ALERTES DE STOCK DYNAMIQUE (Écran 1)
              FutureBuilder<List<ProductModel>>(
                future: _futureProduits,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container();
                  }

                  // Filtrage : On ne garde dans cette vue que les produits en situation critique (< 5)
                  final tousLesProduits = snapshot.data ?? [];
                  final produitsAlerte = tousLesProduits.where((p) => p.quantite < 5).toList();

                  if (produitsAlerte.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.green.shade700),
                          const SizedBox(width: 12),
                          // CORRECTION : Expanded force le texte à prendre l'espace restant et à revenir à la ligne proprement
                          Expanded(
                            child: Text(
                              'Tous les stocks sont au vert ! Aucun produit bas.',
                              style: TextStyle(
                                fontWeight: FontWeight.w500, 
                                color: Colors.green.shade700, // Légèrement plus foncé pour une meilleure lisibilité
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: produitsAlerte.length,
                    itemBuilder: (context, index) {
                      final produit = produitsAlerte[index];

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_rounded, color: Colors.orange.shade800, size: 24),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    produit.nom,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    produit.quantite == 0 ? 'Rupture complète' : 'Seuil de sécurité critique',
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade200.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${produit.quantite} restants",
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget interne réutilisable pour dessiner les boîtes d'indicateurs
  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.1),
            radius: 18,
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          )
        ],
      ),
    );
  }
}