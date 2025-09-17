import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'user.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), "users.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            address TEXT,
            imagePath TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertUser(User user) async {
    final dbClient = await db;
    return await dbClient.insert("users", user.toMap());
  }

  Future<List<User>> getUsers() async {
    final dbClient = await db;
    final res = await dbClient.query("users");
    return res.map((e) => User.fromMap(e)).toList();
  }

  Future<int> deleteUser(int id) async {
    final dbClient = await db;
    return await dbClient.delete("users", where: "id = ?", whereArgs: [id]);
  }
}
