import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScanHandshakeScreen extends StatefulWidget {
  const ScanHandshakeScreen({super.key});

  @override
  State<ScanHandshakeScreen> createState() => _ScanHandshakeScreenState();
}

class _ScanHandshakeScreenState extends State<ScanHandshakeScreen> {
  bool _isProcessing = false;

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        String qrData = barcode.rawValue!;
        
        // Cek apakah formatnya benar: TRX|userId|trxId
        if (qrData.startsWith("TRX|")) {
          setState(() {
            _isProcessing = true; // Kunci scanner agar tidak dobel scan
          });

          List<String> parts = qrData.split('|');
          String userId = parts[1];
          String trxId = parts[2];

          try {
            // UBAH STATUS DI DATABASE (Inilah yang memicu HP Pelanggan berubah otomatis)
            await FirebaseFirestore.instance
                .collection('users')
                .doc(userId)
                .collection('riwayat_transaksi')
                .doc(trxId)
                .update({'status': 'Handshake Sukses'});

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Handshake Berhasil! Pelanggan dialihkan ke Pembayaran.'), backgroundColor: Colors.green),
              );
              Navigator.pop(context); // Tutup halaman scanner kasir
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal handshake: $e'), backgroundColor: Colors.red),
              );
              setState(() => _isProcessing = false);
            }
          }
          break; // Keluar dari loop setelah sukses mendeteksi 1 barcode valid
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Handshake Pelanggan')),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: _onDetect,
          ),
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.green),
                    SizedBox(height: 16),
                    Text('Menghubungkan...', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}