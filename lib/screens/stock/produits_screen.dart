import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models/produit.dart';
import '../../services/product_service.dart';

class ProduitScreen extends StatefulWidget {
  const ProduitScreen({Key? key}) : super(key: key);

  @override
  State<ProduitScreen> createState() => _ProduitScreenState();
}

class _ProduitScreenState extends State<ProduitScreen> {
  final _nomController = TextEditingController();
  final _codeBarreController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prixAchatController = TextEditingController();
  final _prixVenteController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _seuilController = TextEditingController(text: '5');

  String _categorieSelectionnee = 'Alimentation';
  final List<String> _categories = [
    'Alimentation',
    'Entretien',
    'Hygiène',
    'Boissons',
    'Décoration',
  ];

  // Variables pour l'image et la modification
  String? _imagePathSelectionnee;
  String? _idProduitEnModification;

  List<Produit> _listeProduits = [];
  bool _isLoading = true;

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
        _listeProduits = produits;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Erreur de chargement : $e');
    }
  }

  // 📷 Choisir une image (Caméra ou Galerie)
  Future<void> _choisirImage() async {
    final XFile? image = await pickImageAvecChoix(context);
    if (image != null) {
      setState(() {
        _imagePathSelectionnee = image.path;
      });
    }
  }

  // 🔍 Scanner un code-barre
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

  // ✏️ Préparer la modification
  void _preparerModification(Produit produit) {
    setState(() {
      _idProduitEnModification = produit.id;
      _nomController.text = produit.nom;
      _codeBarreController.text = produit.codeBarre ?? '';
      _prixAchatController.text = produit.prixAchat.toString();
      _prixVenteController.text = produit.prixVente.toString();
      _stockController.text = produit.quantite.toString();
      _seuilController.text = produit.seuilAlerte.toString();
      _categorieSelectionnee =
          _categories.contains(produit.categorie) ? produit.categorie! : 'Alimentation';
      _imagePathSelectionnee = produit.imagePath;
    });
  }

  // 💾 Enregistrer (Ajout ou Modification)
  Future<void> _enregistrerProduit() async {
    if (_nomController.text.isEmpty || _prixVenteController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir le nom et le prix de vente.')),
      );
      return;
    }

    final nouveauProduit = Produit(
      id: _idProduitEnModification,
      nom: _nomController.text,
      codeBarre: _codeBarreController.text,
      imagePath: _imagePathSelectionnee,
      categorie: _categorieSelectionnee,
      prixAchat: double.tryParse(_prixAchatController.text) ?? 0.0,
      prixVente: double.tryParse(_prixVenteController.text) ?? 0.0,
      quantite: int.tryParse(_stockController.text) ?? 0,
      seuilAlerte: int.tryParse(_seuilController.text) ?? 5,
    );

    try {
      if (_idProduitEnModification == null) {
        await ProductService.ajouter(nouveauProduit);
      } else {
        await ProductService.modifier(nouveauProduit);
      }

      await _chargerProduits();
      _viderFormulaire();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _idProduitEnModification == null
                ? 'Produit ajouté !'
                : 'Produit modifié !',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  void _viderFormulaire() {
    _nomController.clear();
    _codeBarreController.clear();
    _descriptionController.clear();
    _prixAchatController.clear();
    _prixVenteController.clear();
    _stockController.text = '0';
    _seuilController.text = '5';
    setState(() {
      _imagePathSelectionnee = null;
      _idProduitEnModification = null;
      _categorieSelectionnee = 'Alimentation';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text(
          "Gestion des produits",
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= FORMULAIRE =================
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _idProduitEnModification == null
                          ? '+ Nouveau produit'
                          : '✏️ Modifier le produit',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16.0,
                      runSpacing: 16.0,
                      children: [
                        _buildTextField("Nom", _nomController, isDesktop),

                        // --- CODE-BARRE + BOUTON SCANNER ---
                        SizedBox(
                          width: isDesktop ? 350 : double.infinity,
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _codeBarreController,
                                  decoration: InputDecoration(
                                    labelText: "Code-barre",
                                    prefixIcon: const Icon(Icons.qr_code_2),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 56,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E293B),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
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
                        ),

                        // --- CATÉGORIE AVEC DÉCORATION ---
                        SizedBox(
                          width: isDesktop ? 350 : double.infinity,
                          child: DropdownButtonFormField<String>(
                            value: _categorieSelectionnee,
                            icon: const Icon(Icons.arrow_drop_down),
                            decoration: InputDecoration(
                              labelText: 'Catégorie',
                              prefixIcon: const Icon(Icons.category_outlined),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Colors.blue,
                                  width: 2,
                                ),
                              ),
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
                        ),

                        _buildTextField("Prix achat", _prixAchatController, isDesktop, isNumber: true),
                        _buildTextField("Prix vente", _prixVenteController, isDesktop, isNumber: true),
                        _buildTextField("Stock", _stockController, isDesktop, isNumber: true),
                        _buildTextField("Seuil alerte", _seuilController, isDesktop, isNumber: true),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // --- BOUTON PHOTO ET APERÇU ---
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _choisirImage,
                          icon: const Icon(Icons.photo),
                          label: const Text("Choisir une photo"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            foregroundColor: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (_imagePathSelectionnee != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _imagePathSelectionnee!.startsWith('http')
                                ? Image.network(
                                    _imagePathSelectionnee!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    File(_imagePathSelectionnee!),
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.broken_image, size: 40),
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // --- BOUTONS ENREGISTRER / ANNULER ---
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _enregistrerProduit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            _idProduitEnModification == null
                                ? 'Enregistrer le produit'
                                : 'Mettre à jour',
                          ),
                        ),
                        if (_idProduitEnModification != null) ...[
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: _viderFormulaire,
                            child: const Text('Annuler'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ================= LISTE DES PRODUITS =================
            const Text(
              'Liste des produits',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _listeProduits.isEmpty
                    ? const Text('Aucun produit enregistré.')
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _listeProduits.length,
                        itemBuilder: (context, index) {
                          final p = _listeProduits[index];
                          return Card(
                            child: ListTile(
                              leading: p.imagePath != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: p.imagePath!.startsWith('http')
                                          ? Image.network(
                                              p.imagePath!,
                                              width: 45,
                                              height: 45,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.file(
                                              File(p.imagePath!),
                                              width: 45,
                                              height: 45,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(Icons.inventory_2),
                                            ),
                                    )
                                  : const Icon(Icons.inventory_2),
                              title: Text(
                                p.nom,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${p.categorie ?? '-'} • Vente: ${p.prixVente} FCFA • Stock: ${p.quantite}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _preparerModification(p),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    bool isDesktop, {
    bool isNumber = false,
  }) {
    return SizedBox(
      width: isDesktop ? 350 : double.infinity,
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

// ================= CHOIX IMAGE CAMÉRA / GALERIE =================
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

// ================= PAGE DE SCAN CODE-BARRE =================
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