import 'dart:convert';

class Produk {
  final int? id;
  final String nama;
  final String kategori;
  final int harga;
  final int stok;
  final String deskripsi;
  final String gambarAsset;

  const Produk({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.stok,
    this.deskripsi = '',
    String? gambarAsset,
  }) : gambarAsset = gambarAsset ?? 'assets/images/Produk Camilan Batanghari Bites.png';

  static String tebakGambarAsset(String namaProduk, String kategoriProduk) {
    final n = namaProduk.toLowerCase();
    final k = kategoriProduk.toLowerCase();

    if (n.contains('sambal') && n.contains('tempoyak')) {
      return 'assets/images/Sambal Tempoyak Durian Batanghari Bites.png';
    }
    if (n.contains('tempoyak')) {
      return 'assets/images/Tempoyak Murni.png';
    }
    if (n.contains('madu')) {
      return 'assets/images/Madu Hutan Sialang Jambi Alami.png';
    }
    if (n.contains('teh') || n.contains('kayu aro')) {
      return 'assets/images/Teh Hitam Kayu Aro di Perkebunan Pagi.png';
    }
    if (n.contains('kopi') || n.contains('liberika')) {
      return 'assets/images/Kopi Liberika Hangat.png';
    }
    if (n.contains('keripik') || n.contains('kentang')) {
      return 'assets/images/Keripik Kentang.png';
    }
    if (n.contains('kemplang')) {
      return 'assets/images/Kemplang Ikan.png';
    }
    if (n.contains('dodol') && n.contains('nanas')) {
      return 'assets/images/Dodol Nanas.png';
    }
    if (n.contains('dodol')) {
      return 'assets/images/Dodol Kentang.png';
    }
    if (n.contains('lempok')) {
      return 'assets/images/Lempok Durian.png';
    }
    if (n.contains('hampers')) {
      return 'assets/images/Hampers Rasa Khas Jambi.png';
    }
    if (n.contains('hantaran')) {
      return 'assets/images/Hantaran Batanghari Bites Rasa Jambi.png';
    }
    if (k.contains('sambal')) {
      return 'assets/images/Sambal Tempoyak Durian Batanghari Bites.png';
    }
    if (k.contains('keripik')) {
      return 'assets/images/Keripik Kentang.png';
    }
    return 'assets/images/Produk Camilan Batanghari Bites.png';
  }

  Produk copyWith({
    int? id,
    String? nama,
    String? kategori,
    int? harga,
    int? stok,
    String? deskripsi,
    String? gambarAsset,
  }) {
    return Produk(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      deskripsi: deskripsi ?? this.deskripsi,
      gambarAsset: gambarAsset ?? this.gambarAsset,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
      'gambar_asset': gambarAsset,
    };
  }

  factory Produk.fromMap(Map<String, dynamic> map) {
    final nama = map['nama'] as String? ?? '';
    final kategori = map['kategori'] as String? ?? 'Oleh-Oleh';
    final rawGambar = map['gambar_asset'] as String?;
    return Produk(
      id: map['id'] as int?,
      nama: nama,
      kategori: kategori,
      harga: (map['harga'] as num?)?.toInt() ?? 0,
      stok: (map['stok'] as num?)?.toInt() ?? 0,
      deskripsi: map['deskripsi'] as String? ?? '',
      gambarAsset: (rawGambar != null && rawGambar.isNotEmpty)
          ? rawGambar
          : tebakGambarAsset(nama, kategori),
    );
  }

  String toJson() => json.encode(toMap());

  factory Produk.fromJson(String source) =>
      Produk.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Produk(id: $id, nama: $nama, kategori: $kategori, harga: $harga, stok: $stok)';
  }
}