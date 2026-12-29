import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/transaksi.dart';
import '../models/user_account.dart';

/// Helper penyimpanan lokal SQLite v2 dengan isolasi data per user_email.
/// Di platform Web atau test tanpa SQLite native, otomatis memakai penyimpanan memori.
class DbHelper {
  DbHelper._();

  static final DbHelper instance = DbHelper._();
  static const String demoEmail = 'iqbal@uniku.ac.id';
  static const String _dbName = 'sakuku.db';
  static const int _dbVersion = 2;

  Database? _db;
  bool _useMemory = false;
  bool _seeded = false;

  int _nextUserId = 1;
  int _nextTrxId = 1;
  final List<UserAccount> _memUsers = [];
  final List<Transaksi> _memTrx = [];

  @visibleForTesting
  void enableMemoryModeForTest() {
    _useMemory = true;
    _db = null;
    _seeded = false;
    _nextUserId = 1;
    _nextTrxId = 1;
    _memUsers.clear();
    _memTrx.clear();
  }

  String _normEmail(String email) => email.trim().toLowerCase();

  Future<Database?> _getDb() async {
    if (kIsWeb || _useMemory) {
      _useMemory = true;
      return null;
    }
    if (_db != null) return _db;
    final dir = await getDatabasesPath();
    final dbPath = p.join(dir, _dbName);
    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE transaksi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL DEFAULT '',
            judul TEXT NOT NULL,
            nominal INTEGER NOT NULL,
            jenis TEXT NOT NULL,
            kategori TEXT NOT NULL,
            tanggal TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final cols = await db.rawQuery('PRAGMA table_info(transaksi)');
          final hasUserEmail = cols.any((c) => c['name'] == 'user_email');
          if (!hasUserEmail) {
            await db.execute(
              "ALTER TABLE transaksi ADD COLUMN user_email TEXT NOT NULL DEFAULT '$demoEmail'",
            );
          }
        }
      },
    );
    return _db;
  }

  /// Seed akun demo dan 3 transaksi contoh hanya bila akun demo belum ada.
  Future<void> seedInitialIfEmpty() async {
    final db = await _getDb();
    if (db == null) {
      if (_seeded) return;
      _seeded = true;
      final exists = _memUsers.any((u) => _normEmail(u.email) == demoEmail);
      if (!exists) {
        _memUsers.add(
          UserAccount(
            id: _nextUserId++,
            nama: 'Iqbal Viandra Putra',
            email: demoEmail,
            password: 'password123',
          ),
        );
        _seedDemoTransaksiMemory();
      }
      return;
    }

    final existingDemo = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [demoEmail],
      limit: 1,
    );
    if (existingDemo.isEmpty) {
      await db.insert('users', {
        'nama': 'Iqbal Viandra Putra',
        'email': demoEmail,
        'password': 'password123',
      });
      await db.insert('transaksi', {
        'user_email': demoEmail,
        'judul': 'Kiriman Orang Tua',
        'nominal': 1500000,
        'jenis': JenisTransaksi.pemasukan.name,
        'kategori': 'Uang Saku',
        'tanggal': '01/12/2026',
      });
      await db.insert('transaksi', {
        'user_email': demoEmail,
        'judul': 'Bayar Kos Desember',
        'nominal': 650000,
        'jenis': JenisTransaksi.pengeluaran.name,
        'kategori': 'Tempat Tinggal',
        'tanggal': '02/12/2026',
      });
      await db.insert('transaksi', {
        'user_email': demoEmail,
        'judul': 'Beli Buku Flutter',
        'nominal': 120000,
        'jenis': JenisTransaksi.pengeluaran.name,
        'kategori': 'Kuliah',
        'tanggal': '03/12/2026',
      });
    }
  }

  void _seedDemoTransaksiMemory() {
    _memTrx.addAll([
      Transaksi(
        id: _nextTrxId++,
        userEmail: demoEmail,
        judul: 'Kiriman Orang Tua',
        nominal: 1500000,
        jenis: JenisTransaksi.pemasukan,
        kategori: 'Uang Saku',
        tanggal: '01/12/2026',
      ),
      Transaksi(
        id: _nextTrxId++,
        userEmail: demoEmail,
        judul: 'Bayar Kos Desember',
        nominal: 650000,
        jenis: JenisTransaksi.pengeluaran,
        kategori: 'Tempat Tinggal',
        tanggal: '02/12/2026',
      ),
      Transaksi(
        id: _nextTrxId++,
        userEmail: demoEmail,
        judul: 'Beli Buku Flutter',
        nominal: 120000,
        jenis: JenisTransaksi.pengeluaran,
        kategori: 'Kuliah',
        tanggal: '03/12/2026',
      ),
    ]);
  }

  Future<UserAccount?> findUserByEmail(String email) async {
    final norm = _normEmail(email);
    final db = await _getDb();
    if (db == null) {
      for (final u in _memUsers) {
        if (_normEmail(u.email) == norm) return u;
      }
      return null;
    }
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [norm],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<UserAccount> insertUser(UserAccount user) async {
    final clean = UserAccount(
      nama: user.nama.trim(),
      email: _normEmail(user.email),
      password: user.password,
    );
    final db = await _getDb();
    if (db == null) {
      final created = UserAccount(
        id: _nextUserId++,
        nama: clean.nama,
        email: clean.email,
        password: clean.password,
      );
      _memUsers.add(created);
      return created;
    }
    final id = await db.insert('users', clean.toMap());
    return UserAccount(
      id: id,
      nama: clean.nama,
      email: clean.email,
      password: clean.password,
    );
  }

  Future<List<Transaksi>> getAllTransaksi(String userEmail) async {
    final norm = _normEmail(userEmail);
    if (norm.isEmpty) return [];
    final db = await _getDb();
    if (db == null) {
      return _memTrx
          .where((t) => _normEmail(t.userEmail) == norm)
          .toList()
          .reversed
          .toList();
    }
    final rows = await db.query(
      'transaksi',
      where: 'LOWER(user_email) = ?',
      whereArgs: [norm],
      orderBy: 'id DESC',
    );
    return rows.map(Transaksi.fromMap).toList();
  }

  Future<Transaksi> insertTransaksi(Transaksi trx) async {
    final clean = trx.copyWith(userEmail: _normEmail(trx.userEmail));
    final db = await _getDb();
    if (db == null) {
      final created = clean.copyWith(id: _nextTrxId++);
      _memTrx.add(created);
      return created;
    }
    final id = await db.insert('transaksi', clean.toMap());
    return clean.copyWith(id: id);
  }

  Future<int> updateTransaksi(Transaksi trx) async {
    final norm = _normEmail(trx.userEmail);
    if (trx.id == null || norm.isEmpty) return 0;
    final clean = trx.copyWith(userEmail: norm);
    final db = await _getDb();
    if (db == null) {
      final idx = _memTrx.indexWhere(
        (t) => t.id == clean.id && _normEmail(t.userEmail) == norm,
      );
      if (idx == -1) return 0;
      _memTrx[idx] = clean;
      return 1;
    }
    return db.update(
      'transaksi',
      clean.toMap(),
      where: 'id = ? AND LOWER(user_email) = ?',
      whereArgs: [clean.id, norm],
    );
  }

  Future<int> deleteTransaksi(int id, String userEmail) async {
    final norm = _normEmail(userEmail);
    if (norm.isEmpty) return 0;
    final db = await _getDb();
    if (db == null) {
      final before = _memTrx.length;
      _memTrx.removeWhere((t) => t.id == id && _normEmail(t.userEmail) == norm);
      return before - _memTrx.length;
    }
    return db.delete(
      'transaksi',
      where: 'id = ? AND LOWER(user_email) = ?',
      whereArgs: [id, norm],
    );
  }
}
