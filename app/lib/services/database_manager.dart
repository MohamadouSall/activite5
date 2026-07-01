import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseManager {
  static final DatabaseManager instance = DatabaseManager._instance();

  DatabaseManager._instance();

  Database? _db;

  final String redacteurTable = "redacteur_table";
  final String sId = "id";
  final String sNom = "nom";
  final String sPrenom = "prenom";
  final String sEmail = "email";

  Future<Database?> get db async {
    _db ??= await initDb();
    return _db;
  }

  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "redacteur.db");
    //await deleteDatabase(path); // forcer supprimer

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $redacteurTable(
            $sId INTEGER PRIMARY KEY AUTOINCREMENT,
            $sNom TEXT,
            $sPrenom TEXT,
            $sEmail TEXT
          )
        ''');
      },
    );
  }

  Future<List<Map<String, dynamic>>> getAllRedacteur() async {
    final db = await this.db;
    return await db!.query(redacteurTable);
  }

  Future<int> insertRedacteur(Map<String, dynamic> redacteur) async {
    final db = await this.db;
    return await db!.insert(redacteurTable, redacteur);
  }

  Future<int> updateRedacteur(Map<String, dynamic> redacteur) async {
    final db = await this.db;

    return await db!.update(
      redacteurTable,
      redacteur,
      where: '$sId = ?',
      whereArgs: [redacteur[sId]],
    );
  }

  Future<int> deleteRedacteur(int id) async {
    final db = await this.db;

    return await db!.delete(redacteurTable, where: '$sId = ?', whereArgs: [id]);
  }
}
