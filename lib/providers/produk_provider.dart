import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/produk.dart';

class ProdukProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper;

  ProdukProvider({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  List<Produk> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Produk> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _items.isEmpty;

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
      await muatProduk();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }
}