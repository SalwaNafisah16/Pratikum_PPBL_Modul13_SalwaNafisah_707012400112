import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';

class LocalDb {
  LocalDb._();
  static final instance = LocalDb._();
  Database? _database;
  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async => openDatabase(
    p.join(await getDatabasesPath(), 'sipustaka_mobile.db'),
    version: 1,
    onCreate: (db, _) async {
      await db.execute(
        'CREATE TABLE session (id INTEGER PRIMARY KEY CHECK(id=1), token TEXT, user_json TEXT)',
      );
      await db.execute(
        'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE books (id INTEGER PRIMARY KEY, judul TEXT, penulis TEXT, penerbit TEXT, tahun_terbit INTEGER, stok INTEGER, cover_url TEXT)',
      );
      await db.execute(
        'CREATE TABLE loans (id INTEGER PRIMARY KEY, book_id INTEGER, user_id INTEGER, tanggal_pinjam TEXT, tanggal_kembali TEXT, status TEXT, book_json TEXT)',
      );
      await db.execute(
        'CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT)',
      );
    },
  );

  Future<void> saveSession(String token, User user) async {
    final db = await database;
    await db.insert('session', {
      'id': 1,
      'token': token,
      'user_json': jsonEncode(user.toMap()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getToken() async =>
      (await (await database).query(
            'session',
            where: 'id=1',
          )).firstOrNull?['token']
          as String?;
  Future<User?> getUser() async {
    final rows = await (await database).query('session', where: 'id=1');
    if (rows.isEmpty || rows.first['user_json'] == null) return null;
    return User.fromJson(jsonDecode(rows.first['user_json'] as String));
  }

  Future<void> clearSession() async => (await database).delete('session');

  Future<void> cacheBooks(List<Book> books) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('books');
      for (final b in books) {
        await txn.insert(
          'books',
          b.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
    await setMeta('books_synced_at', DateTime.now().toIso8601String());
  }

  Future<List<Book>> readBooks() async =>
      (await (await database).query('books')).map(Book.fromMap).toList();
  Future<void> cacheLoans(List<Loan> loans) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('loans');
      for (final l in loans) {
        await txn.insert(
          'loans',
          l.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
    await setMeta('loans_synced_at', DateTime.now().toIso8601String());
  }

  Future<List<Loan>> readLoans() async =>
      (await (await database).query('loans')).map(Loan.fromMap).toList();
  Future<void> setSetting(String key, String value) async =>
      (await database).insert('settings', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
  Future<String?> getSetting(String key) async =>
      (await (await database).query(
            'settings',
            where: 'key=?',
            whereArgs: [key],
          )).firstOrNull?['value']
          as String?;
  Future<void> setMeta(String key, String value) async =>
      (await database).insert('metadata', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
  Future<String?> getMeta(String key) async =>
      (await (await database).query(
            'metadata',
            where: 'key=?',
            whereArgs: [key],
          )).firstOrNull?['value']
          as String?;
}
