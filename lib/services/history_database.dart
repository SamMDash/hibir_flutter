import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import '../models/history_entry.dart';

class HistoryDatabase {
  HistoryDatabase._();

  static final HistoryDatabase instance = HistoryDatabase._();
  sqflite.Database? _db;

  Future<sqflite.Database> get database async {
    if (_db != null) return _db!;
    _db = await _openDatabase();
    return _db!;
  }

  Future<sqflite.Database> _openDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(dir.path, 'hibir_history.db');
    return sqflite.openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE history_entries('
          'id INTEGER PRIMARY KEY AUTOINCREMENT,'
          'patient_id TEXT,'
          'module TEXT NOT NULL,'
          'calculator_id TEXT NOT NULL,'
          'title TEXT NOT NULL,'
          'summary TEXT NOT NULL,'
          'details_json TEXT,'
          'created_at INTEGER NOT NULL'
          ')',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE history_entries ADD COLUMN patient_id TEXT',
          );
        }
      },
    );
  }

  Future<int> insertEntry(HistoryEntry entry) async {
    try {
      if (entry.title.isEmpty || entry.summary.isEmpty) {
        throw ArgumentError('Title and summary cannot be empty');
      }
      
      final db = await database;
      return await db.insert(
        'history_entries',
        entry.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<HistoryEntry>> getEntriesByModule(String module) async {
    try {
      if (module.isEmpty) {
        throw ArgumentError('Module cannot be empty');
      }
      
      final db = await database;
      final rows = await db.query(
        'history_entries',
        where: 'module = ?',
        whereArgs: [module],
        orderBy: 'created_at DESC',
      );
      return rows.map(HistoryEntry.fromMap).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<HistoryEntry>> getAllEntries() async {
    try {
      final db = await database;
      final rows = await db.query('history_entries', orderBy: 'created_at DESC');
      return rows.map(HistoryEntry.fromMap).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearModule(String module) async {
    try {
      if (module.isEmpty) {
        throw ArgumentError('Module cannot be empty');
      }
      
      final db = await database;
      await db.delete(
        'history_entries',
        where: 'module = ?',
        whereArgs: [module],
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get entries by patient name/id
  Future<List<HistoryEntry>> getEntriesByPatient(String patientId) async {
    try {
      if (patientId.isEmpty) {
        throw ArgumentError('Patient ID cannot be empty');
      }
      
      final db = await database;
      final rows = await db.query(
        'history_entries',
        where: 'patient_id = ?',
        whereArgs: [patientId],
        orderBy: 'created_at DESC',
      );
      return rows.map(HistoryEntry.fromMap).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a specific entry by ID
  Future<bool> deleteEntry(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'history_entries',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result > 0;
    } catch (e) {
      rethrow;
    }
  }

  /// Get total number of entries in database
  Future<int> getTotalEntryCount() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) FROM history_entries');
      return sqflite.Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      rethrow;
    }
  }
}
