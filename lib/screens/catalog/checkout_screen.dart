import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/paket_model.dart';
import '../../services/firestore_service.dart';

class CheckoutScreen extends StatefulWidget {
  final PaketModel paket; // Menerima data paket dari halaman sebelumnya

  const CheckoutScreen({super.key, required this.paket});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _sedangMemuat = false;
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

    setState(() {
      _sedangMemuat = true; // Nyalakan animasi loading
    });

    // Mengirim data ke Firestore
    bool berhasil = await _firestoreService.bookingPaket(
      user.uid,
      widget.paket.idPaket,
      widget.paket.namaPaket,
    );

    if (mounted) {
      setState(() {
        _sedangMemuat = false; // Matikan animasi loading
      });

      if (berhasil) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan berhasil dibuat! Menunggu verifikasi Admin.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Kembali ke halaman Katalog setelah sukses
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuat pesanan. Periksa koneksi internet Anda.'),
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon Otista
        elevation: 2, 
        iconTheme: const IconThemeData(color: Colors.black), 
        title: const Text('Detail Pembayaran', 
          style: TextStyle(
            color: Colors.black, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Kartu Ringkasan Pesanan
          Card(
            color: warnaTema.surface,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF39FF14), width: 1), // Aksen Neon
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan Pesanan', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  Text(
                    widget.paket.namaPaket, // Menggunakan widget.paket karena sekarang di dalam State
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.paket.deskripsi),
                  const Divider(height: 30, color: Colors.grey),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Tagihan', style: TextStyle(fontSize: 16)),
                      Text(
                        'Rp ${widget.paket.harga}',
                        style: const TextStyle(
                          fontSize: 20, 
                          fontWeight: FontWeight.bold, 
                          color: Color(0xFF39FF14) // Hijau Neon
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          const Text('Metode Pembayaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          // Pilihan Pembayaran
          ListTile(
            tileColor: warnaTema.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            leading: const Icon(Icons.account_balance_wallet, color: Color(0xFF39FF14)),
            title: const Text('Transfer Bank / E-Wallet'),
            subtitle: const Text('Instruksi akan diberikan setelah konfirmasi'),
            trailing: const Icon(Icons.check_circle, color: Color(0xFF39FF14)),
          ),
        ],
      ),
      
      // Tombol Bayar Mengapung di Bawah
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ElevatedButton(
          onPressed: _sedangMemuat ? null : _prosesPembayaran,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: const Color(0xFF39FF14),
            foregroundColor: Colors.black,
            disabledBackgroundColor: Colors.grey.shade800,
          ),
          child: _sedangMemuat
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                )
              : const Text(
                  'Konfirmasi & Bayar', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
        ),
      ),
    );
  }
}