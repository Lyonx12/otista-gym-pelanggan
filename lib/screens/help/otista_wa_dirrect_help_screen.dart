import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpChatScreen extends StatelessWidget {
  const HelpChatScreen({super.key});

  // Fungsi untuk membuka link WhatsApp secara otomatis
  Future<void> _bukaWhatsApp(BuildContext context) async {
    // Ganti dengan nomor WhatsApp Petugas Gym (Gunakan format internasional tanpa angka 0 di depan, contoh: 6281234567890)
    final String nomorWhatsApp = '6281234567890';
    final String pesan =
        'Halo Petugas Otista Gym, saya ingin bertanya mengenai layanan keanggotaan.';

    final Uri urlWhatsApp = Uri.parse(
      'https://wa.me/$nomorWhatsApp?text=${Uri.encodeComponent(pesan)}',
    );

    try {
      if (await canLaunchUrl(urlWhatsApp)) {
        await launchUrl(urlWhatsApp, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tidak dapat membuka WhatsApp. Pastikan aplikasi terpasang.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching WhatsApp: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final onSurface = isDark
        ? const Color(0xFFE1E3E4)
        : const Color(0xFF151C27);
    final onSurfaceVariant = isDark
        ? const Color(0xFFBACCB0)
        : const Color(0xFF3C4B35);
    final surfaceVariant = isDark
        ? const Color(0xFF323536)
        : const Color(0xFFDCE2F3);
    final backgroundColor = isDark
        ? const Color(0xFF111415)
        : const Color(0xFFF9F9FF);
    final outlineVariant = isDark
        ? const Color(0xFF3C4B35)
        : const Color(0xFFBACCB0);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('SUPPORT',
          style: theme.appBarTheme.titleTextStyle,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1.0,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Ambient Glow Background
          if (isDark)
            Positioned.fill(
              child: Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: primaryContainer.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primaryContainer.withValues(alpha: 0.1),
                        blurRadius: 120,
                        spreadRadius: 120,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 32.0,
                ),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Hero Icon
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E).withValues(alpha: 0.6)
                              : Colors.white.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: primaryContainer.withValues(alpha: 0.3),
                          ),
                          boxShadow: isDark
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 20,
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 20,
                                  ),
                                ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 128,
                              height: 128,
                              decoration: BoxDecoration(
                                color: primaryContainer.withValues(alpha: 0.05),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Icon(
                              Icons.forum,
                              size: 64,
                              color: primaryContainer,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Headline
                      Text(
                        'Butuh Bantuan Cepat?',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                          color: onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tim Support kami siap membantu Anda menyelesaikan masalah atau menjawab pertanyaan seputar keanggotaan dan jadwal latihan.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          color: onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Operational Hours Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E).withValues(alpha: 0.6)
                              : Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : outlineVariant.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.schedule, color: primaryContainer),
                                const SizedBox(width: 12),
                                Text(
                                  'Jam Operasional Support',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 20,
                                    color: primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : outlineVariant.withValues(alpha: 0.3),
                              height: 1,
                            ),
                            const SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Senin - Jumat',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '08:00 - 22:00',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Sabtu - Minggu',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '06:00 - 20:00',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : outlineVariant.withValues(alpha: 0.2),
                              height: 1,
                            ),
                            const SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Status Saat Ini',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16,
                                        color: onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Online',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _bukaWhatsApp(context),
                          icon: const Icon(Icons.chat),
                          label: const Text(
                            'CHAT DENGAN ADMIN (WHATSAPP)',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.0,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryContainer,
                            foregroundColor: const Color(0xFF000000),
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 4,
                            shadowColor: primaryContainer.withValues(
                              alpha: 0.4,
                            ),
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
    );
  }
}



