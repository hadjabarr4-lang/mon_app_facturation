import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models/produit.dart';
import '../../services/product_service.dart';

class ProduitFormScreen extends StatefulWidget {
  final Produit? produit;

  const ProduitFormScreen({Key? key, this.produit}) : super(key: key);

  @override
  State<ProduitFormScreen> createState() => _ProduitFormScreenState();
}

class _ProduitFormScreenState extends State<ProduitFormScreen> {
  final _nomController = TextEditingController();
  final _prixAchatController = TextEditingController();
  final _prixVenteController = TextEditingController();
  final _prixGrosController = TextEditingController();
  final _prixDetailController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _codeBarreController = TextEditingController();
  final _seuilController = TextEditingController(text: '5');

  String? _imagePathSelectionnee;
  String _categorieSelectionnee = 'Alimentation';

  final List<String> _categories = [
    'Alimentation',
    'Entretien',
    'Hygiène',
    'Boissons',
    'Décoration',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.produit != null) {
      final p = widget.produit!;
      _nomController.text = p.nom;
      _prixAchatController.text = p.prixAchat.toString();
      _prixVenteController.text = p.prixVente.toString();
      _prixGrosController.text = p.prixGros.toString();
      _prixDetailController.text = p.prixDetail.toString();
      _stockController.text = p.quantite.toString();
      _seuilController.text = p.seuilAlerte.toString();
      _codeBarreController.text = p.codeBarre ?? '';
      _imagePathSelectionnee = p.imagePath;
      if (_categories.contains(p.categorie)) {
        _categorieSelectionnee = p.categorie!;
      }
    }
  }

  Future<void> _choisirImage() async {
    final XFile? image = await pickImageAvecChoix(context);
    if (image != null) {
      setState(() {
        _imagePathSelectionnee = image.path;
      });
    }
  }

  Future<void> _scannerCodeBarre() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _ScannerCodeBarrePage()),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _codeBarreController.text = result;
      });
    }
  }

  Future<void> _enregistrerProduit() async {
    if (_nomController.text.isEmpty || _prixVenteController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir le nom et le prix de vente.')),
      );
      return;
    }

    final produit = Produit(
      id: widget.produit?.id,
      nom: _nomController.text,
      codeBarre: _codeBarreController.text,
      imagePath: _imagePathSelectionnee,
      categorie: _categorieSelectionnee,
      prixAchat: double.tryParse(_prixAchatController.text) ?? 0.0,
      prixVente: double.tryParse(_prixVenteController.text) ?? 0.0,
      prixGros: double.tryParse(_prixGrosController.text) ?? 0.0,
      prixDetail: double.tryParse(_prixDetailController.text) ?? 0.0,
      quantite: int.tryParse(_stockController.text) ?? 0,
      seuilAlerte: int.tryParse(_seuilController.text) ?? 5,
    );

    try {
      if (widget.produit == null) {
        await ProductService.ajouter(produit);
      } else {
        await ProductService.modifier(produit);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: Text(
          widget.produit == null ? 'Nouveau produit' : 'Modifier le produit',
          style: const TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- PHOTO ---
            GestureDetector(
              onTap: _choisirImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _imagePathSelectionnee != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _imagePathSelectionnee!.startsWith('http')
                            ? Image.network(
                                _imagePathSelectionnee!,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(_imagePathSelectionnee!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                      )
                    : const Icon(
                        Icons.add_a_photo,
                        size: 50,
                        color: Colors.grey,
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // --- NOM ---
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom du produit (ex: Beurre)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- PRIX ACHAT ---
            TextField(
              controller: _prixAchatController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix d\'achat (FCFA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- PRIX VENTE ---
            TextField(
              controller: _prixVenteController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix de vente (FCFA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- PRIX EN GROS ---
            TextField(
              controller: _prixGrosController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix en gros (FCFA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- PRIX EN DÉTAIL ---
            TextField(
              controller: _prixDetailController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix en détail (FCFA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- CATÉGORIE ---
            DropdownButtonFormField<String>(
              value: _categorieSelectionnee,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _categorieSelectionnee = val);
                }
              },
            ),
            const SizedBox(height: 12),

            // --- QUANTITÉ ---
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantité en stock',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- SEUIL ALERTE ---
            TextField(
              controller: _seuilController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Seuil alerte',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // --- CODE-BARRES + SCANNER ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeBarreController,
                    decoration: const InputDecoration(
                      labelText: 'Code-barres (scanné ou manuel)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onPressed: _scannerCodeBarre,
                    child: const Icon(
                      Icons.qr_code_scanner,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // --- ENREGISTRER ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _enregistrerProduit,
                child: const Text('Enregistrer le produit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- CHOIX IMAGE CAMÉRA / GALERIE ---
Future<XFile?> pickImageAvecChoix(BuildContext context) async {
  final ImagePicker picker = ImagePicker();

  return showModalBottomSheet<XFile?>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Prendre une photo'),
              onTap: () async {
                final XFile? photo = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 80,
                );
                if (sheetContext.mounted) {
                  Navigator.pop(sheetContext, photo);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Choisir depuis la galerie'),
              onTap: () async {
                final XFile? photo = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                if (sheetContext.mounted) {
                  Navigator.pop(sheetContext, photo);
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

// --- PAGE SCANNER CODE-BARRE ---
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