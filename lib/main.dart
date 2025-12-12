import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import Font Cantik
import 'pages/weather_page.dart';
import 'pages/harvest_page.dart';
import 'pages/plant_page.dart'; // Import Halaman Inovasi (Kebun)

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SugarCane Manager',
      // --- TEMA MODERN MATERIAL 3 ---
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Hijau Tebu Premium
          brightness: Brightness.light,
        ),
        // Menggunakan Font Poppins agar terlihat profesional
        textTheme: GoogleFonts.poppinsTextTheme(),

        // Tema AppBar Transparan
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF1B5E20),
        ),

        // Tema Kartu (Card)
        cardTheme: CardThemeData( // Pastikan pakai CardThemeData
          elevation: 4,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const MainNavigation(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // DAFTAR HALAMAN (3 MENU UTAMA)
  static const List<Widget> _pages = <Widget>[
    WeatherPage(), // Index 0: Cuaca & Prediksi
    HarvestPage(), // Index 1: Data Panen & PDF
    PlantPage(),   // Index 2: Monitoring Kebun (Fitur Baru)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menampilkan halaman sesuai index yang dipilih
      body: _pages[_selectedIndex],

      // NAVIGATION BAR MODERN
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        indicatorColor: Colors.green.shade100, // Warna sorot saat dipilih
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud, color: Colors.green),
            label: 'Cuaca',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa, color: Colors.green),
            label: 'Panen',
          ),
          // MENU BARU: KEBUN
          NavigationDestination(
            icon: Icon(Icons.grass_outlined),
            selectedIcon: Icon(Icons.grass, color: Colors.green),
            label: 'Kebun',
          ),
        ],
      ),
    );
  }
}