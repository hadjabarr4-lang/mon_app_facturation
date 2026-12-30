import 'package:flutter/material.dart';
import '../../services/finance_service.dart';
import '../../services/database_service.dart';
import '../../utils/format.dart';

class RapportScreen extends StatefulWidget {
  const RapportScreen({Key? key}) : super(key: key);

  @override
  State<RapportScreen> createState() => _RapportScreenState();
}

class _RapportScreenState extends State<RapportScreen> {
  bool _isLoading = true;
  double _ca = 0;
  double _depenses = 0;
  double _benefice = 0;
  int _nbVentes = 0;

  @override
  void initState() {
    super.initState();
    _chargerRapports();
  }

  Future<void> _chargerRapports() async {
    setState(() => _isLoading = true);
    try {
      final ca = await FinanceService.chiffreAffaires();
      final dep = await FinanceService.totalDepenses();
      final ben = await FinanceService.benefice();
      final ventes = await FinanceService.toutesLesVentes();

      setState(() {
        _ca = ca;
        _depenses = dep;
        _benefice = ben;
        _nbVentes = ventes.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Erreur rapport : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text("Rapports", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E2C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Résumé Financier",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16.0,
                    runSpacing: 16.0,
                    children: [
                      GestureDetector(
                        onTap: _afficherRecettes,
                        child: _buildStatCard(
                          'RECETTES (CA)',
                          '${_ca.toStringAsFixed(0)} FCFA',
                          Colors.green,
                        ),
                      ),
                      GestureDetector(
                        onTap: _afficherDepenses,
                        child: _buildStatCard(
                          'DÉPENSES',
                          '${_depenses.toStringAsFixed(0)} FCFA',
                          Colors.red,
                        ),
                      ),
                      GestureDetector(
                        onTap: _afficherBenefice,
                        child: _buildStatCard(
                          'BÉNÉFICE',
                          '${_benefice.toStringAsFixed(0)} FCFA',
                          Colors.blue,
                        ),
                      ),
                      GestureDetector(
                        onTap: _afficherNbVentes,
                        child: _buildStatCard(
                          'NB VENTES',
                          '$_nbVentes',
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Note :",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Le bénéfice est calculé en soustrayant les dépenses (achats et dépenses manuelles) du chiffre d'affaires (total des ventes).",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --- RECETTES (liste des ventes) ---
  void _afficherRecettes() {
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
                        'Recettes (${_ca.toStringAsFixed(0)} FCFA)',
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
                  child: FutureBuilder(
                    future: FinanceService.toutesLesVentes(),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final ventes = snap.data as List<Map<String, dynamic>>;
                      if (ventes.isEmpty) {
                        return const Center(child: Text('Aucune vente enregistrée'));
                      }
                      return ListView.builder(
                        itemCount: ventes.length,
                        itemBuilder: (context, index) {
                          final v = ventes[index];
                          final montant = (v['montant_total'] as num?)?.toDouble() ?? 0;
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.receipt_long, color: Colors.green),
                              title: Text('${v['client_nom'] ?? 'Client anonyme'}'),
                              subtitle: Text('Date : ${v['date'] ?? '-'}'),
                              trailing: Text(
                                '${montant.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                              ),
                            ),
                          );
                        },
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

  // --- DÉPENSES ---
  void _afficherDepenses() {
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
                        'Dépenses (${_depenses.toStringAsFixed(0)} FCFA)',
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
                  child: FutureBuilder(
                    future: () async {
                      final db = await DatabaseService.database;
                      return db.query('depenses', orderBy: 'date DESC');
                    }(),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final depenses = snap.data as List<Map<String, dynamic>>;
                      if (depenses.isEmpty) {
                        return const Center(child: Text('Aucune dépense enregistrée'));
                      }
                      return ListView.builder(
                        itemCount: depenses.length,
                        itemBuilder: (context, index) {
                          final d = depenses[index];
                          final montant = (d['montant'] as num?)?.toDouble() ?? 0;
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.trending_down, color: Colors.red),
                              title: Text('${d['description'] ?? 'Dépense'}'),
                              subtitle: Text('Date : ${d['date'] ?? '-'}'),
                              trailing: Text(
                                '${montant.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                              ),
                            ),
                          );
                        },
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

  // --- BÉNÉFICE ---
  void _afficherBenefice() {
    final couleur = _benefice >= 0 ? Colors.green : Colors.red;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Détail du bénéfice',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.trending_up, color: Colors.green),
                  title: const Text('Chiffre d\'affaires'),
                  trailing: Text(
                    '${_ca.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.trending_down, color: Colors.red),
                  title: const Text('Total des dépenses'),
                  trailing: Text(
                    '${_depenses.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.account_balance_wallet, color: couleur),
                  title: const Text('Bénéfice net', style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(
                    '${_benefice.toStringAsFixed(0)} FCFA',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: couleur),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- NB VENTES (liste des ventes) ---
  void _afficherNbVentes() {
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
                      'Toutes les ventes ($_nbVentes)',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: FutureBuilder(
                    future: FinanceService.toutesLesVentes(),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final ventes = snap.data as List<Map<String, dynamic>>;
                      if (ventes.isEmpty) {
                        return const Center(child: Text('Aucune vente enregistrée'));
                      }
                      return ListView.builder(
                        itemCount: ventes.length,
                        itemBuilder: (context, index) {
                          final v = ventes[index];
                          final montant = (v['montant_total'] as num?)?.toDouble() ?? 0;
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.receipt_long, color: Colors.orange),
                              title: Text('${v['client_nom'] ?? 'Client anonyme'}'),
                              subtitle: Text('Date : ${v['date'] ?? '-'}'),
                              trailing: Text(
                                '${montant.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                              ),
                            ),
                          );
                        },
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