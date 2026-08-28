import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../help/otista_wa_dirrect_help_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Ubah nama controller menjadi telepon agar konsisten dengan alur kita
  final _teleponController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();
  bool _sedangMemuat = false;



  void _prosesReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemuat = true;
    });

    String telepon = _teleponController.text.trim();

    // Memanggil logika dari AuthService
    bool berhasil = await _authService.resetKataSandi(telepon);

    if (mounted) {
      setState(() {
        _sedangMemuat = false;
      });

      if (berhasil) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permintaan pemulihan dikirim ke Petugas Gym Otista.'),
          ),
        );
        Navigator.pop(context); // Kembali ke halaman Login
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final background = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final surfaceContainer = isDark ? const Color(0xFF191C1D) : const Color(0xFFE7EEFE);
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF3C4B35); // Approx grey-400 for dark
    final outline = isDark ? const Color(0xFF1F2937) : const Color(0xFFDCE2F3); // Approx gray-800 / surface-variant

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background.withValues(alpha: 0.8),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back, 
            color: Theme.of(context).appBarTheme.iconTheme?.color, 
            shadows: Theme.of(context).appBarTheme.iconTheme?.shadows
          ),
          onPressed: () => Navigator.pop(context),
          splashRadius: 24,
          hoverColor: surfaceContainer,
        ),
        title: Text('OTISTA GYM',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: outline,
            height: 1.0,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 448),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon Container
                    Container(
                      width: 96,
                      height: 96,
                      margin: const EdgeInsets.only(bottom: 32),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF191C1D) : primaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: isDark
                            ? [
                                BoxShadow(
                                  color: primaryContainer.withValues(alpha: 0.3),
                                  blurRadius: 15,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.lock_reset,
                            size: 48,
                            color: isDark ? primaryContainer : Colors.white,
                          ),
                        ],
                      ),
                    ),
                    
                    // Typography Block
                    Text(
                      'Lupa Kata Sandi?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Masukkan nomor telepon yang terdaftar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        color: onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Input Field
                    TextFormField(
                      controller: _teleponController,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: onSurface,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Nomor Telepon',
                        hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.7)),
                        prefixIcon: Icon(Icons.phone_iphone, color: onSurfaceVariant),
                        filled: true,
                        fillColor: surfaceContainer,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: outline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: primaryContainer, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Nomor telepon wajib diisi' : null,
                    ),
                    const SizedBox(height: 32),
                    
                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _sedangMemuat ? null : _prosesReset,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryContainer,
                          foregroundColor: isDark ? Colors.black : const Color(0xFF022100),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 4,
                          shadowColor: primaryContainer.withValues(alpha: 0.3),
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
                                'KIRIM permintaan ubah sandi',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Help Link
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const HelpChatScreen()),
                        );
                      },
                      icon: Icon(Icons.help_outline, size: 16, color: onSurfaceVariant),
                      label: Text(
                        'Butuh Bantuan?',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: onSurfaceVariant,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: primaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



