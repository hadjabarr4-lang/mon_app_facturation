import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../services/finance_service.dart';
import '../../utils/format.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({Key? key}) : super(key: key);

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  double _ca = 0, _dep = 0, _ben = 0;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final ca = await FinanceService.chiffreAffaires();
    final dep = await FinanceService.totalDepenses();
    final ben = await FinanceService.benefice();
    if (!mounted) return;
    setState(() {
      _ca = ca;
      _dep = dep;
      _ben = ben;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Finance', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E293B),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _charger,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GestureDetector(
                onTap: _afficherVentes,
                child: _carte(
                  "Chiffre d'affaires",
                  _ca,
                  Colors.blue,
                  Icons.trending_up,
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _afficherDepenses,
                child: _carte(
                  'Dépenses',
                  _dep,
                  Colors.orange,
                  Icons.trending_down,
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _afficherBenefice,
                child: _carte(
                  'Bénéfice',
                  _ben,
                  _ben >= 0 ? Colors.green : Colors.red,
                  Icons.account_balance_wallet,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _carte(String titre, double montant, Color couleur, IconData icone) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: couleur.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icone, color: couleur),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  Fmt.fcfa(montant),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: couleur,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  // --- LISTE DES VENTES (CHIFFRE D'AFFAIRES) ---
  void _afficherVentes() {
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
                        "Chiffre d'affaires (${Fmt.fcfa(_ca)})",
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
                      return db.query('ventes', orderBy: 'date DESC');
                    }(),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final ventes = snap.data as List<Map<String, dynamic>>;
                      if (ventes.isEmpty) {
                        return const Center(
                          child: Text('Aucune vente enregistrée'),
                        );
                      }
                      return ListView.builder(
                        itemCount: ventes.length,
                        itemBuilder: (context, index) {
                          final v = ventes[index];
                          final montant =
                              (v['montant_total'] as num?)?.toDouble() ?? 0;
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.trending_up,
                                color: Colors.blue,
                              ),
                              title: Text(
                                '${v['client_nom'] ?? 'Client anonyme'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text('Date : ${v['date'] ?? '-'}'),
                              trailing: Text(
                                Fmt.fcfa(montant),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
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

  // --- LISTE DES DÉPENSES ---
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
                        'Dépenses (${Fmt.fcfa(_dep)})',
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
                        return const Center(
                          child: Text('Aucune dépense enregistrée'),
                        );
                      }
                      return ListView.builder(
                        itemCount: depenses.length,
                        itemBuilder: (context, index) {
                          final d = depenses[index];
                          final montant =
                              (d['montant'] as num?)?.toDouble() ?? 0;
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.trending_down,
                                color: Colors.orange,
                              ),
                              title: Text(
                                '${d['description'] ?? 'Dépense'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text('Date : ${d['date'] ?? '-'}'),
                              trailing: Text(
                                Fmt.fcfa(montant),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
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

  // --- RÉCAPITULATIF DU BÉNÉFICE ---
  void _afficherBenefice() {
    final couleur = _ben >= 0 ? Colors.green : Colors.red;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Détail du bénéfice',
                      style: const TextStyle(
                        fontSize: 18,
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
                ListTile(
                  leading: const Icon(Icons.trending_up, color: Colors.blue),
                  title: const Text("Chiffre d'affaires"),
                  trailing: Text(
                    Fmt.fcfa(_ca),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.trending_down, color: Colors.orange),
                  title: const Text('Total des dépenses'),
                  trailing: Text(
                    Fmt.fcfa(_dep),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.account_balance_wallet, color: couleur),
                  title: const Text(
                    'Bénéfice net',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    Fmt.fcfa(_ben),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: couleur,
                    ),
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