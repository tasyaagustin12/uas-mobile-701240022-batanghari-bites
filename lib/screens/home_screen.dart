import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/produk_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _hijauUtama = Color(0xFF14532D);
  static const Color _hijauAksen = Color(0xFF166534);
  static const Color _kremLatar = Color(0xFFF9F5EC);
  static const Color _kremKartu = Color(0xFFF4ECE0);
  static const Color _teksGelap = Color(0xFF1F291E);

  int _selectedNav = 0;
  String _selectedKategori = 'Semua';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProdukProvider>().muatProduk();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  String? _validasiNoHp(String? value) {
    final raw = (value ?? '').replaceAll(RegExp(r'[\s\-]'), '');
    if (raw.isEmpty) {
      return 'Nomor HP wajib diisi';
    }
    if (!RegExp(r'^\d+$').hasMatch(raw)) {
      return 'Nomor HP hanya boleh berisi angka';
    }
    if (!raw.startsWith('08') && !raw.startsWith('62')) {
      return 'Nomor HP harus diawali 08 atau 62';
    }
    if (raw.length < 10 || raw.length > 14) {
      return 'Nomor HP harus 10–14 digit';
    }
    return null;
  }

  Widget _buildFotoProduk(
    String assetPath, {
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    return Image.asset(
      assetPath,
      height: height,
      width: double.infinity,
      fit: fit,
      errorBuilder: (_, _, _) => Container(
        height: height,
        color: _kremKartu,
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, color: _hijauUtama, size: 28),
            SizedBox(height: 4),
            Text(
              'foto produk',
              style: TextStyle(fontSize: 11, color: _teksGelap),
            ),
          ],
        ),
      ),
    );
  }

  void _bukaDetailProduk(Produk produk) {
    int jumlah = 1;
    final maksStok = produk.stok > 0 ? produk.stok : 1;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kremLatar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final maxSheetHeight = MediaQuery.of(context).size.height * 0.88;
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxSheetHeight),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: _hijauUtama,
                            ),
                          ),
                          const Text(
                            'Detail Produk',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _hijauUtama,
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: _kremKartu,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _buildFotoProduk(
                            produk.gambarAsset,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _kremKartu,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            produk.kategori,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _hijauUtama,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        produk.nama,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: _teksGelap,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatRupiah(produk.harga),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _hijauAksen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        produk.deskripsi.isNotEmpty
                            ? '${produk.deskripsi} Stok: ${produk.stok}.'
                            : 'Produk khas Jambi pilihan. Stok: ${produk.stok}.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: _teksGelap,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Text(
                            'Jumlah:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _teksGelap,
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.outlined(
                            onPressed: jumlah > 1
                                ? () => setModalState(() => jumlah--)
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$jumlah',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: (produk.stok > 0 && jumlah < maksStok)
                                ? () => setModalState(() => jumlah++)
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _hijauUtama,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: produk.stok <= 0
                            ? null
                            : () {
                                context.read<ProdukProvider>().tambahKeKeranjang(
                                  produk,
                                  jumlah: jumlah,
                                );
                                Navigator.pop(sheetContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${produk.nama} ($jumlah) ditambahkan ke keranjang.',
                                    ),
                                  ),
                                );
                              },
                        child: Text(
                          produk.stok <= 0 ? 'Stok Habis' : 'Tambah ke keranjang',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _bukaCheckout(ProdukProvider provider) async {
    final namaController = TextEditingController();
    final hpController = TextEditingController();
    final alamatController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final sukses = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kremLatar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, bottomInset + 22),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext, false),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: _hijauUtama,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Checkout',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _hijauUtama,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: namaController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama Penerima',
                      hintText: 'Masukkan nama penerima',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (trimmed.isEmpty) return 'Nama penerima wajib diisi';
                      if (trimmed.length < 2) {
                        return 'Nama penerima minimal 2 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: hpController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP',
                      hintText: '08xxxxxxxxxx',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    validator: _validasiNoHp,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alamatController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat pengiriman',
                      hintText: 'Masukkan alamat lengkap pengiriman',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Alamat pengiriman wajib diisi';
                      }
                      if (trimmed.length < 8) {
                        return 'Alamat terlalu singkat, tulis alamat lengkap';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total bayar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _formatRupiah(provider.totalHargaKeranjang),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _hijauUtama,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _hijauUtama,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final hpBersih = hpController.text.trim().replaceAll(
                        RegExp(r'[\s\-]'),
                        '',
                      );
                      final ok = await provider.buatPesanan(
                        namaPenerima: namaController.text.trim(),
                        noHp: hpBersih,
                        alamat: alamatController.text.trim(),
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext, ok);
                      }
                    },
                    child: const Text(
                      'Buat pesanan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (sukses == true && mounted) {
      setState(() => _selectedNav = 2);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibuat!')),
      );
    }
  }

  void _bukaDetailPesanan(PesananItem pesanan) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kremLatar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer<ProdukProvider>(
          builder: (ctx, provider, _) {
            final terkini = provider.riwayatPesanan.firstWhere(
              (item) =>
                  (pesanan.id != null && item.id == pesanan.id) ||
                  (item.kode == pesanan.kode &&
                      item.tanggalIso == pesanan.tanggalIso),
              orElse: () => pesanan,
            );
            final currentStep = ProdukProvider.urutanStatusPesanan
                .indexOf(terkini.status)
                .clamp(0, ProdukProvider.urutanStatusPesanan.length - 1);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            terkini.kode,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _hijauUtama,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _kremKartu,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              terkini.status,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _hijauUtama,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatTanggalIndo(terkini.tanggalIso),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Perkembangan Proses',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _teksGelap,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(
                          ProdukProvider.urutanStatusPesanan.length,
                          (i) {
                            final label = ProdukProvider.urutanStatusPesanan[i];
                            final aktif = i <= currentStep;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: aktif ? _hijauUtama : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: aktif
                                      ? _hijauUtama
                                      : const Color(0xFFD6DFD3),
                                ),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: aktif ? Colors.white : Colors.black54,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 22),
                      const Text(
                        'Data Penerima',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _teksGelap,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Nama: ${terkini.namaPenerima.isEmpty ? '-' : terkini.namaPenerima}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        'No. HP: ${terkini.noHp.isEmpty ? '-' : terkini.noHp}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        'Alamat: ${terkini.alamat.isEmpty ? '-' : terkini.alamat}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const Divider(height: 22),
                      const Text(
                        'Barang yang Dipesan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _teksGelap,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (terkini.detailItems.isEmpty)
                        Text(
                          'Total ${terkini.jumlahItem} item',
                          style: const TextStyle(fontSize: 13),
                        )
                      else
                        ...terkini.detailItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.nama} (x${item.jumlah})',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                Text(
                                  _formatRupiah(item.subtotal),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total bayar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _formatRupiah(terkini.totalBayar),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _hijauUtama,
                            ),
                          ),
                        ],
                      ),
                      if (terkini.statusBerikutnya != null) ...[
                        const SizedBox(height: 16),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _hijauUtama,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            await ctx
                                .read<ProdukProvider>()
                                .lanjutkanStatusPesanan(terkini);
                          },
                          child: Text(
                            'Ubah status ke "${terkini.statusBerikutnya}"',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _bukaFormProduk({Produk? produk}) async {
    final namaController = TextEditingController(text: produk?.nama ?? '');
    final hargaController = TextEditingController(
      text: produk != null ? produk.harga.toString() : '',
    );
    final stokController = TextEditingController(
      text: produk != null ? produk.stok.toString() : '',
    );
    final deskripsiController = TextEditingController(
      text: produk?.deskripsi ?? '',
    );

    const kategoriList = [
      'Olahan Durian',
      'Dodol & Camilan',
      'Minuman & Herbal',
      'Paket Hemat',
      'Oleh-Oleh',
    ];

    String selectedKategori = kategoriList.contains(produk?.kategori)
        ? produk!.kategori
        : kategoriList.first;

    const gambarPilihan = <String, String>{
      'Sambal Tempoyak Durian':
          'assets/images/Sambal Tempoyak Durian Batanghari Bites.png',
      'Tempoyak Murni': 'assets/images/Tempoyak Murni.png',
      'Keripik Kentang': 'assets/images/Keripik Kentang.png',
      'Kemplang Ikan': 'assets/images/Kemplang Ikan.png',
      'Lempok Durian': 'assets/images/Lempok Durian.png',
      'Dodol Nanas': 'assets/images/Dodol Nanas.png',
      'Dodol Kentang': 'assets/images/Dodol Kentang.png',
      'Madu Hutan Sialang': 'assets/images/Madu Hutan Sialang Jambi Alami.png',
      'Teh Hitam Kayu Aro':
          'assets/images/Teh Hitam Kayu Aro di Perkebunan Pagi.png',
      'Kopi Liberika Tungkal': 'assets/images/Kopi Liberika Hangat.png',
      'Hampers Khas Jambi': 'assets/images/Hampers Rasa Khas Jambi.png',
      'Hantaran Rasa Jambi':
          'assets/images/Hantaran Batanghari Bites Rasa Jambi.png',
      'Produk Camilan': 'assets/images/Produk Camilan Batanghari Bites.png',
    };

    String selectedGambar = produk?.gambarAsset.isNotEmpty == true
        ? produk!.gambarAsset
        : gambarPilihan.values.first;
    if (!gambarPilihan.values.contains(selectedGambar)) {
      selectedGambar = gambarPilihan.values.first;
    }

    final formKey = GlobalKey<FormState>();

    final disimpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kremLatar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 20),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        produk == null ? 'Tambah Produk Jambi' : 'Edit Produk',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _hijauUtama,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Produk',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama produk wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedKategori,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                        items: kategoriList
                            .map(
                              (k) => DropdownMenuItem(value: k, child: Text(k)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() => selectedKategori = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedGambar,
                        decoration: const InputDecoration(
                          labelText: 'Foto Produk (Assets)',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                        items: gambarPilihan.entries
                            .map(
                              (entry) => DropdownMenuItem<String>(
                                value: entry.value,
                                child: Text(
                                  entry.key,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() => selectedGambar = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: hargaController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Harga (Rp)',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                final p = int.tryParse(v?.trim() ?? '');
                                if (p == null || p <= 0) return 'Harga > 0';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: stokController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Stok',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                final p = int.tryParse(v?.trim() ?? '');
                                if (p == null || p < 0) return 'Stok valid';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: deskripsiController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Singkat',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _hijauUtama,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final provider = context.read<ProdukProvider>();
                          final itemBaru = Produk(
                            id: produk?.id,
                            nama: namaController.text.trim(),
                            kategori: selectedKategori,
                            harga: int.parse(hargaController.text.trim()),
                            stok: int.parse(stokController.text.trim()),
                            deskripsi: deskripsiController.text.trim(),
                            gambarAsset: selectedGambar,
                          );

                          final ok = produk == null
                              ? await provider.tambahProduk(itemBaru)
                              : await provider.ubahProduk(itemBaru);

                          if (sheetContext.mounted) {
                            Navigator.pop(sheetContext, ok);
                          }
                        },
                        child: Text(
                          produk == null ? 'Simpan Produk' : 'Perbarui Produk',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (disimpan == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            produk == null ? 'Produk ditambahkan.' : 'Produk diperbarui.',
          ),
        ),
      );
    }
  }

  Future<void> _konfirmasiHapus(Produk produk) async {
    if (produk.id == null) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text('Yakin ingin menghapus "${produk.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _hijauUtama),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && mounted) {
      await context.read<ProdukProvider>().hapusProduk(produk.id!);
    }
  }

  Widget _buildHeaderLogo(ProdukProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 136,
                  height: 44,
                  child: Image.asset(
                    'assets/images/logoberanda.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.eco_rounded,
                      color: _hijauUtama,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BATANGHARI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _hijauUtama,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        'BITES',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB45309),
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => setState(() => _selectedNav = 1),
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDDE5D9)),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: _hijauUtama,
                    size: 22,
                  ),
                ),
                if (provider.totalItemKeranjang > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB45309),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${provider.totalItemKeranjang}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaTab(ProdukProvider provider) {
    final kategoriChips = [
      'Semua',
      'Olahan Durian',
      'Dodol & Camilan',
      'Minuman & Herbal',
      'Paket Hemat',
    ];

    bool cocokDenganChip(Produk item, String chip) {
      final nama = item.nama.toLowerCase();
      final kat = item.kategori.toLowerCase();

      switch (chip) {
        case 'Semua':
          return true;
        case 'Olahan Durian':
          return nama.contains('tempoyak') ||
              nama.contains('durian') ||
              kat.contains('sambal') ||
              kat.contains('fermentasi') ||
              kat.contains('olahan durian');
        case 'Dodol & Camilan':
          return nama.contains('dodol') ||
              nama.contains('keripik') ||
              nama.contains('kemplang') ||
              nama.contains('camilan') ||
              kat.contains('keripik') ||
              kat.contains('dodol') ||
              kat.contains('camilan') ||
              kat.contains('oleh-oleh');
        case 'Minuman & Herbal':
          return nama.contains('teh') ||
              nama.contains('kopi') ||
              nama.contains('madu') ||
              kat.contains('minuman') ||
              kat.contains('herbal') ||
              kat.contains('kesehatan');
        case 'Paket Hemat':
          return nama.contains('paket') ||
              nama.contains('hampers') ||
              nama.contains('hantaran') ||
              kat.contains('paket');
        default:
          return true;
      }
    }

    final filtered = provider.items.where((item) {
      final cocokKategori = cocokDenganChip(item, _selectedKategori);
      final cocokCari =
          _searchQuery.trim().isEmpty ||
          item.nama.toLowerCase().contains(_searchQuery.toLowerCase());
      return cocokKategori && cocokCari;
    }).toList();

    return RefreshIndicator(
      color: _hijauUtama,
      onRefresh: provider.muatProduk,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _buildHeaderLogo(provider),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: _hijauUtama,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Cita rasa Jambi dalam setiap gigitan',
                  style: TextStyle(color: Color(0xFFDCE7DF), fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD6DFD3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD6DFD3)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: kategoriChips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final chip = kategoriChips[index];
                final aktif = _selectedKategori == chip;
                return ChoiceChip(
                  label: Text(chip),
                  selected: aktif,
                  selectedColor: _hijauUtama,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: aktif ? Colors.white : _teksGelap,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => setState(() => _selectedKategori = chip),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (provider.isLoading && provider.items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: CircularProgressIndicator(color: _hijauUtama),
              ),
            )
          else if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Produk tidak ditemukan.')),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final item = filtered[index];
                return InkWell(
                  onTap: () => _bukaDetailProduk(item),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8DF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(13),
                            ),
                            child: _buildFotoProduk(item.gambarAsset),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: _teksGelap,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _formatRupiah(item.harga),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _hijauUtama,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: item.stok <= 0
                                        ? null
                                        : () {
                                            provider.tambahKeKeranjang(item);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                duration: const Duration(
                                                  milliseconds: 900,
                                                ),
                                                content: Text(
                                                  '${item.nama} masuk keranjang',
                                                ),
                                              ),
                                            );
                                          },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: item.stok <= 0
                                            ? Colors.grey
                                            : _hijauUtama,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildKeranjangTab(ProdukProvider provider) {
    final keranjang = provider.keranjang;
    return Column(
      children: [
        _buildHeaderLogo(provider),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _hijauUtama,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Keranjang',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${provider.totalItemKeranjang} item',
                style: const TextStyle(color: Color(0xFFDCE7DF), fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: keranjang.isEmpty
              ? const Center(
                  child: Text(
                    'Keranjang masih kosong.\nTekan tombol + di katalog untuk menambah.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: keranjang.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = keranjang[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8DF)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              entry.produk.gambarAsset,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 56,
                                height: 56,
                                color: _kremKartu,
                                child: const Icon(Icons.image_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.produk.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatRupiah(entry.subtotal),
                                  style: const TextStyle(
                                    color: _hijauUtama,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                provider.ubahJumlahKeranjang(index, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${entry.jumlah}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () =>
                                provider.ubahJumlahKeranjang(index, 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        if (keranjang.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontSize: 15)),
                    Text(
                      _formatRupiah(provider.totalHargaKeranjang),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _hijauUtama,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _hijauUtama,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _bukaCheckout(provider),
                  child: const Text(
                    'Lanjut ke checkout',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPesananTab(ProdukProvider provider) {
    final daftar = provider.riwayatPesanan;
    return Column(
      children: [
        _buildHeaderLogo(provider),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _hijauUtama,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Text(
                'Pesanan saya',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: daftar.isEmpty
              ? const Center(child: Text('Belum ada pesanan.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: daftar.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final p = daftar[index];
                    return InkWell(
                      onTap: () => _bukaDetailPesanan(p),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8DF)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.kode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${p.tanggal} • ${_formatRupiah(p.totalBayar)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _kremKartu,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    p.status,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _hijauUtama,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.black45,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildKelolaTab(ProdukProvider provider) {
    return Column(
      children: [
        _buildHeaderLogo(provider),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _hijauUtama,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kelola produk',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${provider.items.length} produk',
                style: const TextStyle(color: Color(0xFFDCE7DF), fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = provider.items[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8DF)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        item.gambarAsset,
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 54,
                          height: 54,
                          color: _kremKartu,
                          child: const Icon(Icons.image_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatRupiah(item.harga)} • stok ${item.stok}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _bukaFormProduk(produk: item),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      onPressed: () => _konfirmasiHapus(item),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _hijauUtama,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _bukaFormProduk(),
              child: const Text(
                'Tambah produk',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kremLatar,
      body: SafeArea(
        child: Consumer<ProdukProvider>(
          builder: (context, provider, _) {
            switch (_selectedNav) {
              case 1:
                return _buildKeranjangTab(provider);
              case 2:
                return _buildPesananTab(provider);
              case 3:
                return _buildKelolaTab(provider);
              default:
                return _buildBerandaTab(provider);
            }
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNav,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _hijauUtama,
        unselectedItemColor: Colors.black45,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (idx) => setState(() => _selectedNav = idx),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart_rounded),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront_rounded),
            label: 'Kelola',
          ),
        ],
      ),
    );
  }
}