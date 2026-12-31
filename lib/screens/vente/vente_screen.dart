import 'package:flutter/material.dart';
import '../../services/product_service.dart';
import '../../services/finance_service.dart';
import '../../models/produit.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class VenteScreen extends StatefulWidget {
  const VenteScreen({Key? key}) : super(key: key);

  @override
  State<VenteScreen> createState() => _VenteScreenState();
}

class LigneVente {
  final Produit produit;
  int quantite;
  LigneVente(this.produit, this.quantite);
  double get total => produit.prixVente * quantite;
}

class _VenteScreenState extends State<VenteScreen> {
  List<Produit> _produits = [];
  List<LigneVente> _panier = [];
  bool _isLoading = true;

  final _clientNomController = TextEditingController();
  final _acompteController = TextEditingController();
  final _remarqueController = TextEditingController();

  String _modePaiement = 'Espèces';
  String _typeVente = 'Normal';

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    setState(() => _isLoading = true);
    try {
      final produits = await ProductService.tous();
      if (!mounted) return;
      setState(() {
        _produits = produits;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Erreur chargement produits : $e');
    }
  }

  double get _total =>
      _panier.fold(0.0, (sum, item) => sum + item.total);

  void _ajouterAuPanier(Produit p) {
    setState(() {
      final index = _panier.indexWhere((l) => l.produit.id == p.id);
      if (index >= 0) {
        _panier[index].quantite++;
      } else {
        _panier.add(LigneVente(p, 1));
      }
    });
  }

  void _retirerDuPanier(int index) {
    setState(() {
      if (_panier[index].quantite > 1) {
        _panier[index].quantite--;
      } else {
        _panier.removeAt(index);
      }
    });
  }

  Future<void> _validerVente() async {
    if (_panier.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le panier est vide.')),
      );
      return;
    }

    final montantRecu = double.tryParse(_acompteController.text) ?? 0.0;
    final acompte = montantRecu > _total ? _total : montantRecu;

    try {
      await FinanceService.vendre(
        _total,
        _modePaiement,
        acompte: acompte,
        clientNom: _clientNomController.text,
        remarque: _remarqueController.text,
        caissier: 'Admin',
      );

      for (var item in _panier) {
        await ProductService.deduireStock(item.produit.id!, item.quantite);
      }

      await _genererRecu();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vente validée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _genererRecu() async {
    final pdf = pw.Document();
    final client = _clientNomController.text.isEmpty
        ? "Client Inconnu"
        : _clientNomController.text;

    final montantRecu = double.tryParse(_acompteController.text) ?? 0.0;
    final reste = _total - montantRecu;
    final resteAPayer = reste > 0 ? reste : 0.0;
    final monnaie = reste < 0 ? -reste : 0.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'MON APP FACTURATION',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Client : $client'),
              pw.Text('Date : ${DateTime.now().toString().substring(0, 16)}'),
              pw.Divider(),
              pw.Text(
                'Détails :',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 5),
              ..._panier.map((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${item.quantite}x ${item.produit.nom}'),
                    pw.Text('${item.total.toStringAsFixed(0)} FCFA'),
                  ],
                );
              }),
              pw.Divider(),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL :',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '${_total.toStringAsFixed(0)} FCFA',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Montant reçu :'),
                  pw.Text('${montantRecu.toStringAsFixed(0)} FCFA'),
                ],
              ),
              if (resteAPayer > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Reste à payer :',
                      style: pw.TextStyle(
                        color: PdfColors.red,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '${resteAPayer.toStringAsFixed(0)} FCFA',
                      style: pw.TextStyle(
                        color: PdfColors.red,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              if (monnaie > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Monnaie à rendre :',
                      style: pw.TextStyle(
                        color: PdfColors.green,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '${monnaie.toStringAsFixed(0)} FCFA',
                      style: pw.TextStyle(
                        color: PdfColors.green,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              if (_remarqueController.text.isNotEmpty) ...[
                pw.SizedBox(height: 8),
                pw.Text(
                  'Remarque : ${_remarqueController.text}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
              pw.SizedBox(height: 20),
              pw.Center(child: pw.Text('Merci de votre visite !')),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Recu_$client.pdf',
    );
  }

  Future<void> _scannerCodeBarre() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _ScannerCodeBarrePage()),
    );
    if (result != null && result.isNotEmpty) {
      final produit = await ProductService.parCodeBarre(result);
      if (produit != null) {
        _ajouterAuPanier(produit);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${produit.nom} ajouté au panier')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucun produit trouvé avec ce code-barres.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final montantRecu = double.tryParse(_acompteController.text) ?? 0.0;
    final reste = _total - montantRecu;
    final resteAPayer = reste > 0 ? reste : 0.0;
    final monnaie = reste < 0 ? -reste : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text('Nouvelle vente', style: TextStyle(color: Colors.white)),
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
                  // --- PRODUITS DISPONIBLES ---
                  const Text('Produits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Rechercher un produit...',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (val) {},
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E293B),
                          ),
                          onPressed: _scannerCodeBarre,
                          child: const Icon(Icons.qr_code_scanner, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _produits.map((p) {
                      return ActionChip(
                        label: Text('${p.nom} (${p.prixVente.toStringAsFixed(0)})'),
                        onPressed: () => _ajouterAuPanier(p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // --- PANIER ---
                  const Text('Panier', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_panier.isEmpty)
                    const Text('Panier vide')
                  else
                    ..._panier.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(item.produit.nom),
                          subtitle: Text('${item.produit.prixVente.toStringAsFixed(0)} FCFA'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                                onPressed: () => _retirerDuPanier(index),
                              ),
                              Text('${item.quantite}'),
                              IconButton(
                                icon: const Icon(Icons.add_circle, color: Colors.green),
                                onPressed: () => _ajouterAuPanier(item.produit),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 16),

                  // --- CLIENT ---
                  TextField(
                    controller: _clientNomController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du client (optionnel)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- TYPE DE VENTE ---
                  const Text('Type de vente', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'Normal',
                        groupValue: _typeVente,
                        onChanged: (v) => setState(() => _typeVente = v!),
                      ),
                      const Text('Normal'),
                      Radio<String>(
                        value: 'Crédit',
                        groupValue: _typeVente,
                        onChanged: (v) => setState(() => _typeVente = v!),
                      ),
                      const Text('Crédit'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // --- MODE DE PAIEMENT ---
                  const Text('Modalité de paiement', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _modePaiement,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'Espèces', child: Text('Espèces')),
                      DropdownMenuItem(value: 'Mobile Money', child: Text('Mobile Money')),
                      DropdownMenuItem(value: 'Carte', child: Text('Carte')),
                    ],
                    onChanged: (v) => setState(() => _modePaiement = v!),
                  ),
                  const SizedBox(height: 12),

                  // --- ACOMPTE ---
                  TextField(
                    controller: _acompteController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Montant reçu (FCFA)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- REMARQUE ---
                  TextField(
                    controller: _remarqueController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Remarque / Instructions client',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- RESUME ---
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Montant total'),
                              Text('${_total.toStringAsFixed(0)} FCFA',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Montant reçu'),
                              Text('${montantRecu.toStringAsFixed(0)} FCFA'),
                            ],
                          ),
                          const Divider(),
                          if (resteAPayer > 0)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Reste à payer',
                                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                Text('${resteAPayer.toStringAsFixed(0)} FCFA',
                                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          if (monnaie > 0)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Monnaie à rendre',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                Text('${monnaie.toStringAsFixed(0)} FCFA',
                                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- VALIDER ---
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _validerVente,
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text(
                        'Valider et générer le reçu',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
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

class _ScannerCodeBarrePage extends StatefulWidget {
  const _ScannerCodeBarrePage();

  @override
  State<_ScannerCodeBarrePage> createState() => _ScannerCodeBarrePageState();
}

class _ScannerCodeBarrePageState extends State<_ScannerCodeBarrePage> {
  bool _scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner le code-barre')),
      body: MobileScanner(
        onDetect: (capture) {
          if (_scanned) return;
          final barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final code = barcodes.first.rawValue;
            if (code != null && code.isNotEmpty) {
              _scanned = true;
              Navigator.pop(context, code);
            }
          }
        },
      ),
    );
  }
}