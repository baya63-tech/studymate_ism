// lib/db/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/revision.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  // Singleton
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // Initialisation de la base de données
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);

    return await openDatabase(
      path,
      version: dbVersion,
      onCreate: _onCreate,
    );
  }

  // Création de la table au premier lancement
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableRevisions (
        $colId          INTEGER PRIMARY KEY AUTOINCREMENT,
        $colMatiere     TEXT    NOT NULL,
        $colSujet       TEXT    NOT NULL,
        $colDateRevision TEXT   NOT NULL,
        $colPriorite    TEXT    NOT NULL,
        $colEstRevise   INTEGER NOT NULL DEFAULT 0,
        $colDateCreation TEXT   NOT NULL
      )
    ''');
  }

  // ─── CRUD ────────────────────────────────────────────────────────────────────

  /// Insère une nouvelle révision et retourne son id
  Future<int> insertRevision(Revision revision) async {
    final db = await database;
    return await db.insert(
      tableRevisions,
      revision.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Retourne toutes les révisions triées par date de révision
  Future<List<Revision>> getAllRevisions() async {
    final db = await database;
    final maps = await db.query(
      tableRevisions,
      orderBy: '$colDateRevision ASC',
    );
    return maps.map((m) => Revision.fromMap(m)).toList();
  }

  /// Retourne les révisions d'une matière précise
  Future<List<Revision>> getRevisionsByMatiere(String matiere) async {
    final db = await database;
    final maps = await db.query(
      tableRevisions,
      where: '$colMatiere = ?',
      whereArgs: [matiere],
      orderBy: '$colDateRevision ASC',
    );
    return maps.map((m) => Revision.fromMap(m)).toList();
  }

  /// Met à jour une révision existante
  Future<int> updateRevision(Revision revision) async {
    final db = await database;
    return await db.update(
      tableRevisions,
      revision.toMap(),
      where: '$colId = ?',
      whereArgs: [revision.id],
    );
  }

  /// Bascule l'état "révisé / non révisé"
  Future<void> toggleRevise(int id, bool estRevise) async {
    final db = await database;
    await db.update(
      tableRevisions,
      {colEstRevise: estRevise ? 1 : 0},
      where: '$colId = ?',
      whereArgs: [id],
    );
  }

  /// Supprime une révision
  Future<int> deleteRevision(int id) async {
    final db = await database;
    return await db.delete(
      tableRevisions,
      where: '$colId = ?',
      whereArgs: [id],
    );
  }

  // ─── STATS ───────────────────────────────────────────────────────────────────

  /// Liste des matières distinctes présentes dans la base
  Future<List<String>> getMatieres() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT $colMatiere FROM $tableRevisions ORDER BY $colMatiere ASC',
    );
    return result.map((r) => r[colMatiere] as String).toList();
  }

  /// Nombre total de révisions pour une matière
  Future<int> countByMatiere(String matiere) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM $tableRevisions WHERE $colMatiere = ?',
      [matiere],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Nombre de révisions terminées pour une matière
  Future<int> countRevisesByMatiere(String matiere) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM $tableRevisions '
      'WHERE $colMatiere = ? AND $colEstRevise = 1',
      [matiere],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Progression globale (toutes matières)
  Future<Map<String, int>> getProgressionGlobale() async {
    final db = await database;
    final total = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableRevisions'),
        ) ??
        0;
    final revises = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM $tableRevisions WHERE $colEstRevise = 1',
          ),
        ) ??
        0;
    return {'total': total, 'revises': revises};
  }
}
