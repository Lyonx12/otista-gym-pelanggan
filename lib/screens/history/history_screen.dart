import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/empty_state_widget.dart';

// Wajib import halaman detail agar bisa ditekan
import 'history_detail_screen.dart'; 

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userAuth = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.black, // Tema gelap konsisten
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon Otista
        elevation: 2, 
        iconTheme: const IconThemeData(color: Colors.black), 
        title: const Text('Riwayat Transaksi', 
          style: TextStyle(
            color: Colors.black, 
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: userAuth == null
          ? const Center(
              child: Text(
                'Silakan login terlebih dahulu.', 
                style: TextStyle(color: Colors.white)
              )
            )
          : StreamBuilder<QuerySnapshot>(
              // Menarik data transaksi khusus untuk user yang sedang login
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userAuth.uid)
                  .collection('riwayat_transaksi')
                  .orderBy('tanggal_booking', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                // Saat data sedang dimuat
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)));
                }
                
                // Jika data kosong
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const EmptyStateWidget(pesan: 'Belum ada riwayat transaksi.');
                }

                // Jika ada data, buat daftar kartu
                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;

                    String judul = data['nama_paket'] ?? 'Paket Tidak Diketahui';
                    String status = data['status'] ?? 'Menunggu Pembayaran';
                    String harga = data['harga'] != null ? 'Rp ${data['harga']}' : '-'; 

                    // Konversi Timestamp Firebase ke DateTime Flutter
                    String tanggal = 'Tanggal Tidak Diketahui';
                    if (data['tanggal_booking'] != null) {
                      DateTime dt = (data['tanggal_booking'] as Timestamp).toDate();
                      tanggal = '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
                    }

                    // Logika penentuan warna otomatis berdasarkan kata status
                    Color warnaStatus = Colors.orange; // Default: Menunggu
                    String statusLower = status.toLowerCase();
                    if (statusLower.contains('lunas') || statusLower.contains('selesai') || statusLower.contains('aktif')) {
                      warnaStatus = const Color(0xFF39FF14); // Hijau
                    } else if (statusLower.contains('batal') || statusLower.contains('gagal')) {
                      warnaStatus = Colors.redAccent; // Merah
                    }

                    // MEMBUNGKUS KARTU DENGAN GESTURE DETECTOR AGAR BISA DIKLIK
                    return GestureDetector(
                      onTap: () {
                        // Navigasi ke halaman detail sambil membawa data transaksi
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HistoryDetailScreen(
                              judul: judul,
                              tanggal: tanggal,
                              harga: harga,
                              status: status.toUpperCase(),
                            ),
                          ),
                        );
                      },
                      child: _buatKartuRiwayat(
                        context: context,
                        judul: judul,
                        tanggal: tanggal,
                        harga: harga,
                        status: status.toUpperCase(), // Paksa kapital semua agar tegas
                        warnaStatus: warnaStatus,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // Fungsi pembuat kartu riwayat asli milikmu
  Widget _buatKartuRiwayat({
    required BuildContext context,
    required String judul,
    required String tanggal,
    required String harga,
    required String status,
    required Color warnaStatus,
  }) {
    final warnaPermukaan = Theme.of(context).colorScheme.surface;
    
    return Card(
      color: warnaPermukaan,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                Text(harga, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF39FF14))),
              ],
            ),
            const SizedBox(height: 8),
            Text(tanggal, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: warnaStatus.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: warnaStatus, width: 1),
              ),
              child: Text(
                status, 
                style: TextStyle(color: warnaStatus, fontSize: 10, fontWeight: FontWeight.bold)
              ),
            ),
          ],
        ),
      ),
    );
  }
}