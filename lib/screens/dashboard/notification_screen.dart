import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/empty_state_widget.dart'; // Menggunakan widget kosong bawaan yang sudah ada[cite: 1]

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userAuth = FirebaseAuth.instance.currentUser;
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar( 
        elevation: 2,
        title: Text('NOTIFIKASI', 
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
      ),
      // Menggunakan StreamBuilder untuk menarik data notifikasi secara real-time dari Firestore
      body: userAuth == null
          ? Center(
              child: Text(
                'Silakan login terlebih dahulu.',
                style: TextStyle(color: warnaTema.onSurface),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userAuth.uid)
                  .collection('notifikasi')
                  .orderBy('waktu', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                // Status 1: Sedang memuat data
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer),
                  );
                }

                // Status 2: Data kosong
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const EmptyStateWidget(pesan: 'Belum ada notifikasi baru untuk Anda.');
                }

                // Status 3: Tampilkan daftar notifikasi
                var daftarNotifikasi = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: daftarNotifikasi.length,
                  itemBuilder: (context, index) {
                    var doc = daftarNotifikasi[index];
                    var notif = doc.data() as Map<String, dynamic>;

                    String judul = notif['judul'] ?? 'Informasi Gym';
                    String pesan = notif['pesan'] ?? '';
                    bool belumDibaca = notif['belum_dibaca'] ?? true;

                    // Konversi Timestamp Firebase ke format teks waktu
                    String waktuStr = 'Baru saja';
                    if (notif['waktu'] != null) {
                      DateTime dt = (notif['waktu'] as Timestamp).toDate();
                      waktuStr = '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
                    }

                    return _buatKartuNotif(
                      context,
                      kodeDoc: doc.id,
                      uidUser: userAuth.uid,
                      ikon: Icons.notifications_active,
                      warnaIkon: Theme.of(context).colorScheme.primaryContainer,
                      judul: judul,
                      pesan: pesan,
                      waktu: waktuStr,
                      belumDibaca: belumDibaca,
                    );
                  },
                );
              },
            ),
    );
  }

  // Fungsi Pembantu Pembuat Kartu Notifikasi
  Widget _buatKartuNotif(
    BuildContext context, {
    required String kodeDoc,
    required String uidUser,
    required IconData ikon, 
    required Color warnaIkon, 
    required String judul, 
    required String pesan, 
    required String waktu, 
    required bool belumDibaca,
  }) {
    final warnaTema = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () async {
        // Logika Interaktif: Jika diklik dan statusnya belum dibaca, ubah jadi sudah dibaca di Firebase
        if (belumDibaca) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uidUser)
              .collection('notifikasi')
              .doc(kodeDoc)
              .update({'belum_dibaca': false});
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: belumDibaca 
              ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.05) 
              : Theme.of(context).brightness == Brightness.dark ? const Color(0xFF3C3D40) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: belumDibaca 
                ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3) 
                : Colors.grey.withValues(alpha: 0.1),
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
              color: warnaTema.onSurface,
            ),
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
              ? Icon(Icons.circle, color: Theme.of(context).colorScheme.primaryContainer, size: 10) 
              : null,
        ),
      ),
    );
  }
}



