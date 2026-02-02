import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../providers/forest_provider.dart'; // For Tree model

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'timemaster_local.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        deadline TEXT,
        isCompleted INTEGER,
        priority INTEGER,
        category TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE subtasks(
        id TEXT PRIMARY KEY,
        parentId TEXT,
        title TEXT,
        deadline TEXT,
        isCompleted INTEGER,
        FOREIGN KEY(parentId) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE trees(
        id TEXT PRIMARY KEY,
        date TEXT,
        status INTEGER,
        durationMinutes INTEGER
      )
    ''');
  }

  // Task Operations
  Future<void> insertTask(Task task) async {
    final db = await database;
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    for (var sub in task.subTasks) {
      await db.insert(
        'subtasks',
        sub.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> taskMaps = await db.query('tasks');
    List<Task> tasks = [];

    for (var map in taskMaps) {
      var task = Task.fromMap(map);
      final List<Map<String, dynamic>> subTaskMaps = await db.query(
        'subtasks',
        where: 'parentId = ?',
        whereArgs: [task.id],
      );
      tasks.add(
        task.copyWith(
          subTasks: subTaskMaps.map((e) => SubTask.fromMap(e)).toList(),
        ),
      );
    }
    return tasks;
  }

  // Tree Operations
  Future<void> insertTree(Tree tree) async {
    final db = await database;
    await db.insert(
      'trees',
      tree.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Tree>> getTrees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'trees',
      orderBy: "date DESC",
    );
    return maps.map((e) => Tree.fromMap(e)).toList();
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    // Simplistic subtask update: delete all and re-insert (for now)
    // In production, sync properly
    await db.delete('subtasks', where: 'parentId = ?', whereArgs: [task.id]);
    for (var sub in task.subTasks) {
      await db.insert('subtasks', sub.toMap());
    }
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await db.delete('subtasks', where: 'parentId = ?', whereArgs: [id]);
  }
}
