import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';

class JournalVentesScreen extends StatefulWidget {
  final String? clientUnique; // Si non nul, filtre les données pour ce client unique

  const JournalVentesScreen({super.key, this.clientUnique});

  @override
  State<JournalVentesScreen> createState() => _JournalVentesScreenState();
}

class _JournalVentesScreenState extends State<JournalVentesScreen> {
  final ProductController _productController = ProductController();
  late Future<List<Map<String, dynamic>>> _futureVentes;

  @override
  void initState() {
    super.initState();
    _rafraichirJournal();
  }

  void _rafraichirJournal() {
    setState(() {
      if (widget.clientUnique != null) {
        _futureVentes = _productController.recupererAchatsClient(widget.clientUnique!);
      } else {
        _futureVentes = _productController.recupererJournalVentes();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool estUnClient = widget.clientUnique != null;

    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureVentes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }

          final ventes = snapshot.data ?? [];

          // Calcul en temps réel de la somme (Chiffre d'affaires global ou Dépenses personnelles)
          double totalFinancier = 0.0;
          for (var v in ventes) {
            double prixUnitaire = (v['prix_unitaire'] as num?)?.toDouble() ?? 0.0;
            int qte = v['quantite_vendue'] as int? ?? 0;
            totalFinancier += (prixUnitaire * qte);
          }

          return RefreshIndicator(
            onRefresh: () async => _rafraichirJournal(),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // A. BANDEAU DE SYNTHÈSE (Vert turquoise pour client, Bleu pour vendeur/admin)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: estUnClient 
                          ? [Colors.teal.shade800, Colors.teal.shade500]
                          : [Colors.blue.shade900, Colors.blue.shade700],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (estUnClient ? Colors.teal.shade900 : Colors.blue.shade900).withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estUnClient ? "TOTAL DE MES DÉPENSES" : "CHIFFRE D'AFFAIRES GLOBAL",
                        style: TextStyle(
                          color: estUnClient ? Colors.teal.shade100 : Colors.blue.shade100,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${totalFinancier.toStringAsFixed(2)} DH",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            estUnClient ? Icons.shopping_bag_outlined : Icons.receipt_long, 
                            color: Colors.white70, 
                            size: 16
                          ),
                          const SizedBox(width: 6),
                          // CORRECTION CRITIQUE : Ajout des accolades {} autour de ventes.length pour éviter l'affichage de la liste SQL brute
                          Expanded(
                            child: Text(
                              estUnClient 
                                  ? "${ventes.length} achats effectués au total" 
                                  : "${ventes.length} transactions enregistrées",
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // B. TITRE DE LA SECTION
                Text(
                  estUnClient ? 'Mon Historique d\'Achats' : 'Journal des Transactions',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),

                // C. LISTE DES CARTES DE TRANSACTIONS
                ventes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            estUnClient 
                                ? 'Vous n\'avez pas encore effectué d\'achats.' 
                                : 'Aucune vente enregistrée pour le moment.',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: ventes.length,
                        itemBuilder: (context, index) {
                          final v = ventes[index];
                          double pu = (v['prix_unitaire'] as num?)?.toDouble() ?? 0.0;
                          int qte = v['quantite_vendue'] as int? ?? 0;
                          double totalLigne = pu * qte;

                          String dateBrute = v['date_vente'] ?? '';
                          String dateAffichee = dateBrute.length > 16 ? dateBrute.substring(5, 16) : dateBrute;

                          return Card(
                            elevation: 0,
                            color: Colors.grey.shade50,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: estUnClient ? Colors.teal.shade50 : Colors.green.shade50,
                                  child: Icon(
                                    estUnClient ? Icons.local_mall_outlined : Icons.arrow_upward, 
                                    color: estUnClient ? Colors.teal.shade700 : Colors.green.shade700
                                  ),
                                ),
                                title: Text(
                                  v['nom_produit'] ?? 'Produit',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    if (!estUnClient)
                                      RichText(
                                        text: TextSpan(
                                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                                          children: [
                                            const TextSpan(text: 'Acheteur : '),
                                            TextSpan(
                                              text: v['nom_acheteur'] ?? 'Inconnu',
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Text(
                                      'Quantité : $qte × ${pu.toStringAsFixed(2)} DH',
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                    ),
                                    Text(
                                      'Le $dateAffichee',
                                      style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                                    ),
                                  ],
                                ),
                                trailing: Text(
                                  estUnClient 
                                      ? "${totalLigne.toStringAsFixed(2)} DH"
                                      : "+${totalLigne.toStringAsFixed(2)} DH",
                                  style: TextStyle(
                                    color: estUnClient ? Colors.black87 : Colors.blue.shade800,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}