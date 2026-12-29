import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/txn.dart';

/// All SQL lives here. Values are always passed as parameters (?).
class DbHelper {
  DbHelper._();
  static final instance = DbHelper._();
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async => openDatabase(
        join(await getDatabasesPath(), 'expense_tracker.db'),
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE users(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              password_hash TEXT NOT NULL)''');
          await db.execute('''
            CREATE TABLE transactions(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id INTEGER NOT NULL REFERENCES users(id),
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              category TEXT NOT NULL,
              type TEXT NOT NULL,
              date TEXT NOT NULL,
              description TEXT)''');
        },
      );

  Future<int> insertUser(String name, String email, String hash) async =>
      (await database).insert(
          'users', {'name': name, 'email': email, 'password_hash': hash});

  Future<Map<String, Object?>?> findUser(String column, Object value) async {
    assert(column == 'id' || column == 'email');
    final rows = await (await database)
        .query('users', where: '$column = ?', whereArgs: [value]);
    return rows.isEmpty ? null : rows.first;
  }

  /// Inserts a new transaction, or updates it if it already has an id.
  Future<void> saveTxn(Txn t) async {
    final db = await database;
    if (t.id == null) {
      await db.insert('transactions', t.toMap());
    } else {
      await db.update('transactions', t.toMap(),
          where: 'id = ? AND user_id = ?', whereArgs: [t.id, t.userId]);
    }
  }

  Future<void> deleteTxn(int id, int userId) async =>
      (await database).delete('transactions',
          where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);

  /// Reads one user's transactions with optional search and filters.
  Future<List<Txn>> getTxns(int userId,
      {String search = '', String type = '', String category = ''}) async {
    final where = ['user_id = ?'];
    final args = <Object>[userId];
    if (search.trim().isNotEmpty) {
      // Escape % and _ so they are searched as normal characters.
      final safe = search
          .trim()
          .replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
      where.add(r"title LIKE ? ESCAPE '\'");
      args.add('%$safe%');
    }
    if (type.isNotEmpty) {
      where.add('type = ?');
      args.add(type);
    }
    if (category.isNotEmpty) {
      where.add('category = ?');
      args.add(category);
    }
    final rows = await (await database).query('transactions',
        where: where.join(' AND '),
        whereArgs: args,
        orderBy: 'date DESC, id DESC');
    return rows.map(Txn.fromMap).toList();
  }
}
