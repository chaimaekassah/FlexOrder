import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/vente_model.dart';
import 'ajout_produit_screen.dart';
import 'connexion_screen.dart';

class DashboardScreen extends StatefulWidget {
  final UserModel user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ProductController _productController = ProductController();
  final AuthController _authController = AuthController();
  
  late Future<List<ProductModel>> _futureProduits;
  late Future<List<VenteModel>> _futureVentes;
  List<UserModel> _acheteurs = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _rafraichirDonnees();
    if (widget.user.role != 'Acheteur') {
      _chargerAcheteurs();
    }
  }

  void _chargerAcheteurs() async {
    final list = await _authController.recupererAcheteurs();
    if (mounted) {
      setState(() {
        _acheteurs = list;
      });
    }
  }

  void _rafraichirDonnees() {
    setState(() {
      _futureProduits = _productController.recupererProduits();
      int uId = int.tryParse(widget.user.id) ?? 0;
      if (widget.user.role == 'Acheteur') {
        _futureVentes = _productController.recupererVentesPourAcheteur(uId);
      } else {
        _futureVentes = _productController.recupererVentes();
      }
    });
    // Si Vendeur/Admin, on met aussi à jour la liste des acheteurs au cas où un nouveau s'est inscrit
    if (widget.user.role != 'Acheteur') {
      _chargerAcheteurs();
    }
  }

  // MODIFICATION COMPOSANT : Boîte de dialogue pop-up pour enregistrer un achat ou une vente nominative
  void _afficherDialogueVente(ProductModel produit) {
    final TextEditingController quantiteCtrl = TextEditingController(text: "1");
    final formKeyDialogue = GlobalKey<FormState>();
    UserModel? selectedAcheteur;

    final bool estAcheteur = widget.user.role == 'Acheteur';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.shopping_basket_rounded, color: Colors.blue.shade900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      estAcheteur ? 'Acheter le produit' : 'Enregistrer une vente',
                      style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Form(
                key: formKeyDialogue,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produit.nom,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Prix unitaire : ${produit.prix.toStringAsFixed(2)} DH',
                      style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'En Stock : ${produit.quantite} unités',
                      style: TextStyle(
                        color: produit.quantite > 0 ? Colors.green.shade700 : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Divider(height: 24),
                    
                    // Si Vendeur/Admin, on choisit quel Acheteur a fait l'achat
                    if (!estAcheteur) ...[
                      const Text(
                        'Client (Acheteur) *',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _acheteurs.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.amber.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: Colors.amber),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Aucun compte Acheteur trouvé. Veuillez créer un compte Acheteur d\'abord.',
                                      style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : DropdownButtonFormField<UserModel>(
                              initialValue: selectedAcheteur,
                              hint: const Text('Sélectionner le client'),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.person_outline),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              items: _acheteurs.map((u) {
                                return DropdownMenuItem<UserModel>(
                                  value: u,
                                  child: Text(u.nom),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setDialogState(() {
                                  selectedAcheteur = val;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Veuillez choisir un client';
                                }
                                return null;
                              },
                            ),
                      const SizedBox(height: 16),
                    ],

                    const Text(
                      'Quantité à acheter',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: quantiteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.sell_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer une quantité';
                        }
                        final q = int.tryParse(value);
                        if (q == null || q <= 0) {
                          return 'Veuillez entrer un nombre entier valide';
                        }
                        if (q > produit.quantite) {
                          return 'Stock insuffisant !';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: (!estAcheteur && _acheteurs.isEmpty)
                      ? null // Désactiver la validation si aucun acheteur n'est inscrit
                      : () async {
                          if (formKeyDialogue.currentState!.validate()) {
                            int qte = int.parse(quantiteCtrl.text.trim());
                            
                            // Déterminer l'ID de l'acheteur
                            int targetAcheteurId = estAcheteur
                                ? (int.tryParse(widget.user.id) ?? 0)
                                : (int.tryParse(selectedAcheteur!.id) ?? 0);

                            bool succes = await _productController.vendreProduit(
                              produit,
                              qte,
                              targetAcheteurId,
                            );
                            
                            if (succes) {
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(estAcheteur
                                        ? 'Achat réussi : $qte x ${produit.nom} !'
                                        : 'Vente enregistrée : $qte x ${produit.nom} !'),
                                    backgroundColor: Colors.green.shade700,
                                  ),
                                );
                              }
                              _rafraichirDonnees();
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Une erreur est survenue lors de la transaction.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                  child: Text(estAcheteur ? 'Confirmer l\'achat' : 'Confirmer la vente'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Boîte de dialogue pour confirmer la suppression (Admin CRUD)
  void _confirmerSuppression(ProductModel produit) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le produit ?'),
          content: Text('Voulez-vous vraiment supprimer "${produit.nom}" du catalogue de manière permanente ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (produit.id != null) {
                  await _productController.supprimerProduit(produit.id!);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Produit "${produit.nom}" supprimé.')),
                    );
                  }
                  _rafraichirDonnees();
                }
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  // TAB 1 : Catalogue des produits
  Widget _buildCatalogueTab() {
    return FutureBuilder<List<ProductModel>>(
      future: _futureProduits,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }

        final produits = snapshot.data ?? [];
        if (produits.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'Aucun produit dans le catalogue',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        final bool estAdmin = widget.user.role == 'Admin';

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: produits.length,
          itemBuilder: (context, index) {
            final produit = produits[index];
            final bool enRupture = produit.quantite <= 0;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    produit.imageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.blue.shade100,
                      width: 50,
                      height: 50,
                      child: Icon(Icons.fastfood, color: Colors.blue.shade800),
                    ),
                  ),
                ),
                title: Text(
                  produit.nom,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${produit.prix.toStringAsFixed(2)} DH',
                      style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      enRupture ? 'Rupture de stock !' : 'En Stock : ${produit.quantite} unités',
                      style: TextStyle(
                        color: enRupture ? Colors.red.shade700 : Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.shopping_cart_checkout_rounded,
                        color: enRupture ? Colors.grey : Colors.orange.shade800,
                      ),
                      tooltip: widget.user.role == 'Acheteur' ? 'Acheter' : 'Enregistrer une vente',
                      onPressed: enRupture
                          ? null
                          : () {
                              _afficherDialogueVente(produit);
                            },
                    ),
                    if (estAdmin)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Supprimer',
                        onPressed: () {
                          _confirmerSuppression(produit);
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // TAB 2 (Acheteur) : Mes Achats
  Widget _buildMesAchatsTab() {
    return FutureBuilder<List<VenteModel>>(
      future: _futureVentes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        final ventes = snapshot.data ?? [];
        if (ventes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  "Vous n'avez effectué aucun achat.",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: ventes.length,
          itemBuilder: (context, index) {
            final vente = ventes[index];
            String dateFormatted = '';
            try {
              if (vente.dateTransaction.length >= 16) {
                dateFormatted = '${vente.dateTransaction.substring(8, 10)}/${vente.dateTransaction.substring(5, 7)} à ${vente.dateTransaction.substring(11, 16)}';
              } else {
                dateFormatted = vente.dateTransaction;
              }
            } catch (_) {
              dateFormatted = vente.dateTransaction;
            }

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade50,
                  child: Icon(Icons.shopping_bag_outlined, color: Colors.blue.shade900),
                ),
                title: Text(
                  vente.nomProduit,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Acheté le $dateFormatted\nQuantité : ${vente.quantite} × ${vente.prixUnitaire.toStringAsFixed(2)} DH',
                  style: const TextStyle(height: 1.3),
                ),
                trailing: Text(
                  '${vente.total.toStringAsFixed(2)} DH',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green.shade800,
                  ),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  // TAB 2 (Vendeur/Admin) : Historique Global des Ventes avec CA
  Widget _buildHistoriqueTab() {
    return FutureBuilder<List<VenteModel>>(
      future: _futureVentes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        final ventes = snapshot.data ?? [];
        
        // Calcul du Chiffre d'Affaires Global
        double totalRevenue = 0.0;
        for (var v in ventes) {
          totalRevenue += v.total;
        }

        return Column(
          children: [
            // KPI Card : Chiffre d'affaires
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade900, Colors.indigo.shade800],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade900.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CHIFFRE D'AFFAIRES GLOBAL",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${totalRevenue.toStringAsFixed(2)} DH',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, color: Colors.white70, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '${ventes.length} transactions enregistrées',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Journal des Transactions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ventes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Aucune transaction enregistrée',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: ventes.length,
                      itemBuilder: (context, index) {
                        final vente = ventes[index];
                        String dateFormatted = '';
                        try {
                          if (vente.dateTransaction.length >= 16) {
                            dateFormatted = '${vente.dateTransaction.substring(8, 10)}/${vente.dateTransaction.substring(5, 7)} à ${vente.dateTransaction.substring(11, 16)}';
                          } else {
                            dateFormatted = vente.dateTransaction;
                          }
                        } catch (_) {
                          dateFormatted = vente.dateTransaction;
                        }

                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green.shade50,
                              child: Icon(Icons.arrow_upward_rounded, color: Colors.green.shade700),
                            ),
                            title: Text(
                              vente.nomProduit,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: RichText(
                              text: TextSpan(
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4),
                                children: [
                                  const TextSpan(text: 'Acheteur : '),
                                  TextSpan(
                                    text: vente.acheteurNom.isNotEmpty ? vente.acheteurNom : 'ID #${vente.acheteurId}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  TextSpan(text: '\nQuantité : ${vente.quantite} × ${vente.prixUnitaire.toStringAsFixed(2)} DH\nLe $dateFormatted'),
                                ],
                              ),
                            ),
                            trailing: Text(
                              '+${vente.total.toStringAsFixed(2)} DH',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  // TAB 3 (Admin) : Statistiques Panel
  Widget _buildStatistiquesTab() {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        _productController.recupererProduits(),
        _productController.recupererVentes(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }

        final List<ProductModel> produits = snapshot.data?[0] as List<ProductModel>;
        final List<VenteModel> ventes = snapshot.data?[1] as List<VenteModel>;

        // Calculs
        double totalRevenue = ventes.fold(0.0, (sum, v) => sum + v.total);
        int totalStockAlerts = produits.where((p) => p.quantite < 5).length;
        final listLowStock = produits.where((p) => p.quantite < 5).toList();

        return Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Indicateurs Clés',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.3,
                children: [
                  _buildKpiCard(
                    "Revenu Total",
                    "${totalRevenue.toStringAsFixed(2)} DH",
                    Icons.monetization_on,
                    Colors.green,
                  ),
                  _buildKpiCard(
                    "Transactions",
                    "${ventes.length}",
                    Icons.shopping_cart,
                    Colors.orange,
                  ),
                  _buildKpiCard(
                    "Produits",
                    "${produits.length}",
                    Icons.inventory_2,
                    Colors.blue,
                  ),
                  _buildKpiCard(
                    "Alerte Stock",
                    "$totalStockAlerts",
                    Icons.warning_rounded,
                    Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Alertes de Stock Bas (< 5)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),

              Expanded(
                child: listLowStock.isEmpty
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green.shade700),
                              const SizedBox(width: 8),
                              Text(
                                'Tous les stocks sont à niveau !',
                                style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: listLowStock.length,
                        itemBuilder: (context, index) {
                          final prod = listLowStock[index];
                          final bool enRupture = prod.quantite == 0;

                          return Card(
                            color: enRupture ? Colors.red.shade50 : Colors.orange.shade50,
                            elevation: 0,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: enRupture ? Colors.red.shade200 : Colors.orange.shade200,
                              ),
                            ),
                            child: ListTile(
                              leading: Icon(
                                enRupture ? Icons.error_outline : Icons.warning_amber_rounded,
                                color: enRupture ? Colors.red.shade900 : Colors.orange.shade900,
                              ),
                              title: Text(
                                prod.nom,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: enRupture ? Colors.red.shade200 : Colors.orange.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  enRupture ? 'Rupture' : '${prod.quantite} restants',
                                  style: TextStyle(
                                    color: enRupture ? Colors.red.shade900 : Colors.orange.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _getScreens() {
    final role = widget.user.role;
    if (role == 'Acheteur') {
      return [
        _buildCatalogueTab(),
        _buildMesAchatsTab(),
      ];
    } else if (role == 'Vendeur') {
      return [
        _buildCatalogueTab(),
        _buildHistoriqueTab(),
      ];
    } else { // Admin
      return [
        _buildCatalogueTab(),
        _buildHistoriqueTab(),
        _buildStatistiquesTab(),
      ];
    }
  }

  List<BottomNavigationBarItem> _getNavigationItems() {
    final role = widget.user.role;
    if (role == 'Acheteur') {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront_outlined),
          activeIcon: Icon(Icons.storefront),
          label: 'Catalogue',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: 'Mes Achats',
        ),
      ];
    } else if (role == 'Vendeur') {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront_outlined),
          activeIcon: Icon(Icons.storefront),
          label: 'Catalogue',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Ventes',
        ),
      ];
    } else { // Admin
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront_outlined),
          activeIcon: Icon(Icons.storefront),
          label: 'Catalogue',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Ventes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart_rounded),
          label: 'Stats',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = _getScreens();
    return Scaffold(
      appBar: AppBar(
        title: Text('FlexOrder — ${widget.user.nom}'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _rafraichirDonnees,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ConnexionScreen()),
              );
            },
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue.shade900,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: _getNavigationItems(),
      ),
      floatingActionButton: (widget.user.role == 'Acheteur' || _currentIndex != 0)
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.blue.shade900,
              foregroundColor: Colors.white,
              onPressed: () async {
                final resultatMiseAJour = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AjoutProduitScreen(),
                  ),
                );

                if (resultatMiseAJour == true) {
                  _rafraichirDonnees();
                }
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}