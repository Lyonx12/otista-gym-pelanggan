import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyClassesScreen extends StatelessWidget {
  const MyClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userAuth = FirebaseAuth.instance.currentUser;
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('KELAS TERJADWAL SAYA', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: userAuth == null
          ? Center(child: Text('Silakan login terlebih dahulu.', style: TextStyle(color: warnaTema.onSurface)))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userAuth.uid)
                  .collection('riwayat_booking')
                  .orderBy('waktu_booking', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 60, color: Colors.grey.shade800),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada kelas yang di-booking.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                var daftarBooking = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftarBooking.length,
                  itemBuilder: (context, index) {
                    var doc = daftarBooking[index];
                    var data = doc.data() as Map<String, dynamic>;

                    String kodeBooking = doc.id;
                    String kodeJadwal = data['kode_jadwal'] ?? '';
                    String namaKelas = data['nama_kelas'] ?? 'Kelas Gym';
                    String jam = data['jam'] ?? '00:00 - 00:00';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: warnaTema.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade800),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.fitness_center, color: Theme.of(context).colorScheme.primaryContainer, size: 30),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  namaKelas,
                                  style: TextStyle(
                                    color: warnaTema.onSurface,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Jam: $jam',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          // Tombol Batalkan Booking
                          IconButton(
                            icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                            onPressed: () async {
                              bool? konfirmasi = await showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: warnaTema.surface,
                                  title: Text('BATALKAN KELAS?', style: TextStyle(color: warnaTema.onSurface)),
                                  content: const Text(
                                    'Kuota Anda akan dikembalikan dan kursi akan dilepas.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Ya, Batalkan', style: TextStyle(color: Colors.redAccent)),
                                    ),
                                  ],
                                ),
                              );

                              if (konfirmasi == true) {
                                try {
                                  // 1. Kurangi kuota terisi di jadwal_kelas (-1)
                                  if (kodeJadwal.isNotEmpty) {
                                    await FirebaseFirestore.instance
                                        .collection('jadwal_kelas')
                                        .doc(kodeJadwal)
                                        .update({
                                      'kuota_terisi': FieldValue.increment(-1),
                                    });
                                  }

                                  // 2. Hapus dokumen riwayat booking dari user
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(userAuth.uid)
                                      .collection('riwayat_booking')
                                      .doc(kodeBooking)
                                      .delete();

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Booking kelas berhasil dibatalkan.'),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Gagal membatalkan: $e'), backgroundColor: Colors.red),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}


