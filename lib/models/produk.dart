import 'dart:convert';

class Produk {
  final int? id;
  final String nama;
  final String kategori;
  final int harga;
  final int stok;
  final String deskripsi;

  const Produk({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.stok,
    this.deskripsi = '',
  });

  Produk copyWith({
    int? id,
    String? nama,
    String? kategori,
    int? harga,
    int? stok,
    String? deskripsi,
  }) {
    return Produk(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      deskripsi: deskripsi ?? this.deskripsi,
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
    };
  }

  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id'] as int?,
      nama: map['nama'] as String? ?? '',
      kategori: map['kategori'] as String? ?? 'Oleh-Oleh',
      harga: (map['harga'] as num?)?.toInt() ?? 0,
      stok: (map['stok'] as num?)?.toInt() ?? 0,
      deskripsi: map['deskripsi'] as String? ?? '',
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