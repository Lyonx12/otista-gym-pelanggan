import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';

void main() async {
  // Wajib ditambahkan agar Flutter siap merender UI sebelum Firebase berjalan
  WidgetsFlutterBinding.ensureInitialized();
  
  // Menyalakan mesin Firebase sesuai platform yang berjalan
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AplikasiGym());
}

class AplikasiGym extends StatelessWidget {
  const AplikasiGym({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Gym',
      debugShowCheckedModeBanner: false,
      
      // === TEMA MODE TERANG (LIGHT MODE) ===
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.grey.shade100, // Abu-abu sangat terang
        colorScheme: const ColorScheme.light(
          primary: Colors.black, // Warna dominan hitam
          secondary: Color(0xFF39FF14), // Aksen Hijau Neon
          surface: Colors.white, // Warna latar kartu
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: const Color(0xFF39FF14), // Teks hijau neon di tombol hitam
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF39FF14), // Ikon aktif hijau neon
          unselectedItemColor: Colors.grey,
        ),
      ),

      // === TEMA MODE GELAP (DARK MODE) ===
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF202124), // Abu-abu gelap Chrome
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF39FF14), // Warna dominan hijau neon
          secondary: Color(0xFF39FF14),
          surface: Color(0xFF2D2E31), // Abu-abu kartu (sedikit lebih terang dari latar)
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF39FF14), // Langsung Ijo Neon
          foregroundColor: Colors.black,      // Teks otomatis Hitam
          elevation: 0,
          centerTitle: true, // Biar judul selalu di tengah (rapi)
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF39FF14),
            foregroundColor: Colors.black, // Teks hitam di tombol hijau neon
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF202124),
          selectedItemColor: Color(0xFF39FF14),
          unselectedItemColor: Colors.grey,
        ),
      ),

      // Otomatis menyesuaikan dengan mode HP (Gelap/Terang)
      themeMode: ThemeMode.system, 
      home: const SplashScreen(),
    );
  }
}