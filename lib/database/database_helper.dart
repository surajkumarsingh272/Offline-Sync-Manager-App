import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post_model.dart';

class DatabaseHelper {

  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {

    final path = join(await getDatabasesPath(), 'posts.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE posts(
            id INTEGER PRIMARY KEY,
            title TEXT,
            body TEXT,
            lastUpdated TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertOrUpdate(PostModel post) async {
    final db = await database;

    await db.insert(
      'posts',
      post.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PostModel>> getPosts() async {
    final db = await database;
    final result = await db.query('posts');

    return result.map((e) => PostModel.fromMap(e)).toList();
  }

  Future<void> clearDB() async {
    final db = await database;
    await db.delete('posts');
  }
}
