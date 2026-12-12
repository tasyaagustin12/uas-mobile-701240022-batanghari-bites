import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/produk.dart';

class KeranjangItem {
  final Produk produk;
  int jumlah;

  KeranjangItem({
    required this.produk,
    this.jumlah = 1,
  });

  int get subtotal => produk.harga * jumlah;
}

class PesananItem {
  final String kode;
  final String tanggal;
  final int jumlahItem;
  final int totalBayar;
  final String namaPenerima;
  final String noHp;
  final String alamat;
  final String status;

  const PesananItem({
    required this.kode,
    required this.tanggal,
    required this.jumlahItem,
    required this.totalBayar,
    required this.namaPenerima,
    required this.noHp,
    required this.alamat,
    this.status = 'Diproses',
  });
}

class ProdukProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper;

  ProdukProvider({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  List<Produk> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  final List<KeranjangItem> _keranjang = [];
  final List<PesananItem> _riwayatPesanan = [
    const PesananItem(
      kode: 'Pesanan #003',
      tanggal: '11 Des, 2 item',
      jumlahItem: 2,
      totalBayar: 80000,
      namaPenerima: 'Tasya',
      noHp: '081234567890',
      alamat: 'Jambi',
      status: 'Diproses',
    ),
    const PesananItem(
      kode: 'Pesanan #002',
      tanggal: '9 Des, 1 item',
      jumlahItem: 1,
      totalBayar: 45000,
      namaPenerima: 'Tasya',
      noHp: '081234567890',
      alamat: 'Jambi',
      status: 'Selesai',
    ),
  ];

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

  Future<void> muatProduk() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _dbHelper.getAllProduk();
    } catch (e) {
      _errorMessage = 'Gagal memuat data produk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> tambahProduk(Produk produk) async {
    _errorMessage = null;
    try {
      await _dbHelper.insertProduk(produk);
      await muatProduk();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> ubahProduk(Produk produk) async {
    _errorMessage = null;
    try {
      await _dbHelper.updateProduk(produk);
      await muatProduk();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusProduk(int id) async {
    _errorMessage = null;
    try {
      await _dbHelper.deleteProduk(id);
      _keranjang.removeWhere((item) => item.produk.id == id);
      await muatProduk();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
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

    for (final entry in _keranjang) {
      final stokBaru = (entry.produk.stok - entry.jumlah).clamp(0, 999999);
      if (entry.produk.id != null) {
        await _dbHelper.updateProduk(entry.produk.copyWith(stok: stokBaru));
      }
    }

    _riwayatPesanan.insert(
      0,
      PesananItem(
        kode: 'Pesanan #$nomorUrut',
        tanggal: '11 Des, $totalQty item',
        jumlahItem: totalQty,
        totalBayar: totalBayar,
        namaPenerima: namaPenerima,
        noHp: noHp,
        alamat: alamat,
        status: 'Diproses',
      ),
    );

    _keranjang.clear();
    await muatProduk();
    notifyListeners();
    return true;
  }
}