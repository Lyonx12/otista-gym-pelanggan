import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Wajib pasang package ini dulu via terminal

import '../../services/firestore_service.dart';
import '../../models/user_model.dart';

class MemberCardScreen extends StatelessWidget {
  const MemberCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;
    
    // Mengambil UID pengguna yang sedang login
    final userAuth = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text('KARTU MEMBER DIGITAL', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: StreamBuilder<UserModel?>(
            // Memantau data user secara real-time seperti di Dashboard
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer);
              }

              UserModel? userData = snapshot.data;
              String namaLengkap = userData?.namaLengkap ?? 'PELANGGAN GYM';
              bool isAktif = userData?.statusMember ?? false;
              String? paketAktif = userData?.paketAktif;
              
              // Menentukan warna berdasarkan paket berlangganan
              Color warnaPaket = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF39FF14) : const Color(0xFF106E00);
              if (isAktif && paketAktif != null) {
                String p = paketAktif.toLowerCase();
                if (p.contains('pelajar')) {
                  warnaPaket = const Color(0xFF00E5FF);
                } else if (p.contains('umum (1 bulan)')) {
                  warnaPaket = const Color(0xFFFFEA00);
                } else if (p.contains('umum (3 bulan)')) {
                  warnaPaket = const Color(0xFFFF9100);
                } else if (p.contains('umum (6 bulan)')) {
                  warnaPaket = const Color(0xFFAA00FF);
                } else if (p.contains('umum (1 tahun)')) {
                  warnaPaket = const Color(0xFFD50000);
                }
              }
              
              // Menggunakan UID Firebase sebagai isi dari QR Code
              String qrData = userAuth?.uid ?? 'GYM-UNKNOWN-ID';

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Efek Kartu Hologram/Neon (Warna berubah berdasarkan status dan paket)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: isAktif
                          ? warnaPaket.withValues(alpha: 0.05)
                          : Colors.redAccent.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: isAktif 
                              ? warnaPaket.withValues(alpha: 0.3)
                              : Colors.redAccent.withValues(alpha: 0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                      border: Border.all(
                        color: isAktif ? warnaPaket : Colors.redAccent, 
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'GYM ACCESS CARD',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 30),
                        
                        // --- GENERATOR QR CODE SUNGGUHAN ---
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          // QrImageView akan menerjemahkan text UID menjadi gambar kotak-kotak QR
                          child: QrImageView(
                            data: qrData,
                            version: QrVersions.auto,
                            size: 200.0,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        Text(
                          namaLengkap.toUpperCase(), // Nama dari Firebase
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ID: ${qrData.substring(0, 8).toUpperCase()}', // Menampilkan 8 digit awal UID
                          style: TextStyle(fontSize: 16, color: warnaTema.onSurface.withValues(alpha: 0.6)),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: userData?.paketMenungguAktivasi != null
                                ? Colors.orange.withValues(alpha: 0.2)
                                : (isAktif 
                                  ? warnaPaket.withValues(alpha: 0.2)
                                  : Colors.redAccent.withValues(alpha: 0.2)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            userData?.paketMenungguAktivasi != null
                                ? 'MENUNGGU AKTIVASI'
                                : (isAktif ? (paketAktif?.toUpperCase() ?? 'MEMBER AKTIF') : 'NON-AKTIF'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: userData?.paketMenungguAktivasi != null
                                  ? Colors.orange
                                  : (isAktif ? warnaPaket : Colors.redAccent),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  const Text(
                    'Tunjukkan QR Code ini kepada resepsionis\natau scan pada gerbang masuk otomatis.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}



