import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/finance_service.dart';
import '../services/product_service.dart';

// ⚠️ VÉRIFIE BIEN CES IMPORTS
import 'stock/produits_screen.dart';
import 'stock/categorie_screen.dart';
import 'stock/stock_screen.dart';
import 'vente/vente_screen.dart';
import 'stock/achat_screen.dart';
import 'finance/rapport_screen.dart';
import 'utilisateur_screen.dart';
import 'admin_login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  bool _isDashboardLoading = true;
  bool _adminAuthentifie = false;

  // Variables pour les stats
  double _recettesJour = 0;
  double _recettesMois = 0;
  int _nbProduits = 0;
  int _nbAlertes = 0;
  List<Map<String, dynamic>> _ventes = [];
  List<dynamic> _produits = [];

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboard', 'icon': Icons.dashboard},
    {'title': 'Produits', 'icon': Icons.inventory_2},
    {'title': 'Catégories', 'icon': Icons.category},
    {'title': 'Stocks', 'icon': Icons.store},
    {'title': 'Ventes', 'icon': Icons.point_of_sale},
    {'title': 'Achats', 'icon': Icons.shopping_cart},
    {'title': 'Rapports', 'icon': Icons.bar_chart},
    {'title': 'Utilisateurs', 'icon': Icons.people},
  ];

  @override
  void initState() {
    super.initState();
    _chargerDashboard();
  }

  Future<void> _chargerDashboard() async {
    try {
      final rJour = await FinanceService.recettesDuJour();
      final rMois = await FinanceService.recettesDuJour();
      final produits = await ProductService.tous();
      final ventes = await FinanceService.toutesLesVentes();

      setState(() {
        _recettesJour = rJour;
        _recettesMois = rMois;
        _nbProduits = produits.length;
        _produits = produits;
        _nbAlertes = produits.where((p) => p.quantite <= p.seuilAlerte).length;
        _ventes = ventes;
        _isDashboardLoading = false;
      });
    } catch (e) {
      setState(() => _isDashboardLoading = false);
      debugPrint("Erreur dashboard: $e");
    }
  }

  Widget _getSelectedScreen() {
  if (!_adminAuthentifie) {
    return AdminLoginScreen(
      onSuccess: () {
        setState(() => _adminAuthentifie = true);
      },
    );
  }

  switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return const ProduitScreen();
      case 2:
        return const CategorieScreen();
      case 3:
        return const StockScreen();
      case 4:
        return const VenteScreen();
      case 5:
        return const AchatScreen();
      case 6:
        return const RapportScreen();
      case 7:
        return const UtilisateurScreen();
      default:
        return _buildDashboardContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF1E1E2C),
              title: const Text('Admin', style: TextStyle(color: Colors.white)),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(context)),
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(context),
          Expanded(
            child: Container(
              color: const Color(0xFFF5F6F8),
              child: _getSelectedScreen(),
            ),
          ),
        ],
      ),
    );
  }

  // --- MENU LATÉRAL ---
  Widget _buildSidebar(BuildContext context) {
    return Material(
      color: const Color(0xFF1E1E2C),
      child: SizedBox(
        width: 250,
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              'Ma Facturation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView.builder(
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedIndex == index;
                  return ListTile(
                    leading: Icon(
                      _menuItems[index]['icon'],
                      color: isSelected ? Colors.blue : Colors.grey[400],
                    ),
                    title: Text(
                      _menuItems[index]['title'],
                      style: TextStyle(
                        color: isSelected ? Colors.blue : Colors.grey[300],
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    selectedTileColor: Colors.white.withOpacity(0.05),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                      if (MediaQuery.of(context).size.width < 800) {
                        Navigator.pop(context);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CONTENU DU DASHBOARD ---
  Widget _buildDashboardContent() {
    if (_isDashboardLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tableau de bord',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),

          // 1. CARTES STATS CLIQUABLES
          Wrap(
            spacing: 16.0,
            runSpacing: 16.0,
            children: [
              GestureDetector(
                onTap: _afficherRecettesDuJour,
                child: _buildStatCard(
                  'RECETTES DU JOUR',
                  '${_recettesJour.toStringAsFixed(0)} FCFA',
                  Colors.blue,
                ),
              ),
              GestureDetector(
                onTap: _afficherRecettesDuMois,
                child: _buildStatCard(
                  'RECETTES DU MOIS',
                  '${_recettesMois.toStringAsFixed(0)} FCFA',
                  Colors.blueAccent,
                ),
              ),
              GestureDetector(
                onTap: _afficherProduits,
                child: _buildStatCard(
                  'PRODUITS',
                  '$_nbProduits',
                  Colors.orange,
                ),
              ),
              GestureDetector(
                onTap: _afficherAlertesStock,
                child: _buildStatCard(
                  'ALERTES STOCK',
                  '$_nbAlertes',
                  Colors.redAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 2. GRAPHIQUE
          const Text(
            'Évolution des ventes (7 derniers jours)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 5,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.shade300,
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3),
                      FlSpot(1, 1),
                      FlSpot(2, 4),
                      FlSpot(3, 2),
                      FlSpot(4, 5),
                      FlSpot(5, 3),
                      FlSpot(6, 4),
                    ],
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.blue.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // 3. HISTORIQUE
          const Text(
            'Historique des dernières ventes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(
                    label: Text(
                      'REÇU',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'CAISSIER',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'TOTAL',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'MODE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: _ventes.map((v) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text('${v['recu'] ?? v['numero_recu'] ?? v['id'] ?? '-'}'),
                      ),
                      DataCell(Text('${v['caissier'] ?? 'Admin'}')),
                      DataCell(Text('${v['total'] ?? 0} FCFA')),
                      DataCell(Text('${v['mode_paiement'] ?? v['mode'] ?? '-'}')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- CARTE STAT ---
  Widget _buildStatCard(String titre, String valeur, Color couleur) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: couleur, width: 5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            valeur,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: couleur,
            ),
          ),
        ],
      ),
    );
  }

  // ================= FENÊTRES BOTTOM SHEET =================

  // --- RECETTES DU JOUR ---
  void _afficherRecettesDuJour() {
    final aujourdHui = DateTime.now().toIso8601String().substring(0, 10);
    final ventesJour = _ventes.where((v) {
      final date = (v['date'] ?? v['date_vente'] ?? v['created_at'] ?? '').toString();
      return date.startsWith(aujourdHui);
    }).toList();

    _afficherListeVentes(
      titre: 'Recettes du jour (${_recettesJour.toStringAsFixed(0)} FCFA)',
      ventes: ventesJour,
    );
  }

  // --- RECETTES DU MOIS ---
  void _afficherRecettesDuMois() {
    final moisActuel = DateTime.now().toIso8601String().substring(0, 7);
    final ventesMois = _ventes.where((v) {
      final date = (v['date'] ?? v['date_vente'] ?? v['created_at'] ?? '').toString();
      return date.startsWith(moisActuel);
    }).toList();

    _afficherListeVentes(
      titre: 'Recettes du mois (${_recettesMois.toStringAsFixed(0)} FCFA)',
      ventes: ventesMois.isNotEmpty ? ventesMois : _ventes,
    );
  }

  // --- LISTE DES VENTES ---
  void _afficherListeVentes({
    required String titre,
    required List<Map<String, dynamic>> ventes,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        titre,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ventes.isEmpty
                      ? const Center(child: Text('Aucune vente enregistrée'))
                      : ListView.builder(
                          itemCount: ventes.length,
                          itemBuilder: (context, index) {
                            final v = ventes[index];
                            final recu = v['recu'] ?? v['numero_recu'] ?? v['id'] ?? '-';
                            final caissier = v['caissier'] ?? 'Admin';
                            final total = v['total'] ?? 0;
                            final mode = v['mode_paiement'] ?? v['mode'] ?? '';
                            return Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.receipt_long,
                                  color: Colors.blue,
                                ),
                                title: Text('Reçu #$recu • $caissier'),
                                subtitle: mode.toString().isNotEmpty
                                    ? Text('Mode : $mode')
                                    : null,
                                trailing: Text(
                                  '${total is num ? total.toStringAsFixed(0) : total} FCFA',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- LISTE DES PRODUITS ---
  void _afficherProduits() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Produits ($_nbProduits)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: _produits.isEmpty
                      ? const Center(child: Text('Aucun produit enregistré'))
                      : ListView.builder(
                          itemCount: _produits.length,
                          itemBuilder: (context, index) {
                            final p = _produits[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.inventory_2,
                                  color: Colors.orange,
                                ),
                                title: Text(
                                  '${p.nom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Vente : ${p.prixVente} FCFA • Seuil : ${p.seuilAlerte}',
                                ),
                                trailing: Text(
                                  'Stock: ${p.quantite}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: p.quantite <= p.seuilAlerte
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- AFFICHER LES ALERTES STOCK ---
  void _afficherAlertesStock() {
    final alertes = _produits.where((p) => p.quantite <= p.seuilAlerte).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Alertes de stock ($_nbAlertes)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: alertes.isEmpty
                      ? const Center(child: Text('Aucun produit en alerte ✅'))
                      : ListView.builder(
                          itemCount: alertes.length,
                          itemBuilder: (context, index) {
                            final p = alertes[index];
                            final rupture = p.quantite <= 0;
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      rupture ? Colors.red : Colors.orange,
                                  child: Icon(
                                    rupture ? Icons.error : Icons.warning,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(
                                  '${p.nom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  rupture
                                      ? 'Rupture de stock'
                                      : 'Stock faible (seuil : ${p.seuilAlerte})',
                                ),
                                trailing: Text(
                                  '${p.quantite}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: rupture ? Colors.red : Colors.orange,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}