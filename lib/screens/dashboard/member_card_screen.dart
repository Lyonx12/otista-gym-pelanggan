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
        title: const Text('Kartu Member Digital', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: StreamBuilder<UserModel?>(
            // Memantau data user secara real-time seperti di Dashboard
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator(color: Color(0xFF39FF14));
              }

              UserModel? userData = snapshot.data;
              String namaLengkap = userData?.namaLengkap ?? 'PELANGGAN GYM';
              bool isAktif = userData?.statusMember ?? false;
              
              // Menggunakan UID Firebase sebagai isi dari QR Code
              String qrData = userAuth?.uid ?? 'GYM-UNKNOWN-ID';

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Efek Kartu Hologram/Neon (Warna berubah berdasarkan status)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: warnaTema.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          // Bayangan Neon menyala (Hijau jika aktif, Merah jika non-aktif)
                          color: isAktif 
                              ? const Color(0xFF39FF14).withValues(alpha: 0.3)
                              : Colors.redAccent.withValues(alpha: 0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                      border: Border.all(
                        color: isAktif ? const Color(0xFF39FF14) : Colors.redAccent, 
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
                            // Menambahkan sedikit logo di tengah QR (opsional, bisa dihapus jika error)
                            embeddedImage: const AssetImage('assets/images/logo_otista.png'),
                            embeddedImageStyle: const QrEmbeddedImageStyle(
                              size: Size(40, 40),
                            ),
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
                            color: isAktif 
                                ? const Color(0xFF39FF14).withValues(alpha: 0.2)
                                : Colors.redAccent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isAktif ? 'MEMBER AKTIF' : 'NON-AKTIF',
                            style: TextStyle(
                              color: isAktif ? const Color(0xFF39FF14) : Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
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