import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/currency_format.dart';

import '../../models/paket_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/transaction_helper.dart';

class CheckoutScreen extends StatefulWidget {
  final PaketModel paket; // Menerima data paket dari halaman sebelumnya

  const CheckoutScreen({super.key, required this.paket});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _sedangMemuat = false;
  String _metodePembayaran = 'Transfer Bank (BCA)'; // Default
  final FirestoreService _firestoreService = FirestoreService();

  // Fungsi untuk memproses pesanan ke Firebase
  void _prosesPembayaran() async {
    final user = FirebaseAuth.instance.currentUser;

    // Keamanan tambahan: Pastikan user benar-benar ada
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi telah habis. Silakan login kembali.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_metodePembayaran != 'Cash') {
      TransactionHelper.tampilkanDialogPrototype(context);
      return;
    }

    setState(() {
      _sedangMemuat = true; // Nyalakan animasi loading
    });

    // Mengirim data ke Firestore
    bool berhasil = await _firestoreService.bookingPaket(
      user.uid,
      widget.paket.kodePaket,
      widget.paket.namaPaket,
      _metodePembayaran,
    );

    if (mounted) {
      setState(() {
        _sedangMemuat = false; // Matikan animasi loading
      });

      if (berhasil) {
        String pesanSukses = _metodePembayaran == 'Cash' 
            ? 'Pesanan berhasil dibuat! Selesaikan pembayaran di kasir.'
            : 'Pembayaran berhasil! Silakan ke gym untuk scan QR dan aktivasi paket.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesanSukses)),
        );
        Navigator.pop(context); // Kembali ke halaman Katalog setelah sukses
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal membuat pesanan. Periksa koneksi internet Anda.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;

    // Format harga to add thousand separators if needed, for now just string
    String formattedHarga = CurrencyFormat.convertToIdr(widget.paket.harga);
    String kodeTrx =
        "TRX-${widget.paket.kodePaket.length > 5 ? widget.paket.kodePaket.substring(0, 5).toUpperCase() : widget.paket.kodePaket.toUpperCase()}";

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
            color: Theme.of(context).appBarTheme.iconTheme?.color,
            shadows: Theme.of(context).appBarTheme.iconTheme?.shadows,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('PEMBAYARAN',
          style: Theme.of(context).appBarTheme.titleTextStyle,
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
                            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 0)) // simplistic inner shadow approx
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
                                  kodeTrx,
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

                            // Item Details (Added logic from existing screen)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Item',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: isDark
                                        ? const Color(0xFFBACCB0)
                                        : const Color(0xFF3C4B35),
                                  ),
                                ),
                                Text(
                                  widget.paket.namaPaket,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w600,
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

                            // Metode Pembayaran
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Metode Pembayaran',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: isDark
                                        ? const Color(0xFFBACCB0)
                                        : const Color(0xFF3C4B35),
                                  ),
                                ),
                                DropdownButton<String>(
                                  value: _metodePembayaran,
                                  dropdownColor: isDark ? const Color(0xFF282A2B) : Colors.white,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27),
                                  ),
                                  underline: Container(
                                    height: 1,
                                    color: primaryContainer,
                                  ),
                                  onChanged: (String? newValue) {
                                    if (newValue != null) {
                                      setState(() {
                                        _metodePembayaran = newValue;
                                      });
                                    }
                                  },
                                  items: <String>['Transfer Bank (BCA)', 'Gopay', 'OVO', 'Cash']
                                      .map<DropdownMenuItem<String>>((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value),
                                    );
                                  }).toList(),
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
                                      formattedHarga,
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.w800,
                                        fontSize: 28,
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
                          onPressed: _sedangMemuat ? null : _prosesPembayaran,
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
                          child: _sedangMemuat
                              ? const SizedBox(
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
                                      'BAYAR SEKARANG',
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



