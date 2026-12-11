import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/produk.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  static const String _dbName = 'batanghari_bites.db';
  static const int _dbVersion = 1;
  static const String tableProduk = 'produk';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProduk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        deskripsi TEXT NOT NULL
      )
    ''');

    final initialProducts = <Produk>[
      const Produk(
        nama: 'Tempoyak Asli Jambi',
        kategori: 'Sambal & Fermentasi',
        harga: 35000,
        stok: 18,
        deskripsi: 'Fermentasi durian pilihan khas Jambi dengan cita rasa gurih asam.',
      ),
      const Produk(
        nama: 'Lempok Durian',
        kategori: 'Oleh-Oleh',
        harga: 45000,
        stok: 25,
        deskripsi: 'Dodol durian legit khas Jambi yang dikemas praktis untuk oleh-oleh.',
      ),
      const Produk(
        nama: 'Kopi Liberika Tungkal',
        kategori: 'Minuman Khas',
        harga: 55000,
        stok: 14,
        deskripsi: 'Kopi liberika khas Tanjung Jabung dengan aroma nangka yang khas.',
      ),
      const Produk(
        nama: 'Madu Hutan Sialang',
        kategori: 'Kesehatan & Alam',
        harga: 85000,
        stok: 10,
        deskripsi: 'Madu hutan alami dari pohon sialang Jambi.',
      ),
    ];

    for (final item in initialProducts) {
      await db.insert(tableProduk, item.toMap());
    }
  }

  Future<List<Produk>> getAllProduk() async {
    final db = await database;
    final maps = await db.query(
      tableProduk,
      orderBy: 'id DESC',
    );
    return maps.map((map) => Produk.fromMap(map)).toList();
  }

  Future<int> insertProduk(Produk produk) async {
    final db = await database;
    return db.insert(
      tableProduk,
      produk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateProduk(Produk produk) async {
    if (produk.id == null) {
      throw ArgumentError('ID produk tidak boleh null saat memperbarui data.');
    }
    final db = await database;
    return db.update(
      tableProduk,
      produk.toMap(),
      where: 'id = ?',
      whereArgs: [produk.id],
    );
  }

  Future<int> deleteProduk(int id) async {
    final db = await database;
    return db.delete(
      tableProduk,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}