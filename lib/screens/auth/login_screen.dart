import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../main_navigation.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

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

  // Fungsi TUNGGAL yang dieksekusi saat tombol ditekan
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

    setState(() {
      _sedangMemuat = false; // Matikan ikon loading
    });

    if (berhasil) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigation()),
          (route) => false,
        );
      }
    } else {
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
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: warnaTema.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- LOGO OTISTA GYM DI HALAMAN LOGIN ---
                Center(
                  child: Image.asset(
                    'assets/images/logo_otista.png',
                    width: 120,
                    height: 120,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Masuk ke Akun Gym',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: warnaTema.onSurface,
                  ),
                ),
                const SizedBox(height: 40),

                // Input Nomor Telepon dengan Validator
                TextFormField(
                  controller: _teleponController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon',
                    prefixIcon: const Icon(Icons.phone),
                    filled: true,
                    fillColor: Colors.grey[900],
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF39FF14),
                        width: 2,
                      ),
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

                // Input Kata Sandi dengan Validator
                TextFormField(
                  controller: _kataSandiController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi',
                    prefixIcon: const Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.grey[900],
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF39FF14),
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Kata sandi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Lupa Kata Sandi?',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Tombol Masuk
                ElevatedButton(
                  onPressed: _sedangMemuat ? null : _prosesLogin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF39FF14), // Hijau Neon
                    foregroundColor: Colors.black, // Teks Hitam
                  ),
                  child: _sedangMemuat
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Belum punya akun? Daftar di sini',
                    style: TextStyle(color: Color(0xFF39FF14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}