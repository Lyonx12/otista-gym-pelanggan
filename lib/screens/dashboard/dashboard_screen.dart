import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import 'member_card_screen.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;
    
    // Instansiasi layanan Firebase
    final userAuth = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    // --- LOGIKA SAPAAN WAKTU ---
    String sapaanWaktu;
    var jam = DateTime.now().hour;
    if (jam < 12) {
      sapaanWaktu = 'Selamat Pagi ☕';
    } else if (jam < 17) {
      sapaanWaktu = 'Selamat Siang 🔥';
    } else {
      sapaanWaktu = 'Selamat Malam 🌙';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // ==========================================================
          // KARTU MEMBER (REAL-TIME STREAM BUILDER)
          // ==========================================================
          StreamBuilder<UserModel?>(
            // Memantau dokumen user yang sedang login secara real-time
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              // Jika data masih dijemput dari server
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Card(
                  color: warnaTema.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: const SizedBox(
                    height: 150,
                    child: Center(
                      child: CircularProgressIndicator(color: Color(0xFF39FF14)),
                    ),
                  ),
                );
              }

              // Mengekstrak data user (jika ada)
              UserModel? userData = snapshot.data;
              String namaPanggilan = userData?.namaLengkap.split(' ').first ?? 'Member';
              bool isAktif = userData?.statusMember ?? false;

              return Card(
                color: warnaTema.surface,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isAktif ? const Color(0xFF39FF14) : Colors.redAccent, 
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '$sapaanWaktu,\n$namaPanggilan!', // Sapaan + Nama Firebase
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: warnaTema.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.qr_code_scanner,
                              color: isAktif ? const Color(0xFF39FF14) : Colors.grey,
                              size: 30,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MemberCardScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // LABEL STATUS DINAMIS
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isAktif 
                              ? const Color(0xFF39FF14).withValues(alpha: 0.15)
                              : Colors.redAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isAktif ? const Color(0xFF39FF14) : Colors.redAccent,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          isAktif ? 'STATUS: MEMBER AKTIF' : 'STATUS: NON-AKTIF',
                          style: TextStyle(
                            color: isAktif ? const Color(0xFF39FF14) : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // TANGGAL BERLAKU DINAMIS
                      Text(
                        isAktif && userData?.tanggalBerakhirMember != null
                            ? 'Berlaku s/d: ${userData!.tanggalBerakhirMember!.day}/${userData.tanggalBerakhirMember!.month}/${userData.tanggalBerakhirMember!.year}'
                            : 'Silakan beli paket untuk mengaktifkan member',
                        style: TextStyle(
                          color: warnaTema.onSurface.withValues(alpha: 0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),
          Text(
            'Informasi Gym',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: warnaTema.onSurface,
            ),
          ),
          const SizedBox(height: 12),

          // Banner Promo
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: warnaTema.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bolt, size: 50, color: Color(0xFF39FF14)),
                  SizedBox(height: 8),
                  Text(
                    'PROMO: Diskon Suplemen 20%',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kelas Hari Ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: warnaTema.onSurface,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(color: Color(0xFF39FF14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Daftar Kelas
          SizedBox(
            height: 160,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buatKartuKelas(context, 'Zumba Core', '16:00 - 17:30', 'Instruktur: Coach Rina', '15/20', Icons.music_note),
                _buatKartuKelas(context, 'Power Lifting', '18:30 - 20:00', 'Instruktur: Coach Budi', '8/10', Icons.fitness_center),
                _buatKartuKelas(context, 'Night Yoga', '20:00 - 21:00', 'Instruktur: Coach Maya', '5/15', Icons.self_improvement),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buatKartuKelas(BuildContext context, String nama, String jam, String instruktur, String kuota, IconData ikon) {
    final warnaTema = Theme.of(context).colorScheme;

    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaTema.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade800),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: const Color(0xFF39FF14)),
              const SizedBox(width: 8),
              Text(
                nama,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(jam, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Text(instruktur, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kuota: $kuota', style: const TextStyle(fontSize: 12)),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: warnaTema.surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (BuildContext context) {
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40, height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade600,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Icon(Icons.info_outline, size: 50, color: Color(0xFF39FF14)),
                            const SizedBox(height: 16),
                            Text(
                              'Konfirmasi Kelas',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: warnaTema.onSurface),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Apakah Anda yakin ingin mem-booking kelas $nama pada pukul $jam?',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Berhasil mem-booking kelas!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF39FF14),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('Ya, Booking Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF39FF14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Ikut',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}