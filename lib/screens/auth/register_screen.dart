import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();
  bool _sedangMemuat = false;


  void _prosesDaftar() async {
    // Validasi form sebelum memproses
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemuat = true;
    });

    String nama = _namaController.text.trim();
    String telepon = _teleponController.text.trim();
    String sandi = _kataSandiController.text.trim();

    String hasil = await _authService.daftar(nama, telepon, sandi);

    if (mounted) {
      setState(() {
        _sedangMemuat = false;
      });
      if (hasil == "success") {
        _tampilkanDialogVerifikasiWhatsApp(context, nama, telepon);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(hasil), // Tampilkan pesan spesifik yang dikirimkan oleh AuthService
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _tampilkanDialogVerifikasiWhatsApp(BuildContext context, String nama, String telepon) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final warnaTema = Theme.of(context).colorScheme;
        return AlertDialog(
          backgroundColor: warnaTema.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('VERIFIKASI AKUN', style: TextStyle(fontWeight: FontWeight.bold, color: warnaTema.onSurface)),
          content: const Text(
            'Pendaftaran berhasil! Langkah terakhir, silakan verifikasi akun Anda dengan mengirimkan pesan ke WhatsApp Official Gym kami agar akun dapat diaktifkan.',
            style: TextStyle(color: Colors.grey, height: 1.5),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  const String nomorWhatsApp = '6281234567890'; 
                  final String pesan = 'Halo Petugas Otista Gym, saya ingin verifikasi akun baru saya:\nNama: $nama\nTelepon: $telepon\nMohon segera diaktifkan. Terima kasih.';
                  final Uri urlWhatsApp = Uri.parse('https://wa.me/$nomorWhatsApp?text=${Uri.encodeComponent(pesan)}');
                  
                  try {
                    if (await canLaunchUrl(urlWhatsApp)) {
                      await launchUrl(urlWhatsApp, mode: LaunchMode.externalApplication);
                    }
                  } catch (e) {
                    debugPrint('Error launching WhatsApp: $e');
                  }
                  
                  if (context.mounted) {
                    Navigator.pop(ctx); // Tutup dialog
                    Navigator.pop(this.context); // Kembali ke halaman login (menggunakan context dari State)
                  }
                },
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('Verifikasi via WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Colors from HTML
    final background = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final surfaceContainerHighest = isDark ? const Color(0xFF323536) : const Color(0xFFDCE2F3);
    final surfaceContainerLow = isDark ? const Color(0xFF191C1D) : const Color(0xFFF0F3FF);
    final surfaceContainerLowest = isDark ? const Color(0xFF0C0F10) : const Color(0xFFFFFFFF);
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFFBACCB0) : const Color(0xFF3C4B35);
    final outlineVariant = isDark ? const Color(0xFF3C4B35) : const Color(0xFFBACCB0);
    final surface = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final onBackground = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          // Background Design Elements
          Positioned(
            top: -400,
            right: -400,
            child: Container(
              width: 800,
              height: 800,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? surfaceContainerHighest : const Color(0xFFE7EEFE)).withValues(alpha: isDark ? 0.2 : 0.7),
              ),
              // In Flutter we might use ImageFilter for blur, but for simplicity we'll just use a soft color
            ),
          ),
          Positioned(
            bottom: -300,
            left: -300,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryContainer.withValues(alpha: 0.1),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top Navigation
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  color: background.withValues(alpha: 0.8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Image.asset(
                          'assets/images/logo_otista.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'OTISTA GYM',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 24, // adapted for mobile
                          fontWeight: FontWeight.w700,
                          color: onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 448),
                        decoration: BoxDecoration(
                          color: isDark ? surfaceContainerLow : surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? surfaceContainerHighest : Colors.transparent,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Accent Border
                            Positioned(
                              top: 0,
                              bottom: 0,
                              left: 0,
                              width: 4,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: primaryContainer,
                                  boxShadow: isDark ? [
                                    BoxShadow(
                                      color: primaryContainer.withValues(alpha: 0.5),
                                      blurRadius: 15,
                                    )
                                  ] : null,
                                ),
                              ),
                            ),
                            
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Daftar Akun Baru',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        color: onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Bergabunglah dengan komunitas kebugaran kami.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16,
                                        color: onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    
                                    // 1. INPUT NAMA
                                    TextFormField(
                                      controller: _namaController,
                                      style: TextStyle(fontFamily: 'Inter', color: onSurface),
                                      decoration: InputDecoration(
                                        hintText: 'Nama Lengkap',
                                        hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.7)),
                                        prefixIcon: Icon(Icons.person, color: isDark ? primaryContainer.withValues(alpha: 0.7) : onSurfaceVariant),
                                        filled: true,
                                        fillColor: isDark ? surfaceContainerHighest : surface,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: BorderSide(color: outlineVariant),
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
                                      validator: (value) => (value == null || value.isEmpty) ? 'Nama tidak boleh kosong' : null,
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 2. INPUT TELEPON
                                    TextFormField(
                                      controller: _teleponController,
                                      keyboardType: TextInputType.phone,
                                      style: TextStyle(fontFamily: 'Inter', color: onSurface),
                                      decoration: InputDecoration(
                                        hintText: 'Nomor Handphone',
                                        hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.7)),
                                        prefixIcon: Icon(Icons.phone_iphone, color: isDark ? primaryContainer.withValues(alpha: 0.7) : onSurfaceVariant),
                                        filled: true,
                                        fillColor: isDark ? surfaceContainerHighest : surface,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: BorderSide(color: outlineVariant),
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
                                        if (value == null || value.isEmpty) return 'Nomor wajib diisi';
                                        if (value.length < 10) return 'Nomor tidak valid';
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 3. INPUT SANDI
                                    StatefulBuilder(
                                      builder: (context, setStateObscure) {
                                        bool obscure = true;
                                        return TextFormField(
                                          controller: _kataSandiController,
                                          obscureText: obscure,
                                          style: TextStyle(fontFamily: 'Inter', color: onSurface),
                                          decoration: InputDecoration(
                                            hintText: 'Kata Sandi',
                                            hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.7)),
                                            prefixIcon: Icon(Icons.lock, color: isDark ? primaryContainer.withValues(alpha: 0.7) : onSurfaceVariant),
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                obscure ? Icons.visibility_off : Icons.visibility,
                                                color: onSurfaceVariant,
                                              ),
                                              onPressed: () {
                                                setStateObscure(() {
                                                  obscure = !obscure;
                                                });
                                              },
                                            ),
                                            filled: true,
                                            fillColor: isDark ? surfaceContainerHighest : surface,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(8),
                                              borderSide: BorderSide(color: outlineVariant),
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
                                          validator: (value) => (value == null || value.length < 6) ? 'Sandi minimal 6 karakter' : null,
                                        );
                                      }
                                    ),
                                    const SizedBox(height: 8),
                                    
                                    // Terms Checkbox
                                    FormField<bool>(
                                      initialValue: false,
                                      validator: (value) {
                                        if (value != true) return 'Anda harus setuju dengan syarat dan ketentuan';
                                        return null;
                                      },
                                      builder: (FormFieldState<bool> state) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Checkbox(
                                                  value: state.value,
                                                  onChanged: (val) {
                                                    state.didChange(val);
                                                  },
                                                  activeColor: primaryContainer,
                                                  checkColor: isDark ? Colors.black : Colors.white,
                                                  side: BorderSide(color: outlineVariant),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    'Saya setuju dengan syarat dan ketentuan',
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 12,
                                                      color: onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (state.hasError)
                                              Padding(
                                                padding: const EdgeInsets.only(left: 12, top: 4),
                                                child: Text(
                                                  state.errorText!,
                                                  style: const TextStyle(color: Colors.red, fontSize: 12),
                                                ),
                                              )
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // TOMBOL DAFTAR
                                    ElevatedButton(
                                      onPressed: _sedangMemuat ? null : _prosesDaftar,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryContainer,
                                        foregroundColor: isDark ? const Color(0xFF107100) : const Color(0xFF022100),
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        elevation: 4,
                                        shadowColor: isDark ? primaryContainer.withValues(alpha: 0.3) : null,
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
                                          : const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'DAFTAR SEKARANG',
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Icon(Icons.arrow_forward, size: 18),
                                              ],
                                            ),
                                    ),
                                    const SizedBox(height: 32),
                                    
                                    // Footer Link
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Sudah punya akun? ',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 16,
                                            color: onSurfaceVariant,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border(bottom: BorderSide(color: primaryContainer, width: 2)),
                                            ),
                                            child: Text(
                                              'Masuk',
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: onBackground,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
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
}


