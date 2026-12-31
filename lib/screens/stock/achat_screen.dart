import 'package:flutter/material.dart';
import '../../models/achat.dart';
import '../../models/produit.dart';
import '../../services/achat_service.dart';
import '../../services/product_service.dart';

class AchatScreen extends StatefulWidget {
  const AchatScreen({Key? key}) : super(key: key);

  @override
  State<AchatScreen> createState() => _AchatScreenState();
}

class _AchatScreenState extends State<AchatScreen> {
  List<Produit> _produits = [];
  List<Achat> _achats = [];
  bool _isLoading = true;

  Produit? _produitSelectionne;
  final _quantiteController = TextEditingController();
  final _prixController = TextEditingController();
  final _fournisseurController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() => _isLoading = true);
    try {
      final prods = await ProductService.tous();
      final achats = await AchatService.tousLesAchats();
      if (!mounted) return;
      setState(() {
        _produits = prods;
        _achats = achats;
        // Si le produit sélectionné n'existe plus dans la liste, on le remet à null
        if (_produitSelectionne != null &&
            !_produits.any((p) => p.id == _produitSelectionne!.id)) {
          _produitSelectionne = null;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Erreur chargement achats : $e');
    }
  }

  Future<void> _enregistrerAchat() async {
    if (_produitSelectionne == null ||
        _quantiteController.text.isEmpty ||
        _prixController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    final qte = int.tryParse(_quantiteController.text) ?? 0;
    final prixU = double.tryParse(_prixController.text) ?? 0.0;

    if (qte <= 0 || prixU <= 0) return;

    final nouvelAchat = Achat(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      produitId: _produitSelectionne!.id!,
      produitNom: _produitSelectionne!.nom,
      quantite: qte,
      prixUnitaire: prixU,
      total: qte * prixU,
      fournisseur: _fournisseurController.text.isEmpty
          ? 'Inconnu'
          : _fournisseurController.text,
      date: DateTime.now().toIso8601String(),
    );

    try {
      await AchatService.enregistrerAchat(nouvelAchat);
      _quantiteController.clear();
      _prixController.clear();
      _fournisseurController.clear();
      setState(() => _produitSelectionne = null);
      await _chargerDonnees();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Achat enregistré et stock mis à jour !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final produitsValides = _produits
        .where((p) => p.id != null && p.id!.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text('Achats', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E2C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Petit diagnostic visible
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Produits disponibles : ${produitsValides.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          DropdownButtonFormField<String>(
                            value: _produitSelectionne?.id != null &&
                                    produitsValides
                                        .any((p) => p.id == _produitSelectionne!.id)
                                ? _produitSelectionne!.id
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Produit',
                              border: OutlineInputBorder(),
                            ),
                            hint: produitsValides.isEmpty
                                ? const Text('Aucun produit enregistré')
                                : const Text('Choisir un produit'),
                            items: produitsValides
                                .map((p) => DropdownMenuItem<String>(
                                      value: p.id!,
                                      child: Text(p.nom),
                                    ))
                                .toList(),
                            onChanged: produitsValides.isEmpty
                                ? null
                                : (val) {
                                    if (val == null) return;
                                    setState(() {
                                      _produitSelectionne = produitsValides
                                          .firstWhere((p) => p.id == val);
                                    });
                                  },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _quantiteController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Quantité',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _prixController,
                                  keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Prix achat',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _fournisseurController,
                            decoration: const InputDecoration(
                              labelText: 'Fournisseur',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _enregistrerAchat,
                              child: const Text("Enregistrer l'achat"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Historique des achats',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_achats.isEmpty)
                    const Text('Aucun achat enregistré.')
                  else
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('DATE')),
                              DataColumn(label: Text('PRODUIT')),
                              DataColumn(label: Text('QTÉ')),
                              DataColumn(label: Text('TOTAL')),
                            ],
                            rows: _achats.map((a) {
                              final date = a.date.length >= 10
                                  ? a.date.substring(0, 10)
                                  : a.date;
                              return DataRow(
                                cells: [
                                  DataCell(Text(date)),
                                  DataCell(Text(a.produitNom)),
                                  DataCell(Text('${a.quantite}')),
                                  DataCell(Text(
                                      '${a.total.toStringAsFixed(0)} FCFA')),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}