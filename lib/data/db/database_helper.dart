import 'dart:async';
import 'package:sqflite/sqflite.dart';
import '../models/edit_frame_model.dart';
import '../models/project_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("photobooth.db");
    return _database!;
  }

  void debugTables() async {
    final db = await database;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );
    print("📌 TABLES: $tables");
  }

  // Init DB
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = "$dbPath/$filePath";

    return await openDatabase(
      path,
      version: 4, // ⬅⬅⬅ NAIKKAN VERSION KE 4
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // MIGRATION
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print("🔥 Running migration: old=$oldVersion new=$newVersion");

    // upgrade ke v3 (yang lama)
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE projects ADD COLUMN canvas_width REAL DEFAULT 600",
      );
      await db.execute(
        "ALTER TABLE projects ADD COLUMN canvas_height REAL DEFAULT 800",
      );
      await db.execute(
        "ALTER TABLE projects ADD COLUMN canvas_color INTEGER DEFAULT 0xFFFFFFFF",
      );
      await db.execute("ALTER TABLE projects ADD COLUMN slots TEXT");

      await db.execute(
        "ALTER TABLE projects ADD COLUMN camera_shots INTEGER DEFAULT 1",
      );
      await db.execute(
        "ALTER TABLE projects ADD COLUMN camera_timer INTEGER DEFAULT 3",
      );
      await db.execute(
        "ALTER TABLE projects ADD COLUMN camera_delay INTEGER DEFAULT 1",
      );

      await db.execute('''
        CREATE TABLE IF NOT EXISTS edit_frame (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          project_id INTEGER NOT NULL,
          canvas_width REAL NOT NULL,
          canvas_height REAL NOT NULL,
          canvas_color INTEGER NOT NULL,
          slots TEXT,
          frame_path TEXT,
          FOREIGN KEY(project_id) REFERENCES projects(id) ON DELETE CASCADE
        )
      ''');

      print("✅ Migration to version 3 completed!");
    }

    // upgrade ke v4 → tambah final_photos & final_frame_path
    if (oldVersion < 4) {
      await db.execute("ALTER TABLE projects ADD COLUMN final_photos TEXT");
      await db.execute("ALTER TABLE projects ADD COLUMN final_frame_path TEXT");

      print("✅ Migration to version 4 completed!");
    }
  }

  // CREATE TABLES (untuk install baru)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        shots INTEGER,
        timer INTEGER,
        delay INTEGER,
        frame_path TEXT,
        layout TEXT,
        created_at TEXT,
        camera_shots INTEGER,
        camera_timer INTEGER,
        camera_delay INTEGER,
        canvas_width REAL,
        canvas_height REAL,
        canvas_color INTEGER,
        slots TEXT,
        final_photos TEXT,
        final_frame_path TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE edit_frame (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL,
        canvas_width REAL NOT NULL,
        canvas_height REAL NOT NULL,
        canvas_color INTEGER NOT NULL,
        slots TEXT,
        frame_path TEXT,
        FOREIGN KEY(project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');
  }

  // ======================
  // CRUD PROJECTS
  // ======================
  Future<int> insertProject(ProjectModel project) async {
    final db = await instance.database;
    return await db.insert('projects', project.toMap());
  }

  Future<List<ProjectModel>> getProjects() async {
    final db = await instance.database;
    final result = await db.query('projects', orderBy: 'id DESC');
    return result.map((map) => ProjectModel.fromMap(map)).toList();
  }

  Future<ProjectModel?> getProjectById(int id) async {
    final db = await instance.database;
    final result = await db.query('projects', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return ProjectModel.fromMap(result.first);
    return null;
  }

  Future<int> updateProject(ProjectModel project) async {
    final db = await instance.database;
    return await db.update(
      'projects',
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  Future<int> deleteProject(int id) async {
    final db = await instance.database;
    return await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearProjects() async {
    final db = await instance.database;
    return await db.delete('projects');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  // ======================
  // CRUD EDIT FRAME
  // ======================
  Future<int> saveEditFrame(EditFrameModel model) async {
    final db = await database;

    if (model.id == null) {
      return await db.insert("edit_frame", model.toMap());
    } else {
      return await db.update(
        "edit_frame",
        model.toMap(),
        where: "id = ?",
        whereArgs: [model.id],
      );
    }
  }

  Future<EditFrameModel?> getEditFrameByProject(int projectId) async {
    final db = await database;
    final res = await db.query(
      "edit_frame",
      where: "project_id = ?",
      whereArgs: [projectId],
    );
    if (res.isNotEmpty) return EditFrameModel.fromMap(res.first);
    return null;
  }

  Future<int> insertEditFrame(EditFrameModel model) async {
    final db = await instance.database;
    return await db.insert("edit_frame", model.toMap());
  }

  Future<EditFrameModel?> getEditFrame(int projectId) async {
    final db = await instance.database;
    final result = await db.query(
      "edit_frame",
      where: "project_id = ?",
      whereArgs: [projectId],
    );
    if (result.isNotEmpty) return EditFrameModel.fromMap(result.first);
    return null;
  }

  Future<int> updateEditFrame(EditFrameModel model) async {
    final db = await instance.database;
    return await db.update(
      "edit_frame",
      model.toMap(),
      where: "project_id = ?",
      whereArgs: [model.projectId],
    );
  }
}
