import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'onboarding_screen.dart';
import 'main_navigation.dart';
import 'auth/account_frozen_screen.dart';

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

    // Jalankan fungsi pengecekan login
    _cekStatusLogin();
  }

  // ===========================================================================
  // FUNGSI PENGECEKAN STATUS LOGIN (Murni Menggunakan Firebase)
  // ===========================================================================
  Future<void> _cekStatusLogin() async {
    // Berpindah halaman setelah 3 detik agar animasi terlihat
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return; // Mencegah error BuildContext

    // Cek apakah Firebase masih menyimpan sesi user di perangkat ini
    User? userSekarang = FirebaseAuth.instance.currentUser;

    if (userSekarang != null) {
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(userSekarang.uid).get();
        if (userDoc.exists) {
          final data = userDoc.data()!;
          final statusMember = (data['status_member'] ?? '').toString().toLowerCase();
          
          if (!mounted) return;
          
          if (statusMember == 'dibekukan') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => AccountFrozenScreen(
                userId: userSekarang.uid,
                namaLengkap: data['nama_lengkap'] ?? 'Pengguna',
              )),
            );
            return;
          }
        }
      } catch (e) {
        debugPrint("Gagal mengecek status akun: $e");
      }

      if (!mounted) return;
      // JIKA SUDAH LOGIN & TIDAK DIBEKUKAN: Langsung lewati onboarding/login, masuk ke Navigation Utama
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    } else {
      // JIKA BELUM LOGIN / SUDAH LOGOUT: Lempar ke halaman Onboarding
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  void dispose() {
    _animasiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Warna sesuai tailwind config di HTML
    final accentColor = isDark ? Theme.of(context).colorScheme.primaryContainer : const Color(0xFF106E00);
    final surfaceVariant = isDark ? const Color(0xFF323536) : const Color(0xFFDCE2F3);
    final outlineVariant = isDark ? const Color(0xFF3C4B35) : const Color(0xFFBACCB0);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Atmospheric elements
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    surfaceVariant.withValues(alpha: isDark ? 0.2 : 0.4),
                    theme.colorScheme.surface,
                  ],
                ),
              ),
            ),
          ),
          
          // Main Content
          FadeTransition(
            opacity: _animasiPudar,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Section
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Subtle backdrop behind logo
                      Transform.scale(
                        scale: 1.5,
                        child: Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor.withValues(alpha: 0.05),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.05),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Logo Gym Glowing
                      AnimatedBuilder(
                        animation: _animasiPudar,
                        builder: (context, child) {
                          return Container(
                            width: 128,
                            height: 128,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.surface,
                              border: Border.all(
                                color: outlineVariant.withValues(alpha: 0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withValues(alpha: isDark ? 0.3 : 0.2),
                                  blurRadius: 15 + (_animasiPudar.value * 20),
                                  spreadRadius: _animasiPudar.value * 5,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: child, 
                          );
                        },
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo_otista.png',
                            width: 128,
                            height: 128,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Typography Section
                Text(
                  'OTISTA GYM',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.02 * 40,
                    fontSize: 40,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.1),
                        offset: const Offset(0, 2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'POWER \u2022 PASSION \u2022 PROGRESS',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    letterSpacing: 0.05 * 14,
                    color: accentColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Bottom Progress Indicator
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: FadeTransition(
                opacity: _animasiPudar,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    backgroundColor: surfaceVariant,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
