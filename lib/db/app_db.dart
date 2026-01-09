import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';
import '../models/favorite.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'culturamy.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bookings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userName TEXT,
            title TEXT,
            participants INTEGER,
            dateIso TEXT,
            tourGuide INTEGER,
            transport INTEGER,
            meal INTEGER,
            total INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT UNIQUE,
            location TEXT,
            price TEXT,
            image TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // kalau DB lama tak ada userName, tambah column
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE bookings ADD COLUMN userName TEXT");
        }
      },
    );
  }

  // ---------------- BOOKINGS ----------------

  Future<int> insertBooking(Booking b) async {
    final db = await database;
    return db.insert(
      'bookings',
      b.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ✅ semua booking (tak ikut user)
  Future<List<Booking>> getBookings() async {
    final db = await database;
    final rows = await db.query('bookings', orderBy: 'id DESC');
    return rows.map((e) => Booking.fromMap(e)).toList();
  }

  Future<int> deleteBooking(int id) async {
    final db = await database;
    return db.delete('bookings', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateBooking(Booking b) async {
    final db = await database;
    return db.update(
      'bookings',
      b.toMap(),
      where: 'id = ?',
      whereArgs: [b.id],
    );
  }

  // ---------------- FAVORITES ----------------

  Future<int> addFavorite(FavoriteItem f) async {
    final db = await database;
    return db.insert(
      'favorites',
      f.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FavoriteItem>> getFavorites() async {
    final db = await database;
    final rows = await db.query('favorites', orderBy: 'id DESC');
    return rows.map((e) => FavoriteItem.fromMap(e)).toList();
  }

  Future<int> removeFavoriteByTitle(String title) async {
    final db = await database;
    return db.delete('favorites', where: 'title = ?', whereArgs: [title]);
  }
}
