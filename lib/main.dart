import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/produk_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const BatanghariBitesApp());
}

class BatanghariBitesApp extends StatelessWidget {
  const BatanghariBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const hijauBatanghari = Color(0xFF14532D);
    const kremLatar = Color(0xFFF9F5EC);

    return ChangeNotifierProvider(
      create: (_) => ProdukProvider()..muatProduk(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Batanghari Bites',
        theme: ThemeData(
          scaffoldBackgroundColor: kremLatar,
          colorScheme: ColorScheme.fromSeed(
            seedColor: hijauBatanghari,
            primary: hijauBatanghari,
            surface: kremLatar,
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}