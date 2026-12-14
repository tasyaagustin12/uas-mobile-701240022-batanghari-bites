import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../db/database_helper.dart';
import '../models/produk.dart';

String formatTanggalIndo(String? isoString) {
  if (isoString == null || isoString.isEmpty) return '-';
  final dt = DateTime.tryParse(isoString)?.toLocal();
  if (dt == null) return isoString;

  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final jam = dt.hour.toString().padLeft(2, '0');
  final menit = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${bulan[dt.month - 1]} ${dt.year}, $jam:$menit';
}

const List<Produk> _produkFallbackWeb = [
  Produk(
    id: 1,
    nama: 'Paket Dapur Durian (2 Produk)',
    kategori: 'Paket Hemat',
    harga: 120000,
    stok: 996,
    deskripsi:
        'Kombinasi hemat dan lengkap olahan durian autentik khas Jambi untuk stok dapur dan lauk',
    gambarAsset: 'assets/images/Hantaran Rasa Jambi.png',
  ),
  Produk(
    id: 2,
    nama: 'Paket Santai Sore Kerinci (3 Produk)',
    kategori: 'Paket Hemat',
    harga: 85000,
    stok: 1000,
    deskripsi:
        'Paduan istimewa camilan gurih, dodol legit, dan seduhan teh aromatik khas lereng Gunung Kerinci',
    gambarAsset: 'assets/images/Produk Camilan.png',
  ),
  Produk(
    id: 3,
    nama: 'Paket Oleh-Oleh Lengkap Batanghari (Hampers)',
    kategori: 'Paket Hemat',
    harga: 135000,
    stok: 1000,
    deskripsi:
        'Bingkisan kurasi oleh-oleh autentik khas Jambi paling favorit dalam satu kemasan gift box',
    gambarAsset: 'assets/images/Hampers Khas Jambi.png',
  ),
  Produk(
    id: 4,
    nama: 'Keripik Kentang',
    kategori: 'Dodol & Camilan',
    harga: 25000,
    stok: 1000,
    deskripsi:
        'Keripik kentang renyah berbahan dasar kentang merah segar pilihan dari lereng Gunung Kerinci.',
    gambarAsset: 'assets/images/Keripik Kentang.png',
  ),
  Produk(
    id: 5,
    nama: 'Kemplang Ikan',
    kategori: 'Dodol & Camilan',
    harga: 20000,
    stok: 1000,
    deskripsi:
        'Kerupuk kemplang khas perairan Sungai Batanghari dengan rasa gurih renyah dan aroma ikan yang khas.',
    gambarAsset: 'assets/images/Kemplang Ikan.png',
  ),
  Produk(
    id: 6,
    nama: 'Dodol Kentang',
    kategori: 'Dodol & Camilan',
    harga: 30000,
    stok: 1000,
    deskripsi:
        'Oleh-oleh khas dataran tinggi Kayu Aro, Kerinci, dengan cita rasa manis legit yang unik dan tekstur lembut.',
    gambarAsset: 'assets/images/Dodol Kentang.png',
  ),
  Produk(
    id: 7,
    nama: 'Dodol Nanas',
    kategori: 'Dodol & Camilan',
    harga: 30000,
    stok: 1000,
    deskripsi:
        'Camilan manis legit khas Tangkit Baru, Jambi, yang terbuat dari buah nanas segar pilihan.',
    gambarAsset: 'assets/images/Dodol Nanas.png',
  ),
  Produk(
    id: 8,
    nama: 'Lempok Durian',
    kategori: 'Dodol & Camilan',
    harga: 55000,
    stok: 1000,
    deskripsi:
        'Dodol durian murni autentik khas Jambi dengan tekstur kenyal legit dan keharuman durian yang memikat.',
    gambarAsset: 'assets/images/Lempok Durian.png',
  ),
  Produk(
    id: 9,
    nama: 'Kopi Liberika Tungkal',
    kategori: 'Minuman & Herbal',
    harga: 50000,
    stok: 1000,
    deskripsi:
        'Kopi varietas unik khas pesisir Tanjung Jabung Barat yang tumbuh subur di lahan gambut Jambi.',
    gambarAsset: 'assets/images/Kopi Liberika Tungkal.png',
  ),
  Produk(
    id: 10,
    nama: 'Madu Hutan Sialang',
    kategori: 'Minuman & Herbal',
    harga: 70000,
    stok: 1000,
    deskripsi:
        'Madu mentah alami (raw honey) murni hasil unduhan lebah hutan liar (Apis dorsata) dari pohon sialang.',
    gambarAsset: 'assets/images/Madu Hutan Sialang.png',
  ),
  Produk(
    id: 11,
    nama: 'Teh Hitam Kayu Aro',
    kategori: 'Minuman & Herbal',
    harga: 35000,
    stok: 1000,
    deskripsi:
        'Teh hitam pilihan dari perkebunan Kayu Aro, Kerinci, dengan aroma segar dan rasa menenangkan.',
    gambarAsset: 'assets/images/Teh Hitam Kayu Aro.png',
  ),
  Produk(
    id: 12,
    nama: 'Tempoyak Asli Jambi',
    kategori: 'Olahan Durian',
    harga: 35000,
    stok: 1000,
    deskripsi:
        'Fermentasi durian pilihan khas Jambi dengan cita rasa gurih asam untuk pelengkap masakan.',
    gambarAsset: 'assets/images/Tempoyak Murni.png',
  ),
  Produk(
    id: 13,
    nama: 'Sambal Tempoyak Ikan Patin',
    kategori: 'Olahan Durian',
    harga: 40000,
    stok: 1000,
    deskripsi:
        'Olahan tempoyak khas Jambi yang nikmat dipadukan dengan cita rasa gurih pedas.',
    gambarAsset: 'assets/images/Sambal Tempoyak.png',
  ),
];

class KeranjangItem {
  final Produk produk;
  int jumlah;

  KeranjangItem({
    required this.produk,
    this.jumlah = 1,
  });

  int get subtotal => produk.harga * jumlah;
}

class PesananDetailItem {
  final String nama;
  final int harga;
  final int jumlah;
  final int subtotal;

  const PesananDetailItem({
    required this.nama,
    required this.harga,
    required this.jumlah,
    required this.subtotal,
  });

  factory PesananDetailItem.fromJson(Map<String, dynamic> map) {
    final hargaVal = (map['harga'] as int?) ?? 0;
    final jumlahVal = (map['jumlah'] as int?) ?? 1;
    final subtotalVal = (map['subtotal'] as int?) ?? (hargaVal * jumlahVal);
    return PesananDetailItem(
      nama: (map['nama'] as String?) ?? '-',
      harga: hargaVal,
      jumlah: jumlahVal,
      subtotal: subtotalVal,
    );
  }
}

class PesananItem {
  final int? id;
  final String kode;
  final String tanggalIso;
  final String? selesaiSejakIso;
  final int jumlahItem;
  final int totalBayar;
  final String namaPenerima;
  final String noHp;
  final String alamat;
  final String status;
  final List<PesananDetailItem> detailItems;

  const PesananItem({
    this.id,
    required this.kode,
    required this.tanggalIso,
    this.selesaiSejakIso,
    required this.jumlahItem,
    required this.totalBayar,
    required this.namaPenerima,
    required this.noHp,
    required this.alamat,
    this.status = 'Diproses',
    this.detailItems = const [],
  });

  PesananItem copyWith({
    int? id,
    String? kode,
    String? tanggalIso,
    String? selesaiSejakIso,
    int? jumlahItem,
    int? totalBayar,
    String? namaPenerima,
    String? noHp,
    String? alamat,
    String? status,
    List<PesananDetailItem>? detailItems,
  }) {
    return PesananItem(
      id: id ?? this.id,
      kode: kode ?? this.kode,
      tanggalIso: tanggalIso ?? this.tanggalIso,
      selesaiSejakIso: selesaiSejakIso ?? this.selesaiSejakIso,
      jumlahItem: jumlahItem ?? this.jumlahItem,
      totalBayar: totalBayar ?? this.totalBayar,
      namaPenerima: namaPenerima ?? this.namaPenerima,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      status: status ?? this.status,
      detailItems: detailItems ?? this.detailItems,
    );
  }

  String get tanggal => '${formatTanggalIndo(tanggalIso)} · $jumlahItem item';

  String? get statusBerikutnya {
    switch (status) {
      case 'Diproses':
        return 'Dikirim';
      case 'Dikirim':
        return 'Sampai';
      case 'Sampai':
        return 'Selesai';
      default:
        return null;
    }
  }
}

class ProdukProvider extends ChangeNotifier {
  static const String _tabelPesanan = 'pesanan';
  static const String _tabelKeranjang = 'keranjang';

  static const Duration durasiNaikStatus = Duration(minutes: 1);
  static const Duration durasiHilangSetelahSelesai = Duration(minutes: 5);

  static const List<String> urutanStatusPesanan = [
    'Diproses',
    'Dikirim',
    'Sampai',
    'Selesai',
  ];

  final DatabaseHelper _dbHelper;
  Timer? _timerStatus;

  ProdukProvider({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance {
    _timerStatus = Timer.periodic(const Duration(seconds: 10), (_) {
      _prosesOtomatisPesanan();
    });
  }

  List<Produk> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  final List<KeranjangItem> _keranjang = [];
  final List<PesananItem> _riwayatPesanan = [];

  List<Produk> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _items.isEmpty;

  List<KeranjangItem> get keranjang => List.unmodifiable(_keranjang);
  int get totalItemKeranjang =>
      _keranjang.fold<int>(0, (sum, entry) => sum + entry.jumlah);
  int get totalHargaKeranjang =>
      _keranjang.fold<int>(0, (sum, entry) => sum + entry.subtotal);

  List<PesananItem> get riwayatPesanan => List.unmodifiable(_riwayatPesanan);

  @override
  void dispose() {
    _timerStatus?.cancel();
    super.dispose();
  }

  Future<Database> _siapkanTabelPesanan() async {
    final db = await _dbHelper.database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tabelPesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_pesanan TEXT NOT NULL,
        nama_penerima TEXT NOT NULL,
        no_hp TEXT NOT NULL,
        alamat TEXT NOT NULL,
        catatan TEXT NOT NULL,
        total_harga INTEGER NOT NULL,
        status TEXT NOT NULL,
        tanggal_iso TEXT NOT NULL,
        selesai_sejak_iso TEXT,
        items_json TEXT NOT NULL
      )
    ''');
    try {
      await db.execute(
        'ALTER TABLE $_tabelPesanan ADD COLUMN selesai_sejak_iso TEXT',
      );
    } catch (_) {}
    return db;
  }

  Future<Database> _siapkanTabelKeranjang() async {
    final db = await _dbHelper.database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tabelKeranjang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        produk_id INTEGER,
        nama_produk TEXT NOT NULL,
        jumlah INTEGER NOT NULL
      )
    ''');
    return db;
  }

  Future<void> _simpanKeranjangKeDb() async {
    try {
      final db = await _siapkanTabelKeranjang();
      await db.delete(_tabelKeranjang);
      for (final entry in _keranjang) {
        await db.insert(_tabelKeranjang, {
          'produk_id': entry.produk.id,
          'nama_produk': entry.produk.nama,
          'jumlah': entry.jumlah,
        });
      }
    } catch (_) {}
  }

  Future<void> muatKeranjang() async {
    try {
      final db = await _siapkanTabelKeranjang();
      final rows = await db.query(_tabelKeranjang, orderBy: 'id ASC');
      _keranjang.clear();

      for (final row in rows) {
        final produkId = row['produk_id'] as int?;
        final namaProduk = (row['nama_produk'] as String?) ?? '';
        final jumlahSimpan = (row['jumlah'] as int?) ?? 1;

        Produk? cocok;
        for (final p in _items) {
          if ((produkId != null && p.id == produkId) || p.nama == namaProduk) {
            cocok = p;
            break;
          }
        }

        if (cocok != null && cocok.stok > 0 && jumlahSimpan > 0) {
          _keranjang.add(
            KeranjangItem(
              produk: cocok,
              jumlah: jumlahSimpan.clamp(1, cocok.stok),
            ),
          );
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _prosesOtomatisPesanan() async {
    if (_riwayatPesanan.isEmpty) return;
    final sekarang = DateTime.now();
    bool adaPerubahan = false;
    final List<PesananItem> sisaPesanan = [];

    for (final p in _riwayatPesanan) {
      if (p.status == 'Selesai') {
        final selesaiDt = DateTime.tryParse(p.selesaiSejakIso ?? '') ??
            DateTime.tryParse(p.tanggalIso);
        if (selesaiDt != null &&
            sekarang.difference(selesaiDt) >= durasiHilangSetelahSelesai) {
          adaPerubahan = true;
          try {
            if (p.id != null) {
              final db = await _siapkanTabelPesanan();
              await db.delete(
                _tabelPesanan,
                where: 'id = ?',
                whereArgs: [p.id],
              );
            }
          } catch (_) {}
          continue;
        }
        sisaPesanan.add(p);
        continue;
      }

      final dibuatDt = DateTime.tryParse(p.tanggalIso);
      if (dibuatDt == null) {
        sisaPesanan.add(p);
        continue;
      }

      final lewatMenit = sekarang.difference(dibuatDt).inMinutes;
      final targetIndex = lewatMenit.clamp(0, urutanStatusPesanan.length - 1);
      final currentIndex = urutanStatusPesanan.indexOf(p.status);

      if (targetIndex > currentIndex && currentIndex >= 0) {
        final statusBaru = urutanStatusPesanan[targetIndex];
        final selesaiIso = statusBaru == 'Selesai'
            ? (p.selesaiSejakIso ??
                dibuatDt
                    .add(durasiNaikStatus * (urutanStatusPesanan.length - 1))
                    .toIso8601String())
            : p.selesaiSejakIso;

        final updated = p.copyWith(
          status: statusBaru,
          selesaiSejakIso: selesaiIso,
        );
        sisaPesanan.add(updated);
        adaPerubahan = true;

        try {
          if (p.id != null) {
            final db = await _siapkanTabelPesanan();
            await db.update(
              _tabelPesanan,
              {
                'status': statusBaru,
                'selesai_sejak_iso': selesaiIso,
              },
              where: 'id = ?',
              whereArgs: [p.id],
            );
          }
        } catch (_) {}
      } else {
        sisaPesanan.add(p);
      }
    }

    if (adaPerubahan) {
      _riwayatPesanan
        ..clear()
        ..addAll(sisaPesanan);
      notifyListeners();
    }
  }

  Future<void> muatRiwayatPesanan() async {
    try {
      final db = await _siapkanTabelPesanan();
      final rows = await db.query(
        _tabelPesanan,
        orderBy: 'id DESC',
      );

      _riwayatPesanan
        ..clear()
        ..addAll(
          rows.map((row) {
            final rawJson = (row['items_json'] as String?) ?? '[]';
            final List<PesananDetailItem> parsedDetails = [];
            int qtyFromJson = 0;

            try {
              final decoded = jsonDecode(rawJson);
              if (decoded is List) {
                for (final item in decoded) {
                  if (item is Map) {
                    final detail = PesananDetailItem.fromJson(
                      Map<String, dynamic>.from(item),
                    );
                    parsedDetails.add(detail);
                    qtyFromJson += detail.jumlah;
                  }
                }
              }
            } catch (_) {
              qtyFromJson = 0;
            }

            return PesananItem(
              id: row['id'] as int?,
              kode: (row['kode_pesanan'] as String?) ?? '-',
              tanggalIso: (row['tanggal_iso'] as String?) ?? '',
              selesaiSejakIso: row['selesai_sejak_iso'] as String?,
              jumlahItem: qtyFromJson > 0 ? qtyFromJson : 1,
              totalBayar: (row['total_harga'] as int?) ?? 0,
              namaPenerima: (row['nama_penerima'] as String?) ?? '',
              noHp: (row['no_hp'] as String?) ?? '',
              alamat: (row['alamat'] as String?) ?? '',
              status: (row['status'] as String?) ?? 'Diproses',
              detailItems: parsedDetails,
            );
          }),
        );
      notifyListeners();
      await _prosesOtomatisPesanan();
    } catch (_) {}
  }

  Future<void> muatProduk() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _dbHelper.getAllProduk();
      _items = loaded.isNotEmpty
          ? loaded
          : List<Produk>.from(_produkFallbackWeb);
    } catch (_) {
      _items = List<Produk>.from(_produkFallbackWeb);
    }

    await muatKeranjang();
    await muatRiwayatPesanan();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> tambahProduk(Produk produk) async {
    _errorMessage = null;
    try {
      await _dbHelper.insertProduk(produk);
      await muatProduk();
      return true;
    } catch (_) {
      _items = [produk, ..._items];
      notifyListeners();
      return true;
    }
  }

  Future<bool> ubahProduk(Produk produk) async {
    _errorMessage = null;
    try {
      await _dbHelper.updateProduk(produk);
      await muatProduk();
      return true;
    } catch (_) {
      final idx = _items.indexWhere(
        (item) =>
            (produk.id != null && item.id == produk.id) ||
            item.nama == produk.nama,
      );
      if (idx >= 0) {
        _items[idx] = produk;
        notifyListeners();
      }
      return true;
    }
  }

  Future<bool> hapusProduk(int id) async {
    _errorMessage = null;
    try {
      await _dbHelper.deleteProduk(id);
      _keranjang.removeWhere((item) => item.produk.id == id);
      await _simpanKeranjangKeDb();
      await muatProduk();
      return true;
    } catch (_) {
      _items.removeWhere((item) => item.id == id);
      _keranjang.removeWhere((item) => item.produk.id == id);
      notifyListeners();
      return true;
    }
  }

  void tambahKeKeranjang(Produk produk, {int jumlah = 1}) {
    if (jumlah <= 0 || produk.stok <= 0) return;

    final idx = _keranjang.indexWhere(
      (entry) =>
          (produk.id != null && entry.produk.id == produk.id) ||
          entry.produk.nama == produk.nama,
    );

    if (idx >= 0) {
      final batas = produk.stok;
      final nextJumlah = (_keranjang[idx].jumlah + jumlah).clamp(1, batas);
      _keranjang[idx] = KeranjangItem(produk: produk, jumlah: nextJumlah);
    } else {
      _keranjang.add(
        KeranjangItem(
          produk: produk,
          jumlah: jumlah.clamp(1, produk.stok),
        ),
      );
    }
    notifyListeners();
    _simpanKeranjangKeDb();
  }

  void ubahJumlahKeranjang(int index, int delta) {
    if (index < 0 || index >= _keranjang.length) return;
    final current = _keranjang[index];
    final next = current.jumlah + delta;
    if (next <= 0) {
      _keranjang.removeAt(index);
    } else {
      current.jumlah = next.clamp(1, current.produk.stok);
    }
    notifyListeners();
    _simpanKeranjangKeDb();
  }

  Future<bool> buatPesanan({
    required String namaPenerima,
    required String noHp,
    required String alamat,
  }) async {
    if (_keranjang.isEmpty) return false;

    final totalQty = totalItemKeranjang;
    final totalBayar = totalHargaKeranjang;
    final nomorUrut = (_riwayatPesanan.length + 1).toString().padLeft(3, '0');
    final waktuSekarangIso = DateTime.now().toIso8601String();
    final itemsPayload = _keranjang
        .map(
          (entry) => <String, dynamic>{
            'nama': entry.produk.nama,
            'harga': entry.produk.harga,
            'jumlah': entry.jumlah,
            'subtotal': entry.subtotal,
          },
        )
        .toList();

    bool dbBerhasil = true;
    try {
      for (final entry in _keranjang) {
        final stokBaru = (entry.produk.stok - entry.jumlah).clamp(0, 999999);
        if (entry.produk.id != null) {
          await _dbHelper.updateProduk(entry.produk.copyWith(stok: stokBaru));
        }
      }

      final db = await _siapkanTabelPesanan();
      await db.insert(
        _tabelPesanan,
        {
          'kode_pesanan': 'Pesanan #$nomorUrut',
          'nama_penerima': namaPenerima,
          'no_hp': noHp,
          'alamat': alamat,
          'catatan': '',
          'total_harga': totalBayar,
          'status': 'Diproses',
          'tanggal_iso': waktuSekarangIso,
          'selesai_sejak_iso': null,
          'items_json': jsonEncode(itemsPayload),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {
      dbBerhasil = false;
    }

    if (!dbBerhasil) {
      for (final entry in _keranjang) {
        final idx = _items.indexWhere(
          (p) =>
              (entry.produk.id != null && p.id == entry.produk.id) ||
              p.nama == entry.produk.nama,
        );
        if (idx >= 0) {
          final stokBaru = (entry.produk.stok - entry.jumlah).clamp(0, 999999);
          _items[idx] = _items[idx].copyWith(stok: stokBaru);
        }
      }
      _riwayatPesanan.insert(
        0,
        PesananItem(
          kode: 'Pesanan #$nomorUrut',
          tanggalIso: waktuSekarangIso,
          jumlahItem: totalQty,
          totalBayar: totalBayar,
          namaPenerima: namaPenerima,
          noHp: noHp,
          alamat: alamat,
          status: 'Diproses',
          detailItems: itemsPayload
              .map((e) => PesananDetailItem.fromJson(e))
              .toList(),
        ),
      );
    }

    _keranjang.clear();
    await _simpanKeranjangKeDb();
    if (dbBerhasil) {
      await muatProduk();
    } else {
      notifyListeners();
    }
    return true;
  }

  Future<bool> lanjutkanStatusPesanan(PesananItem pesanan) async {
    final nextStatus = pesanan.statusBerikutnya;
    if (nextStatus == null) return false;

    final selesaiIso =
        nextStatus == 'Selesai' ? DateTime.now().toIso8601String() : null;

    try {
      if (pesanan.id != null) {
        final db = await _siapkanTabelPesanan();
        final dataUpdate = <String, Object?>{
          'status': nextStatus,
        };
        if (selesaiIso != null) {
          dataUpdate['selesai_sejak_iso'] = selesaiIso;
        }
        await db.update(
          _tabelPesanan,
          dataUpdate,
          where: 'id = ?',
          whereArgs: [pesanan.id],
        );
        await muatRiwayatPesanan();
        return true;
      }
    } catch (_) {}

    final idx = _riwayatPesanan.indexWhere(
      (item) =>
          (pesanan.id != null && item.id == pesanan.id) ||
          (item.kode == pesanan.kode && item.tanggalIso == pesanan.tanggalIso),
    );
    if (idx >= 0) {
      _riwayatPesanan[idx] = _riwayatPesanan[idx].copyWith(
        status: nextStatus,
        selesaiSejakIso: selesaiIso ?? _riwayatPesanan[idx].selesaiSejakIso,
      );
      notifyListeners();
      return true;
    }
    return false;
  }
}