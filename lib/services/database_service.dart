import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'mon_app.db');

    return await openDatabase(
      path,
      version: 8,
      onCreate: (db, version) async {
        // 1. Table Utilisateurs
        await db.execute('''
          CREATE TABLE utilisateurs(
            id TEXT PRIMARY KEY,
            nom TEXT,
            email TEXT UNIQUE,
            mot_de_passe TEXT,
            role TEXT
          )
        ''');

        // 2. Table Produits
        await db.execute('''
          CREATE TABLE produits(
            id TEXT PRIMARY KEY,
            nom TEXT,
            code_barre TEXT,
            image_path TEXT,
            prix_achat REAL,
            prix_vente REAL,
            prix_gros REAL DEFAULT 0,
            prix_detail REAL DEFAULT 0,
            quantite INTEGER,
            seuil_alerte INTEGER,
            categorie TEXT,
            date_creation TEXT
          )
        ''');

        // 3. Table Categories
        await db.execute('''
          CREATE TABLE categories(
            id TEXT PRIMARY KEY,
            nom TEXT,
            description TEXT
          )
        ''');

        // 4. Table Recharges
        await db.execute('''
          CREATE TABLE recharges(
            id TEXT PRIMARY KEY,
            montant REAL,
            description TEXT,
            date TEXT
          )
        ''');

        // 5. Table Depenses
        await db.execute('''
          CREATE TABLE depenses(
            id TEXT PRIMARY KEY,
            montant REAL,
            description TEXT,
            date TEXT
          )
        ''');

        // 6. Table Ventes
        await db.execute('''
          CREATE TABLE ventes(
            id TEXT PRIMARY KEY,
            client_nom TEXT,
            montant_total REAL,
            acompte REAL DEFAULT 0,
            reste REAL DEFAULT 0,
            mode_paiement TEXT,
            remarque TEXT,
            caissier TEXT,
            date TEXT
          )
        ''');

        // 7. Table Achats
        await db.execute('''
          CREATE TABLE achats(
            id TEXT PRIMARY KEY,
            produit_id TEXT,
            produit_nom TEXT,
            quantite INTEGER,
            prix_unitaire REAL,
            total REAL,
            fournisseur TEXT,
            date TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE categories(
              id TEXT PRIMARY KEY,
              nom TEXT,
              description TEXT
            )
          ''');
        }

        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE recharges(
              id TEXT PRIMARY KEY,
              montant REAL,
              description TEXT,
              date TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE depenses(
              id TEXT PRIMARY KEY,
              montant REAL,
              description TEXT,
              date TEXT
            )
          ''');
        }

        if (oldVersion < 5) {
          await db.execute('DROP TABLE IF EXISTS utilisateurs');
          await db.execute('''
            CREATE TABLE utilisateurs(
              id TEXT PRIMARY KEY,
              nom TEXT,
              email TEXT UNIQUE,
              mot_de_passe TEXT,
              role TEXT
            )
          ''');
        }

        if (oldVersion < 6) {
          // Migration produits
          try {
            await db.execute(
                'ALTER TABLE produits ADD COLUMN prix_gros REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE produits ADD COLUMN prix_detail REAL DEFAULT 0');
          } catch (_) {}

          // Migration ventes
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN client_nom TEXT');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN acompte REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN reste REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN remarque TEXT');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN caissier TEXT');
          } catch (_) {}
        }

        if (oldVersion < 8) {
          // Sécurité : au cas où la v6 n'aurait pas été appliquée
          try {
            await db.execute(
                'ALTER TABLE produits ADD COLUMN prix_gros REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE produits ADD COLUMN prix_detail REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN client_nom TEXT');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN acompte REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN reste REAL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN remarque TEXT');
          } catch (_) {}
          try {
            await db.execute(
                'ALTER TABLE ventes ADD COLUMN caissier TEXT');
          } catch (_) {}
        }
      },
    );
  }
}