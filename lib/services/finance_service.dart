import 'database_service.dart';

class FinanceService {
  // 1. Calcul du solde de la caisse
  static Future<double> soldeCaisse() async {
    final ca = await chiffreAffaires();
    final dep = await totalDepenses();
    final db = await DatabaseService.database;

    double totalRecharges = 0;
    try {
      final r1 = await db.rawQuery('SELECT SUM(montant) as t FROM recharges');
      totalRecharges = (r1.first['t'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      print("Erreur recharges: $e");
    }

    return totalRecharges + ca - dep;
  }

  // 2. Chiffre d'affaires (Total des ventes)
  static Future<double> chiffreAffaires() async {
    final db = await DatabaseService.database;
    try {
      final r = await db.rawQuery(
          'SELECT SUM(montant_total) as t FROM ventes');
      return (r.first['t'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      print("Erreur CA: $e");
      return 0;
    }
  }

  // 3. Total des dépenses
  static Future<double> totalDepenses() async {
    final db = await DatabaseService.database;
    try {
      final r = await db.rawQuery('SELECT SUM(montant) as t FROM depenses');
      return (r.first['t'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      print("Erreur depenses: $e");
      return 0;
    }
  }

  // 4. Bénéfice (CA - Dépenses)
  static Future<double> benefice() async {
    final ca = await chiffreAffaires();
    final dep = await totalDepenses();
    return ca - dep;
  }

  // 5. Récupérer les 5 dernières ventes (Accueil)
  static Future<List<Map<String, dynamic>>> dernieresVentes() async {
    final db = await DatabaseService.database;
    return await db.query('ventes', orderBy: 'date DESC', limit: 5);
  }

  // 6. Récupérer toutes les ventes (Admin / Rapports)
  static Future<List<Map<String, dynamic>>> toutesLesVentes() async {
    final db = await DatabaseService.database;
    return await db.query('ventes', orderBy: 'date DESC');
  }

  // 7. Recettes du jour
  static Future<double> recettesDuJour() async {
    final db = await DatabaseService.database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final r = await db.rawQuery(
        "SELECT SUM(montant_total) as t FROM ventes WHERE date LIKE '$today%'");
    return (r.first['t'] as num?)?.toDouble() ?? 0;
  }

  // 8. Recettes du mois
  static Future<double> recettesDuMois() async {
    final db = await DatabaseService.database;
    final month = DateTime.now().toIso8601String().substring(0, 7);
    final r = await db.rawQuery(
        "SELECT SUM(montant_total) as t FROM ventes WHERE date LIKE '$month%'");
    return (r.first['t'] as num?)?.toDouble() ?? 0;
  }

  // 9. Ajouter une recharge
  static Future<void> recharger(double montant, String description) async {
    final db = await DatabaseService.database;
    await db.insert('recharges', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'montant': montant,
      'description': description,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // 10. Ajouter une dépense
  static Future<void> depenser(double montant, String description) async {
    final db = await DatabaseService.database;
    await db.insert('depenses', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'montant': montant,
      'description': description,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // 11. Ajouter une vente (avec acompte, reste, client, remarque, caissier)
  static Future<void> vendre(
    double montantTotal,
    String modePaiement, {
    double acompte = 0,
    String clientNom = '',
    String remarque = '',
    String caissier = 'Admin',
  }) async {
    final db = await DatabaseService.database;
    final reste = montantTotal - acompte;

    await db.insert('ventes', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'client_nom': clientNom.isEmpty ? 'Client Inconnu' : clientNom,
      'montant_total': montantTotal,
      'acompte': acompte,
      'reste': reste > 0 ? reste : 0,
      'mode_paiement': modePaiement,
      'remarque': remarque,
      'caissier': caissier,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // 12. Encaisser le reste d'une vente
  static Future<void> encaisserReste(String venteId) async {
    final db = await DatabaseService.database;
    final rows = await db.query('ventes', where: 'id = ?', whereArgs: [venteId]);
    if (rows.isEmpty) return;

    final v = rows.first;
    final total = (v['montant_total'] as num?)?.toDouble() ?? 0;

    await db.update(
      'ventes',
      {'acompte': total, 'reste': 0},
      where: 'id = ?',
      whereArgs: [venteId],
    );
  }
}