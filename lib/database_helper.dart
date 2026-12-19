import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> initDatabase() async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'goals.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            hours INTEGER NOT NULL,
            done INTEGER NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<int> insertGoal(Map goal) async {
    final db = await initDatabase();
    return db.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': (goal['done'] as bool) ? 1 : 0,
    });
  }

  static Future<List> getGoals() async {
    final db = await initDatabase();
    final rows = await db.query('goals', orderBy: 'id ASC');
    return rows
        .map(
          (row) => {
            'id': row['id'] as int,
            'subject': row['subject'] as String,
            'hours': row['hours'] as int,
            'done': (row['done'] as int) == 1,
          },
        )
        .toList();
  }

  static Future<void> updateGoal(int id, bool done) async {
    final db = await initDatabase();
    await db.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteGoal(int id) async {
    final db = await initDatabase();
    await db.delete(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}