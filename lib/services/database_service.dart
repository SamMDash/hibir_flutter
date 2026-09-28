
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

import '../models/patient.dart';
import '../models/clinical_task.dart';

class DatabaseService {
  static const _databaseName = 'HibirDatabase.db';
  static const _databaseVersion = 1;

  static const tablePatients = 'patients';
  static const tableClinicalTasks = 'clinical_tasks';

  // Singleton instance
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  // Database reference
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize the database
  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // Create tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablePatients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        sex TEXT NOT NULL,
        location TEXT NOT NULL,
        diagnosis TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableClinicalTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        FOREIGN KEY (patientId) REFERENCES $tablePatients (id) ON DELETE CASCADE
      )
    ''');
  }

  // Patient methods
  Future<int> insertPatient(Patient patient) async {
    final db = await instance.database;
    return await db.insert(tablePatients, patient.toJson());
  }

  Future<List<Patient>> getAllPatients() async {
    final db = await instance.database;
    final maps = await db.query(tablePatients, orderBy: 'id DESC');
    return maps.map((json) => Patient.fromJson(json)).toList();
  }

  Future<Patient?> getPatientById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      tablePatients,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Patient.fromJson(maps.first);
  }

  Future<int> deletePatient(int patientId) async {
    final db = await instance.database;
    await db.delete(
      tableClinicalTasks,
      where: 'patientId = ?',
      whereArgs: [patientId],
    );
    return await db.delete(
      tablePatients,
      where: 'id = ?',
      whereArgs: [patientId],
    );
  }

  // ClinicalTask methods
  Future<int> insertTask(ClinicalTask task) async {
    final db = await instance.database;
    return await db.insert(tableClinicalTasks, task.toJson());
  }

  Future<List<ClinicalTask>> getTasksForPatient(int patientId) async {
    final db = await instance.database;
    final maps = await db.query(
      tableClinicalTasks,
      where: 'patientId = ?',
      whereArgs: [patientId],
      orderBy: 'dueDate ASC',
    );
    return maps.map((json) => ClinicalTask.fromJson(json)).toList();
  }

  Future<int> updateTaskStatus(int taskId, TaskStatus status) async {
    final db = await instance.database;
    return await db.update(
      tableClinicalTasks,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<int> deleteTask(int taskId) async {
    final db = await instance.database;
    return await db.delete(
      tableClinicalTasks,
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }
}