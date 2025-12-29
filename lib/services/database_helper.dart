// File: lib/services/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/article_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  final String _tableName = 'saved_articles';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'news_app.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        url TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        urlToImage TEXT,
        sourceName TEXT,
        publishedAt TEXT
      )
    ''');
  }

  Future<void> saveArticle(Article article) async {
    final db = await database;
    await db.insert(_tableName, article.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteArticle(String url) async {
    final db = await database;
    await db.delete(_tableName, where: 'url = ?', whereArgs: [url]);
  }

  Future<List<Article>> getSavedArticles() async {
    final db = await database;
    final maps = await db.query(_tableName);
    return List.generate(maps.length, (i) => Article.fromMap(maps[i]));
  }

  Future<bool> isArticleSaved(String url) async {
    final db = await database;
    final maps = await db.query(_tableName, where: 'url = ?', whereArgs: [url]);
    return maps.isNotEmpty;
  }
}
