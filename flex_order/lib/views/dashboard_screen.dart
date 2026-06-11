import 'package:flutter/material.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';
import 'ajout_produit_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> utilisateurConnecte;

  const DashboardScreen({super.key, required this.utilisateurConnecte});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ProductController _productController = ProductController();
  late Future<List<ProductModel>> _futureProduits;
  late String _roleActuel;
  late String _nomUser;
  late int _idUser;

  String _rechercheQuery = "";
  // Panier virtuel persistant par ID pour le rôle client
  final Map<int, int> _panierVirtuel = {}; 

  @override
  void initState() {
    super.initState();
    _roleActuel = widget.utilisateurConnecte['role'] ?? 'client';
    _nomUser = widget.utilisateurConnecte['nom'] ?? 'Client';
    final idRaw = widget.utilisateurConnecte['id'];
    _idUser = idRaw is int ? idRaw : int.tryParse(idRaw?.toString() ?? '0') ?? 0;
    _rafraichirProduits();
  }

  void _rafraichirProduits() {
    setState(() {
      _futureProduits = _productController.recupererProduits();
    });
  }

  // ==================== LOGIQUE CLIENT ====================

  void _ajouterAuPanierLocal(ProductModel produit) {
    if (produit.id == null || produit.quantite <= 0) return;

    setState(() {
      int qteActuelle = _panierVirtuel[produit.id!] ?? 0;
      if (qteActuelle < produit.quantite) {
        _panierVirtuel[produit.id!] = qteActuelle + 1;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${produit.nom} ajouté au panier !')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Limite des stocks disponibles atteinte')),
        );
      }
    });
  }

  void _ouvrirDialoguePanier(List<ProductModel> tousLesProduits) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setPopupState) {
            double totalFacture = 0.0;
            List<Widget> lignesWidgets = [];

            _panierVirtuel.forEach((id, qte) {
              final prod = tousLesProduits.firstWhere(
                (p) => p.id == id, 
                orElse: () => ProductModel(nom: "Inconnu", prix: 0, imageUrl: "", quantite: 0)
              );
              totalFacture += (prod.prix * qte);
              lignesWidgets.add(
                ListTile(
                  title: Text(prod.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('$qte x ${prod.prix.toStringAsFixed(2)} DH'),
                  trailing: Text('${(prod.prix * qte).toStringAsFixed(2)} DH', style: const TextStyle(fontWeight: FontWeight.bold)),
                  leading: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                    onPressed: () {
                      setPopupState(() {
                        setState(() {
                          if (qte > 1) {
                            _panierVirtuel[id] = qte - 1;
                          } else {
                            _panierVirtuel.remove(id);
                          }
                        });
                      });
                    },
                  ),
                ),
              );
            });

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(Icons.shopping_cart, color: Colors.blue.shade900),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Mon Panier d\'Achat', 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: _panierVirtuel.isEmpty
                  ? const Text('Votre panier est vide.', textAlign: TextAlign.center)
                  : SizedBox(
                      width: double.maxFinite,
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          ...lignesWidgets,
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TOTAL FACTURE :', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text('${totalFacture.toStringAsFixed(2)} DH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade900)),
                            ],
                          )
                        ],
                      ),
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Continuer mes achats', style: TextStyle(color: Colors.grey)),
                ),
                if (_panierVirtuel.isNotEmpty)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade900, foregroundColor: Colors.white),
                    onPressed: () async {
                      bool lAchatEstValide = true;
                      for (var entry in _panierVirtuel.entries) {
                        final prod = tousLesProduits.firstWhere((p) => p.id == entry.key);
                        bool ok = await _productController.enregistrerVente(
                          produit: prod,
                          quantiteAchetee: entry.value,
                          nomAcheteur: _nomUser,
                        );
                        if (!ok) lAchatEstValide = false;
                      }

                      if (lAchatEstValide) {
                        setState(() {
                          _panierVirtuel.clear();
                        });
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('🛒 Commande validée en base SQLite !')),
                          );
                        }
                        _rafraichirProduits();
                      }
                    },
                    child: const Text('Confirmer & Payer'),
                  )
              ],
            );
          },
        );
      },
    );
  }

  // ==================== LOGIQUE VENDEUR / ADMIN ====================

  void _afficherDialogueVenteDirecte(ProductModel produit) async {
    final TextEditingController quantiteCtrl = TextEditingController(text: "1");
    final formKeyDialogue = GlobalKey<FormState>();
    List<Map<String, dynamic>> listeClients = await _productController.recupererAcheteurs();
    String? nomAcheteurSelectionne = listeClients.isNotEmpty ? listeClients.first['nom'] : null;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setPopupState) {
            return AlertDialog(
              title: const Text('Enregistrer une vente directe', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Form(
                key: formKeyDialogue,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(produit.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('En Stock : ${produit.quantite} unités'),
                    const Divider(),
                    const Text('Sélectionner le client :'),
                    DropdownButton<String>(
                      value: nomAcheteurSelectionne,
                      isExpanded: true,
                      items: listeClients.map((c) => DropdownMenuItem(value: c['nom'].toString(), child: Text(c['nom'].toString()))).toList(),
                      onChanged: (val) => setPopupState(() => nomAcheteurSelectionne = val),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: quantiteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantité vendue', border: OutlineInputBorder()),
                      validator: (v) => (v == null || int.tryParse(v) == null || int.parse(v) > produit.quantite) ? 'Quantité invalide' : null,
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
                ElevatedButton(
                  onPressed: nomAcheteurSelectionne == null ? null : () async {
                    if (formKeyDialogue.currentState!.validate()) {
                      bool ok = await _productController.enregistrerVente(
                        produit: produit,
                        quantiteAchetee: int.parse(quantiteCtrl.text),
                        nomAcheteur: nomAcheteurSelectionne!,
                      );
                      if (ok) {
                        if (context.mounted) Navigator.pop(context);
                        _rafraichirProduits();
                      }
                    }
                  },
                  child: const Text('Confirmer'),
                )
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool estClient = _roleActuel == 'client';
    int totalArticlesPanier = _panierVirtuel.values.fold(0, (sum, qte) => sum + qte);

    return FutureBuilder<List<ProductModel>>(
      future: _futureProduits,
      builder: (context, snapshot) {
        final tousProduits = snapshot.data ?? [];
        final filtres = tousProduits.where((p) => p.nom.toLowerCase().contains(_rechercheQuery.toLowerCase())).toList();

        return Scaffold(
          // CORRECTION DOUBLE EN-TÊTE & CLOISONNEMENT : Seul le client possède l'AppBar avec l'icône Panier
          appBar: estClient 
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                automaticallyImplyLeading: false, 
                title: const Text("Sélectionnez vos articles", style: TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w500)),
                actions: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.shopping_cart_outlined, color: Colors.blue.shade900, size: 26),
                        onPressed: () => _ouvrirDialoguePanier(tousProduits), 
                      ),
                      if (totalArticlesPanier > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Text('$totalArticlesPanier', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                          ),
                        )
                    ],
                  ),
                  IconButton(icon: Icon(Icons.refresh, color: Colors.blue.shade900), onPressed: _rafraichirProduits),
                  const SizedBox(width: 12),
                ],
              )
            : null, // Masqué pour le Vendeur et l'Admin
          body: Column(
            children: [
              // 1. LA BARRE DE RECHERCHE DYNAMIQUE (Universelle)
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  onChanged: (val) => setState(() => _rechercheQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un produit...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),

              // 2. RENDU DU CATALOGUE CELLULAIRE
              Expanded(
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : filtres.isEmpty
                        ? const Center(child: Text('Aucun article disponible.'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: filtres.length,
                            itemBuilder: (context, index) {
                              final produit = filtres[index];
                              final bool enRupture = produit.quantite <= 0;

                              return Card(
                                elevation: 1,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.blue.shade50,
                                    child: Icon(Icons.phone_android, color: Colors.blue.shade900),
                                  ),
                                  title: Text(produit.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('${produit.prix.toStringAsFixed(2)} DH\n${enRupture ? 'Rupture de stock !' : 'En stock : ${produit.quantite} u'}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // ACTION 1 : AJOUT PANIER (Réservé au Client unique)
                                      if (estClient)
                                        IconButton(
                                          icon: Icon(
                                            Icons.add_shopping_cart_rounded,
                                            color: enRupture ? Colors.grey : Colors.orange.shade800,
                                          ),
                                          onPressed: enRupture ? null : () => _ajouterAuPanierLocal(produit),
                                        ),

                                      // ACTION 2 & 3 : LE CRUD COMPLET (Réservé au Vendeur / Admin)
                                      if (!estClient) ...[
                                        IconButton(
                                          icon: const Icon(Icons.edit_note_rounded, color: Colors.blue),
                                          tooltip: 'Modifier / Vente directe',
                                          onPressed: () => _afficherDialogueVenteDirecte(produit),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          tooltip: 'Supprimer du catalogue',
                                          onPressed: () async {
                                            if (produit.id != null) {
                                              bool? confirmer = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text('Confirmer la suppression'),
                                                  content: Text('Voulez-vous retirer ${produit.nom} du catalogue ?'),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
                                                  ],
                                                ),
                                              );

                                              if (confirmer == true) {
                                                await _productController.supprimerProduit(produit.id!);
                                                _rafraichirProduits();
                                              }
                                            }
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
          // BOUTON FLOTTANT D'AJOUT : Uniquement accessible pour l'Admin et le Vendeur
          floatingActionButton: !estClient
              ? FloatingActionButton(
                  backgroundColor: Colors.blue.shade900,
                  onPressed: () async {
                    final res = await Navigator.push(context, MaterialPageRoute(builder: (c) => const AjoutProduitScreen()));
                    if (res == true) _rafraichirProduits();
                  },
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : null,
        );
      },
    );
  }
}