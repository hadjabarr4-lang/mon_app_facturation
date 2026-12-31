import 'package:flutter/material.dart';
import '../../services/finance_service.dart';
import '../../services/langue_service.dart';
import '../../l10n/app_fr.dart';
import '../../l10n/app_pt.dart';
import '../vente/vente_screen.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({Key? key}) : super(key: key);

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  double _solde = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _ventesRecentes = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _isLoading = true);
    try {
      final s = await FinanceService.soldeCaisse();
      final ventes = await FinanceService.dernieresVentes();
      if (!mounted) return;
      setState(() {
        _solde = s;
        _ventesRecentes = ventes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint("Erreur chargement : $e");
    }
  }

  Future<void> _afficherFenetre(String titre, String action) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(titre),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: LangueService.estFrancais ? AppFr.montantFcfa : AppPt.montantFcfa,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(LangueService.estFrancais ? AppFr.annuler : AppPt.annuler),
          ),
          ElevatedButton(
            onPressed: () async {
              final m = double.tryParse(ctrl.text) ?? 0;
              if (m > 0) {
                try {
                  if (action == 'recharger') {
                    await FinanceService.recharger(m, 'Recharge manuelle');
                  } else {
                    await FinanceService.depenser(m, 'Dépense manuelle');
                  }
                  ctrl.clear();
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  _charger();
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Erreur : $e')),
                  );
                }
              }
            },
            child: Text(LangueService.estFrancais ? AppFr.valider : AppPt.valider),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fr = LangueService.estFrancais;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: Text(
          fr ? AppFr.accueil : AppPt.accueil,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E2C),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language, color: Colors.white),
            onSelected: (code) {
              LangueService.changerLangue(code);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'fr', child: Text('Français 🇫🇷')),
              PopupMenuItem(value: 'pt', child: Text('Português 🇵🇹')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. CARTE SOLDE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fr ? AppFr.soldeCaisse : AppPt.soldeCaisse,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_solde.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. BOUTONS D'ACTION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionBtn(
                        fr ? AppFr.recharger : AppPt.recharger,
                        Icons.add_card,
                        Colors.green,
                        () => _afficherFenetre(
                          fr ? AppFr.rechargement : AppPt.rechargement,
                          'recharger',
                        ),
                      ),
                      _buildActionBtn(
                        fr ? AppFr.vendre : AppPt.vendre,
                        Icons.point_of_sale,
                        Colors.blue,
                        () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const VenteScreen()),
                          );
                          _charger();
                        },
                      ),
                      _buildActionBtn(
                        fr ? AppFr.depense : AppPt.depense,
                        Icons.receipt_long,
                        Colors.orange,
                        () => _afficherFenetre(
                          fr ? AppFr.depense : AppPt.depense,
                          'depense',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3. BARRE DE RECHERCHE
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: fr ? AppFr.rechercherProduitVente : AppPt.rechercherProduitVente,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. VENTES RÉCENTES
                  Text(
                    fr ? AppFr.ventesRecentes : AppPt.ventesRecentes,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (_ventesRecentes.isEmpty)
                    Center(
                      child: Text(
                        fr ? AppFr.aucuneVenteRecente : AppPt.aucuneVenteRecente,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ..._ventesRecentes.map((vente) {
                      final montant = (vente['montant_total'] as num?)?.toDouble() ?? 0.0;
                      final acompte = (vente['acompte'] as num?)?.toDouble() ?? 0.0;
                      final reste = (vente['reste'] as num?)?.toDouble() ?? (montant - acompte);
                      final mode = vente['mode_paiement'] ?? 'Normal';
                      final client = (vente['client_nom'] ?? '').toString();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _afficherDetailVente(vente),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              child: Text(
                                mode.toString().substring(0, 1).toUpperCase(),
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              '${fr ? AppFr.vente : AppPt.vente}${client.isNotEmpty ? ' - $client' : ''}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              reste > 0
                                  ? '${fr ? AppFr.resteAPayerCourt : AppPt.resteAPayerCourt} : ${reste.toStringAsFixed(0)} FCFA'
                                  : (acompte > montant
                                      ? '${fr ? AppFr.paye : AppPt.paye} • ${fr ? AppFr.monnaieRendue : AppPt.monnaieRendue} : ${(acompte - montant).toStringAsFixed(0)} FCFA'
                                      : '${mode.toString()} • ${fr ? AppFr.paye : AppPt.paye}'),
                              style: TextStyle(
                                color: reste > 0 ? Colors.red : Colors.grey,
                                fontWeight: reste > 0 ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            trailing: Text(
                              '${montant.toStringAsFixed(0)} FCFA',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _buildActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _afficherDetailVente(Map<String, dynamic> vente) {
    final fr = LangueService.estFrancais;
    final total = (vente['montant_total'] as num?)?.toDouble() ?? 0.0;
    final acompte = (vente['acompte'] as num?)?.toDouble() ?? 0.0;
    final reste = (vente['reste'] as num?)?.toDouble() ?? (total - acompte);
    final remarque = (vente['remarque'] ?? '').toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${fr ? AppFr.vente : AppPt.vente} ${vente['client_nom'] ?? ''}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.payments),
                title: Text(fr ? AppFr.total : AppPt.total),
                trailing: Text('${total.toStringAsFixed(0)} FCFA'),
              ),
              ListTile(
                leading: const Icon(Icons.savings),
                title: Text(fr ? 'Acompte payé' : 'Depósito pago'),
                trailing: Text('${acompte.toStringAsFixed(0)} FCFA'),
              ),
              ListTile(
                leading: Icon(
                  Icons.warning_amber,
                  color: reste > 0 ? Colors.red : Colors.green,
                ),
                title: Text(
                  reste > 0
                      ? (fr ? AppFr.resteAPayerCourt : AppPt.resteAPayerCourt)
                      : (fr ? 'Payé intégralement' : 'Pago integralmente'),
                  style: TextStyle(
                    color: reste > 0 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: Text(
                  '${reste.toStringAsFixed(0)} FCFA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: reste > 0 ? Colors.red : Colors.green,
                  ),
                ),
              ),
              if (acompte > total)
                ListTile(
                  leading: const Icon(Icons.change_circle, color: Colors.green),
                  title: Text(fr ? AppFr.monnaieRendue : AppPt.monnaieRendue),
                  trailing: Text(
                    '${(acompte - total).toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              if (remarque.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.note),
                  title: Text(fr ? AppFr.remarque : AppPt.remarque),
                  subtitle: Text(remarque),
                ),
              if (reste > 0)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      await FinanceService.encaisserReste(vente['id'].toString());
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      await _charger();
                    },
                    child: Text(fr ? AppFr.encaisserReste : AppPt.encaisserReste),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}