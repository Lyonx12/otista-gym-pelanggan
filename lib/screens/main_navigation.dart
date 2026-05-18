import 'package:flutter/material.dart';
import 'dashboard/dashboard_screen.dart';
import 'catalog/catalog_screen.dart';
import 'history/history_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _indeksSekarang = 0;

  // Daftar halaman yang akan ditampilkan berdasarkan tab
  final List<Widget> _halaman = [
    const DashboardScreen(),
    const CatalogScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  void _pilihTab(int indeks) {
    setState(() {
      _indeksSekarang = indeks;
    });
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      body: _halaman[_indeksSekarang],
      // Membungkus navigasi dengan Container untuk memberi efek garis atas (Border)
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: warnaTema.surface,
          border: Border(
            top: BorderSide(
              color: const Color(0xFF39FF14).withValues(alpha: 0.2), // Garis neon transparan
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _indeksSekarang,
          onTap: _pilihTab,
          type: BottomNavigationBarType.fixed, 
          backgroundColor: Colors.transparent, // Latar belakang transparan agar menyatu dengan Container
          selectedItemColor: const Color(0xFF39FF14), // Hijau Neon
          unselectedItemColor: Colors.grey,
          elevation: 0, // Dihilangkan agar terlihat datar dan modern
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), // Ikon garis saat tidak dipilih
              activeIcon: Icon(Icons.home), // Ikon blok (solid) saat dipilih
              label: 'Dasbor',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'Katalog',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}