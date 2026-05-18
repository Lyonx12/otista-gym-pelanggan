import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart'; // Wajib ditambahkan
import 'onboarding_screen.dart';
import 'main_navigation.dart'; // Impor rute ke Dashboard

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animasiController;
  late Animation<double> _animasiPudar;

  @override
  void initState() {
    super.initState();
    
    // Membuat animasi pudar (fade-in) selama 1.5 detik
    _animasiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animasiPudar = Tween<double>(begin: 0.0, end: 1.0).animate(_animasiController);
    
    _animasiController.forward();

    // Berpindah halaman setelah 3 detik sambil mengecek status login
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        // --- LOGIKA PENGECEKAN SESI FIREBASE ---
        User? userSekarang = FirebaseAuth.instance.currentUser;

        if (userSekarang != null) {
          // Jika user sudah login sebelumnya, langsung lempar ke Dashboard Utama
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainNavigation()),
          );
        } else {
          // Jika belum login (atau baru pertama kali instal), lempar ke Onboarding
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _animasiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Gelap pekat khusus splash screen
      body: Center(
        child: FadeTransition(
          opacity: _animasiPudar,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Gym Glowing
              AnimatedBuilder(
                animation: _animasiPudar,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black,
                      boxShadow: [
                        BoxShadow(
                          // Efek glow yang membesar seiring animasi pudar
                          color: const Color(0xFF39FF14).withValues(alpha: 0.5 * _animasiPudar.value),
                          blurRadius: 20 + (_animasiPudar.value * 30),
                          spreadRadius: _animasiPudar.value * 10,
                        ),
                      ],
                    ),
                    child: child, // Menampilkan Image.asset di bawah
                  );
                },
                child: Image.asset(
                  'assets/images/logo_otista.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'OTISTA GYM',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'POWER \u2022 PASSION \u2022 PROGRESS',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 3,
                  color: Color(0xFF39FF14),
                ),
              ),
              const SizedBox(height: 50),
              // Indikator Loading khusus Splash Screen
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF39FF14)),
                strokeWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}