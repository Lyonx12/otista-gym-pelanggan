import 'package:flutter/material.dart';
import '../../widgets/empty_state_widget.dart'; // Import Empty State

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // SIMULASI DATA: 
    // Jika ingin mengetes tampilan kosong, hapus semua isi di dalam kurung siku [] ini.
    final List<Map<String, dynamic>> daftarNotifikasi = [
      {
        'ikon': Icons.campaign,
        'warnaIkon': Colors.orange,
        'judul': 'Promo Spesial Akhir Pekan!',
        'pesan': 'Dapatkan diskon 20% untuk semua produk suplemen di resepsionis. Tunjukkan pesan ini.',
        'waktu': 'Baru saja',
        'belumDibaca': true,
      },
      {
        'ikon': Icons.check_circle,
        'warnaIkon': const Color(0xFF39FF14),
        'judul': 'Pembayaran Berhasil',
        'pesan': 'Pembayaran untuk "Paket 1 Bulan" telah kami terima. Selamat berlatih!',
        'waktu': '2 hari yang lalu',
        'belumDibaca': false,
      },
      {
        'ikon': Icons.event_available,
        'warnaIkon': Colors.blueAccent,
        'judul': 'Pengingat Kelas',
        'pesan': 'Kelas "Power Lifting" Anda akan dimulai dalam 2 jam.',
        'waktu': '5 hari yang lalu',
        'belumDibaca': false,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.black, // Background hitam konsisten
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon Otista
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Notifikasi', 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      // LOGIKA EMPTY STATE DITERAPKAN DI SINI
      body: daftarNotifikasi.isEmpty
          ? const EmptyStateWidget(pesan: 'Belum ada notifikasi baru untuk Anda.')
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: daftarNotifikasi.length,
              itemBuilder: (context, index) {
                final notif = daftarNotifikasi[index];
                return _buatKartuNotif(
                  context,
                  ikon: notif['ikon'],
                  warnaIkon: notif['warnaIkon'],
                  judul: notif['judul'],
                  pesan: notif['pesan'],
                  waktu: notif['waktu'],
                  belumDibaca: notif['belumDibaca'],
                );
              },
            ),
    );
  }

  Widget _buatKartuNotif(BuildContext context, {
    required IconData ikon, 
    required Color warnaIkon, 
    required String judul, 
    required String pesan, 
    required String waktu, 
    required bool belumDibaca
  }) {
    final warnaTema = Theme.of(context).colorScheme;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: belumDibaca 
            ? const Color(0xFF39FF14).withValues(alpha: 0.05) 
            : warnaTema.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: belumDibaca 
              ? const Color(0xFF39FF14).withValues(alpha: 0.3) 
              : Colors.grey.withValues(alpha: 0.1)
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: warnaIkon.withValues(alpha: 0.15),
          child: Icon(ikon, color: warnaIkon),
        ),
        title: Text(
          judul, 
          style: TextStyle(
            fontWeight: belumDibaca ? FontWeight.bold : FontWeight.normal, 
            fontSize: 16,
            color: Colors.white,
          )
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pesan, 
                style: TextStyle(color: Colors.grey.shade400, height: 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                waktu, 
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        trailing: belumDibaca 
            ? const Icon(Icons.circle, color: Color(0xFF39FF14), size: 10) 
            : null,
      ),
    );
  }
}