import 'package:flutter/material.dart';

/// Halaman pembayaran sederhana (dummy/simulasi) yang menerima ID transaksi.
/// Diganti dengan halaman pembayaran Midtrans / Transfer BRI yang sesungguhnya
/// sesuai kebutuhan aplikasi.
class DummyPaymentScreen extends StatefulWidget {
  final String trxId;

  const DummyPaymentScreen({super.key, required this.trxId});

  @override
  State<DummyPaymentScreen> createState() => _DummyPaymentScreenState();
}

class _DummyPaymentScreenState extends State<DummyPaymentScreen> {
  bool _sedangMemproses = false;

  void _prosesPembayaran() {
    setState(() => _sedangMemproses = true);

    // Simulasi pemrosesan pembayaran (mis. koneksi ke Midtrans)
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      setState(() => _sedangMemproses = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil (Simulasi)!'),
          backgroundColor: Colors.green,
        ),
      );

      // Kembali ke halaman utama setelah pembayaran "berhasil"
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF111415)
          : const Color(0xFFF9F9FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? const Color(0xFFBACCB0) : const Color(0xFF3C4B35),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('SECURE CHECKOUT',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12, // text-xs
            fontWeight: FontWeight.w600,
            letterSpacing: 2.0, // tracking-widest
            color: isDark ? const Color(0xFFBACCB0) : const Color(0xFF3C4B35),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Glow for Dark Mode / Decoration for Light Mode
          if (isDark)
            Positioned(
              top: -100,
              left: MediaQuery.of(context).size.width / 2 - 200,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  color: primaryContainer.withValues(alpha: 0.05),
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

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 480), // max-w-lg
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF282A2B).withValues(alpha: 0.6)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : colorScheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                    boxShadow: isDark
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 32,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 30,
                              offset: const Offset(0, 8),
                            ),
                          ],
                  ),
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF323536)
                              : const Color(0xFFDCE2F3),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : colorScheme.onSurface.withValues(alpha: 0.05),
                          ),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 0))
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.account_balance_wallet,
                            size: 48,
                            color: primaryContainer,
                            shadows: [
                              Shadow(
                                color: primaryContainer.withValues(alpha: 0.5),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Titles
                      Text(
                        'Selesaikan Pembayaran',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                          color: isDark
                              ? const Color(0xFFE1E3E4)
                              : const Color(0xFF151C27),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Review your transaction details below before completing the payment process.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          color: isDark
                              ? const Color(0xFFBACCB0)
                              : const Color(0xFF3C4B35),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Details Bento
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0C0F10).withValues(alpha: 0.5)
                              : const Color(0xFFF0F3FF).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF3C4B35).withValues(alpha: 0.3)
                                : const Color(
                                    0xFFBACCB0,
                                  ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Transaction ID
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Transaction ID',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: isDark
                                        ? const Color(0xFFBACCB0)
                                        : const Color(0xFF3C4B35),
                                  ),
                                ),
                                Text(
                                  widget.trxId,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                    color: isDark
                                        ? const Color(0xFFE1E3E4)
                                        : const Color(0xFF151C27),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: isDark
                                  ? const Color(
                                      0xFF3C4B35,
                                    ).withValues(alpha: 0.3)
                                  : const Color(
                                      0xFFBACCB0,
                                    ).withValues(alpha: 0.3),
                              height: 1,
                            ),
                            const SizedBox(height: 16),

                            // Merchant
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Merchant',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: isDark
                                        ? const Color(0xFFBACCB0)
                                        : const Color(0xFF3C4B35),
                                  ),
                                ),
                                Text(
                                  'OTISTA GYM',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: isDark
                                        ? const Color(0xFFE1E3E4)
                                        : const Color(0xFF151C27),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: isDark
                                  ? const Color(
                                      0xFF3C4B35,
                                    ).withValues(alpha: 0.3)
                                  : const Color(
                                      0xFFBACCB0,
                                    ).withValues(alpha: 0.3),
                              height: 1,
                            ),
                            const SizedBox(height: 16),

                            // Total Payment
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Text(
                                    'Total Payment',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: isDark
                                          ? const Color(0xFFBACCB0)
                                          : const Color(0xFF3C4B35),
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'STATUS',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: primaryContainer,
                                      ),
                                    ),
                                    Text(
                                      'Menunggu...',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.w800,
                                        fontSize: 20,
                                        color: primaryContainer,
                                        shadows: [
                                          Shadow(
                                            color: primaryContainer.withValues(
                                              alpha: 0.3,
                                            ),
                                            blurRadius: 5,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
                        child: ElevatedButton(
                          onPressed: _sedangMemproses
                              ? null
                              : _prosesPembayaran,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryContainer,
                            foregroundColor: isDark
                                ? const Color(0xFF111415)
                                : const Color(0xFF111415),
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 4,
                            shadowColor: primaryContainer.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          child: _sedangMemproses
                              ? SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'KONFIRMASI & BAYAR',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.arrow_forward, size: 24),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock,
                            size: 16,
                            color: isDark
                                ? const Color(0xFFBACCB0)
                                : const Color(0xFF3C4B35),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Secure encrypted transaction',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: isDark
                                  ? const Color(0xFFBACCB0)
                                  : const Color(0xFF3C4B35),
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



