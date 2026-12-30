import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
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
  final List<String> _categories = ['Alimentation', 'Entretien', 'Hygiène', 'Boissons'];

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
      setState(() {
        _listeProduits = produits;
        _isLoading = false;
      });
    } catch (e) {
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
      _categorieSelectionnee = produit.categorie ?? 'Alimentation';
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
      id: _idProduitEnModification, // Si null, c'est un ajout. Sinon, c'est une modif.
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_idProduitEnModification == null ? 'Produit ajouté !' : 'Produit modifié !'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  void _viderFormulaire() {
    _nomController.clear();
    _codeBarreController.clear();
    _prixAchatController.clear();
    _prixVenteController.clear();
    _stockController.text = '0';
    _seuilController.text = '5';
    setState(() {
      _imagePathSelectionnee = null;
      _idProduitEnModification = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text("Gestion des produits", style: TextStyle(color: Colors.black87)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _idProduitEnModification == null ? '+ Nouveau produit' : '✏️ Modifier le produit',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16.0,
                      runSpacing: 16.0,
                      children: [
                        _buildTextField("Nom", _nomController, isDesktop),
                        _buildTextField("Code-barre", _codeBarreController, isDesktop),
                        SizedBox(
                          width: isDesktop ? 350 : double.infinity,
                          child: DropdownButtonFormField<String>(
                            value: _categorieSelectionnee,
                            decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                            items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                            onChanged: (val) => setState(() => _categorieSelectionnee = val!),
                          ),
                        ),
                        _buildTextField("Prix achat", _prixAchatController, isDesktop, isNumber: true),
                        _buildTextField("Prix vente", _prixVenteController, isDesktop, isNumber: true),
                        _buildTextField("Stock", _stockController, isDesktop, isNumber: true),
                        _buildTextField("Seuil alerte", _seuilController, isDesktop, isNumber: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Bouton Photo et aperçu
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _choisirImage,
                          icon: const Icon(Icons.photo),
                          label: const Text("Choisir une photo"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade200, foregroundColor: Colors.black87),
                        ),
                        const SizedBox(width: 16),
                        if (_imagePathSelectionnee != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_imagePathSelectionnee!),
                              width: 50, height: 50, fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Boutons Enregistrer / Annuler
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _enregistrerProduit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          ),
                          child: Text(_idProduitEnModification == null ? 'Enregistrer' : 'Mettre à jour'),
                        ),
                        if (_idProduitEnModification != null) ...[
                          const SizedBox(width: 16),
                          TextButton(
                            onPressed: _viderFormulaire,
                            child: const Text('Annuler', style: TextStyle(color: Colors.red)),
                          ),
                        ]
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ================= LISTE DES PRODUITS =================
            const Text('Liste des produits', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(const Color(0xFF2C3E50)),
                        headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        columns: const [
                          DataColumn(label: Text('PHOTO')),
                          DataColumn(label: Text('NOM')),
                          DataColumn(label: Text('CATÉGORIE')),
                          DataColumn(label: Text('PRIX VENTE')),
                          DataColumn(label: Text('STOCK')),
                          DataColumn(label: Text('ACTIONS')),
                        ],
                        rows: _listeProduits.map((produit) {
                          return DataRow(cells: [
                            DataCell(
                              produit.imagePath != null && File(produit.imagePath!).existsSync()
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.file(File(produit.imagePath!), width: 40, height: 40, fit: BoxFit.cover),
                                    )
                                  : const Icon(Icons.inventory, color: Colors.grey, size: 30),
                            ),
                            DataCell(Text(produit.nom, style: const TextStyle(fontWeight: FontWeight.bold))),
                            DataCell(Text(produit.categorie ?? 'Non définie')),
                            DataCell(Text('${produit.prixVente.toStringAsFixed(0)} Fcfa')),
                            DataCell(Text(produit.quantite.toString())),
                            DataCell(
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: () => _preparerModification(produit),
                                    style: TextButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                                    child: const Text('Modifier'),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () async {
                                      await ProductService.supprimer(produit.id!);
                                      _chargerProduits();
                                    },
                                    style: TextButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                    child: const Text('Suppr.'),
                                  ),
                                ],
                              ),
                            ),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, bool isDesktop, {bool isNumber = false}) {
    return SizedBox(
      width: isDesktop ? 350 : double.infinity,
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}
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