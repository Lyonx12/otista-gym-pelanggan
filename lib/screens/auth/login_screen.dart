import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/auth_service.dart';
import '../../theme_notifier.dart';
import '../main_navigation.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'account_frozen_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Pengontrol untuk mengambil teks yang diketik pengguna
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Instansiasi otak logika
  final AuthService _authService = AuthService();

  // Status untuk menampilkan ikon loading putar
  bool _sedangMemuat = false;
  
  // Status untuk menyembunyikan atau menampilkan teks sandi
  bool _sembunyikanSandi = true; 

  void _prosesLogin() async {
    // Validasi form sebelum memanggil database
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemuat = true; // Munculkan ikon loading
    });

    String telepon = _teleponController.text.trim();
    String sandi = _kataSandiController.text.trim();

    // Memanggil logika dari AuthService (Otomatis tembak ke Firebase)
    bool berhasil = await _authService.masuk(telepon, sandi);

    if (berhasil) {
      // CEK STATUS AKUN (Apakah dibekukan?)
      try {
        final userId = FirebaseAuth.instance.currentUser?.uid;
        if (userId != null) {
          final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
          if (userDoc.exists) {
            final data = userDoc.data()!;
            final statusMember = (data['status_member'] ?? '').toString().toLowerCase();
            if (statusMember == 'dibekukan') {
              setState(() => _sedangMemuat = false);
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => AccountFrozenScreen(
                    userId: userId,
                    namaLengkap: data['nama_lengkap'] ?? 'Pengguna',
                  )),
                  (route) => false,
                );
              }
              return; // Stop eksekusi agar tidak masuk ke MainNavigation
            }
          }
        }
      } catch (e) {
        debugPrint("Gagal mengecek status akun: $e");
      }

      setState(() => _sedangMemuat = false);
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigation()),
          (route) => false,
        );
      }
    } else {
      setState(() {
        _sedangMemuat = false; // Matikan ikon loading
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login gagal. Periksa nomor atau kata sandi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final onPrimaryContainer = isDark ? primaryContainer : const Color(0xFF107100);
    final background = isDark ? const Color(0xFF111415) : const Color(0xFFF8F9FA);
    final glassColor = isDark ? const Color(0x991E1E1E) : const Color(0xE6FFFFFF);
    final outline = isDark ? const Color(0xFF3C4B35) : const Color(0xFFCED4DA);
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF212529);
    final onSurfaceVariant = isDark ? const Color(0xFFBACCB0) : const Color(0xFF495057);
    final secondary = isDark ? const Color(0xFFBFC7D0) : const Color(0xFF495057);
    final inputBg = isDark ? const Color(0xFF191C1D) : Colors.white;

    return Scaffold(
      backgroundColor: background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, currentMode, _) {
              final isDarkTheme = currentMode == ThemeMode.dark || 
                  (currentMode == ThemeMode.system && MediaQuery.of(context).platformBrightness == Brightness.dark);
              return IconButton(
                icon: Icon(
                  isDarkTheme ? Icons.light_mode : Icons.dark_mode,
                  color: isDarkTheme ? Colors.white : Colors.black87,
                ),
                onPressed: () {
                  themeNotifier.value = isDarkTheme ? ThemeMode.light : ThemeMode.dark;
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: isDark ? 0.2 : 0.1,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(isDark 
                        ? 'https://lh3.googleusercontent.com/aida-public/AB6AXuAySV--9xRLSuiL7TT9i0AdoL7CyhemUh7JARfcXKLlua5-cbJIlJca0rEjfpSMQZa-R9bwCaoUJu-lg9mTwCF76rEWmbnFN2l1OHvbH4LvrRebhuF-kYelWOJo65bz8oY-arJDqe_-555MKjGJ3f7KZO_SWQNKNt8bSn2gS7jh3RNpT86CLwEmnF2yIVOIqBijUcuMhyXxSh-SHYWTd_EcXpxlVfIvBmmsWtuPd26tVxJhnKildtGUSA'
                        : 'https://lh3.googleusercontent.com/aida-public/AB6AXuC_Nhjhkqyujc8kz-28trR67JWoMLNTxIj9r_TXRTb_UZKjfEqrvrMx1bSjmaS0j0ec5ye3svvhpjqMyPnzKl9iYOa_yAj5X61cd9vLtvngP81woIyYZl_iWhAsEZJ3cjRcTPT3vLuXyeHp09eCbPF4nFibN2VrQWa99uLre1wtfcaYvVumI4AgZWSceQEslKYduGbHKWcCjzDURxEH2PSLAOATfRETlffnShLiv3KNhrJPYr2AalcHCg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 448), // max-w-md
                padding: const EdgeInsets.all(32.0),
                decoration: BoxDecoration(
                  color: glassColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : outline.withValues(alpha: 0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.1),
                      blurRadius: isDark ? 24 : 16,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo
                      Container(
                        width: 96,
                        height: 96,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? const Color(0xFF1D2021) : Colors.white,
                          border: Border.all(color: primaryContainer, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: primaryContainer.withValues(alpha: 0.4),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo_otista.png',
                            fit: BoxFit.cover,
                            width: 96,
                            height: 96,
                          ),
                        ),
                      ),
                      Text(
                        'OTISTA GYM',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.01,
                          color: onPrimaryContainer,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter the Flow State.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Phone Input
                      TextFormField(
                        controller: _teleponController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          color: onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Nomor Telepon',
                          hintStyle: TextStyle(color: secondary.withValues(alpha: 0.5)),
                          prefixIcon: Icon(Icons.phone_iphone, color: outline),
                          filled: true,
                          fillColor: inputBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: primaryContainer, width: 1),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red, width: 1),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nomor telepon wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password Input
                      TextFormField(
                        controller: _kataSandiController,
                        obscureText: _sembunyikanSandi,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          color: onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Kata Sandi',
                          hintStyle: TextStyle(color: secondary.withValues(alpha: 0.5)),
                          prefixIcon: Icon(Icons.lock, color: outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sembunyikanSandi ? Icons.visibility : Icons.visibility_off,
                              color: outline,
                            ),
                            onPressed: () {
                              setState(() {
                                _sembunyikanSandi = !_sembunyikanSandi;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: inputBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: primaryContainer, width: 1),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red, width: 1),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _sedangMemuat ? null : _prosesLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryContainer,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                          ),
                          child: _sedangMemuat
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'MASUK',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Footer Links
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Lupa Kata Sandi?',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: secondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum punya akun? ',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: onSurfaceVariant,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Daftar',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

