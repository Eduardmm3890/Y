import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:y/app_config.dart';
import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';

class DB{
  static final DB instance = DB._instance();
  static Database? _database;

  DB._instance();

  Future<Database> get db async{
    _database ??= await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, AppConfig.dbName);

    return await openDatabase(path, version: AppConfig.dbVersion, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async{
    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY,
        username TEXT,
        email TEXT,
        password TEXT,
      )
    ''');

    await db.execute('''
      CREATE TABLE profiles (
        user_id INTEGER PRIMARY KEY,
        profile_image TEXT,
        profile_banner TEXT,
        FOREIGN KEY (user_id) REFERENCES users(user_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE posts (
        user_id INTEGER NOT NULL,
        post_id INTEGER PRIMARY KEY,
        asoc_post_id INTEGER,
        tittle TEXT NOT NULL,
        content TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(user_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE content (
        post_id INTEGER PRIMARY KEY,
        url TEXT,
        FOREIGN KEY (post_id) REFERENCES posts(post_id)
      )
    ''');
  }

  Future<int> insertUser(User user) async{
    Database db = await instance.db;
    return await db.insert('users', user.toMap());
  }

  Future<int> updateUser(User user) async{
    Database db = await instance.db;
    return await db.update('users', user.toMap(), where: 'user_id = ?', whereArgs: [user.id]);
  }

  Future<int> eraseUser(User user) async{
    Database db = await instance.db;
    return await db.delete('users', where: 'user_id = ?', whereArgs: [user.id]);
  }

  Future<List<Map<String, dynamic>>> existUser(String username, String email) async{
    Database db = await instance.db;
    return await db.query('users', where: 'username = ? OR email = ?', whereArgs: [username, email]);
  }

  Future<List<Map<String, dynamic>>> findUser(User user) async{
    Database db = await instance.db;
    return await db.query('users', where: 'user_id = ?', whereArgs: [user.id]);
  }

  Future<int> insertProfile(Profile profile) async{
    Database db = await instance.db;
    return await db.insert('profile', profile.toMap());
  }

  Future<int> updateProfile(Profile profile) async{
    Database db = await instance.db;
    return await db.update('profile', profile.toMap(), where: 'id = ?', whereArgs: [profile.id]);
  }
}