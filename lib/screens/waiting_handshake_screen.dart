import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Halaman pembayaran (dummy/simulasi) — ganti dengan halaman asli sesuai kebutuhan
import 'catalog/dummy_payment_screen.dart';

class WaitingHandshakeScreen extends StatelessWidget {
  final String userId;
  final String trxId;

  const WaitingHandshakeScreen({
    super.key,
    required this.userId,
    required this.trxId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Proses Checkout')),
      body: StreamBuilder<DocumentSnapshot>(
        // MENDENGARKAN PERUBAHAN DATABASE SECARA REAL-TIME
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('riwayat_transaksi')
            .doc(trxId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Data transaksi tidak ditemukan.'));
          }

          // Ambil status terbaru
          String status = snapshot.data!['status'] ?? '';

          // LOGIKA 1: Jika sudah di-scan kasir, langsung arahkan ke Midtrans/Dummy Payment
          if (status == 'Handshake Sukses') {
            // Kita gunakan Future.microtask untuk berpindah halaman secara otomatis
            // setelah proses render UI (build) selesai agar tidak terjadi error.
            Future.microtask(() {
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  // GANTI dengan halaman Midtrans/Transfer BRI Dummy Anda
                  builder: (context) => DummyPaymentScreen(trxId: trxId),
                ),
              );
            });
            // Tampilkan loading sebentar saat proses pindah halaman
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Handshake berhasil! Mengalihkan ke pembayaran...'),
                ],
              ),
            );
          }

          // LOGIKA 2: Jika belum di-scan, tetap tampilkan QR Code
          String qrData = "TRX|$userId|$trxId";

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.handshake, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'Menunggu Handshake Kasir...',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tunjukkan QR ini ke staf resepsionis.',
                  style: TextStyle(
                    color: isDark ? Colors.grey : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 250.0,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

