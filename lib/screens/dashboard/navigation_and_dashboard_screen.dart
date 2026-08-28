import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async'; // Ditambahkan untuk fungsi Timer otomatis[cite: 1]
import 'package:provider/provider.dart';
import '../../utils/currency_format.dart';

import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import 'member_qr_virtual_card_screen.dart';
import 'notification_screen.dart';
import 'carousel_detail_screen.dart';
import '../catalog/package_detail_screen.dart';
import '../classes/my_classes_screen.dart';
import '../../widgets/header_logo.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    
    final userAuth = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    String sapaanWaktu;
    var jam = DateTime.now().hour;
    if (jam < 12) {
      sapaanWaktu = 'Selamat Pagi,';
    } else if (jam < 17) {
      sapaanWaktu = 'Selamat Siang,';
    } else {
      sapaanWaktu = 'Selamat Malam,';
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colorScheme.surface.withValues(alpha: 0.9),
        surfaceTintColor: Colors.transparent,
        title: Text(
          'BERANDA UTAMA',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        automaticallyImplyLeading: false,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.notifications_none, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()));
                },
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 16.0,
          bottom: kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 16.0,
        ),
        children: [
          StreamBuilder<UserModel?>(
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: CircularProgressIndicator(color: colorScheme.primaryContainer)),
                );
              }

              UserModel? userData = snapshot.data;
              String namaPanggilan = userData?.namaLengkap ?? 'Member';

              bool isAktif = userData?.statusMember ?? false;
              if (isAktif && userData?.tanggalBerakhirMember != null) {
                if (DateTime.now().isAfter(userData!.tanggalBerakhirMember!)) {
                  isAktif = false;
                }
              }

              return Container(
                decoration: BoxDecoration(
                  color: isDark 
                      ? const Color(0xFF106E00).withValues(alpha: 0.05) 
                      : const Color(0xFF39FF14).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark 
                        ? const Color(0xFF39FF14).withValues(alpha: 0.5) 
                        : const Color(0xFF106E00).withValues(alpha: 0.5), 
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark 
                          ? const Color(0xFF39FF14).withValues(alpha: 0.3)
                          : const Color(0xFF106E00).withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ],
                ),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sapaanWaktu,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                namaPanggilan,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (isAktif)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text('PRO', style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? colorScheme.primaryContainer.withValues(alpha: 0.15) : const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.qr_code_scanner,
                              color: colorScheme.primary,
                              size: 48,
                            ),
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const MemberCardScreen()));
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAktif ? 'STATUS: MEMBER AKTIF' : 'STATUS: NON-AKTIF',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Berlaku s/d', style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12, fontFamily: 'Inter')),
                              Text(
                                isAktif && userData?.tanggalBerakhirMember != null
                                    ? '${userData!.tanggalBerakhirMember!.day} ${_getMonthName(userData.tanggalBerakhirMember!.month)} ${userData.tanggalBerakhirMember!.year}'
                                    : '-',
                                style: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Inter'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Informasi Kelas Hari Ini',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<UserModel?>(
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              int sisaKuota = snapshot.data?.sisaKuotaPertemuan ?? 0;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('sisa kuota kelas gym anda saat ini', style: TextStyle(color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500, fontSize: 12)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('$sisaKuota', style: TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.bold, fontSize: 20, color: colorScheme.onSurface)),
                        Text('/20', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('jadwal_kelas').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Belum ada jadwal kelas aktif hari ini.', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  );
                }

                var daftarKelas = snapshot.data!.docs;
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: daftarKelas.length,
                  itemBuilder: (context, index) {
                    var doc = daftarKelas[index];
                    var data = doc.data() as Map<String, dynamic>;
                    String namaKelas = data['nama_kelas'] ?? 'Kelas Gym';
                    String jamKelas = data['jam'] ?? '00:00 - 00:00';
                    String instruktur = data['instruktur'] ?? 'Instruktur';
                    int kuotaTerisi = (data['kuota_terisi'] as num?)?.toInt() ?? 0;
                    int kuotaMaks = (data['kuota_maksimal'] as num?)?.toInt() ?? 20;
                    String teksKuota = kuotaMaks == 0 ? 'Tanpa Batas' : 'Sisa ${kuotaMaks - kuotaTerisi} slot';
                    IconData ikon = Icons.fitness_center;
                    return _buatKartuKelasFirebase(context, doc.id, namaKelas, jamKelas, 'Coach $instruktur', teksKuota, ikon, kuotaMaks == 0 || kuotaTerisi < kuotaMaks);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Informasi Gym',
            style: TextStyle(fontFamily: 'Montserrat', fontSize: 20, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
          ),
          const SizedBox(height: 16),
          const BannerPromoCarousel(),
          const SizedBox(height: 32),
          StreamBuilder<UserModel?>(
            stream: userAuth != null ? firestoreService.streamProfilUser(userAuth.uid) : const Stream.empty(),
            builder: (context, snapshot) {
              bool isAktif = snapshot.data?.statusMember ?? false;
              if (isAktif && snapshot.data?.tanggalBerakhirMember != null && DateTime.now().isAfter(snapshot.data!.tanggalBerakhirMember!)) {
                isAktif = false;
              }
              return PalettePaketGym(isMemberAktif: isAktif, namaPaketAktif: snapshot.data?.paketAktif);
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  // ==========================================================
  // FUNGSI PEMBANTU KARTU KELAS (FIREBASE INTEGRATED)
  // ==========================================================
  Widget _buatKartuKelasFirebase(
    BuildContext context,
    String kodeJadwal,
    String nama,
    String jam,
    String instruktur,
    String kuota,
    IconData ikon,
    bool bisaBooking,
  ) {
    final warnaTema = Theme.of(context).colorScheme;


    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaTema.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warnaTema.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -4,
            right: -4,
            child: Opacity(
              opacity: 0.1,
              child: Icon(ikon, size: 60, color: warnaTema.primary),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: warnaTema.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 2,
                        )
                      ],
                    ),
                    child: Text(
                      jam.split(' - ')[0], // Start time only
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: warnaTema.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    '60 Min',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: warnaTema.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                nama,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: warnaTema.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.person, size: 14, color: warnaTema.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      instruktur,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: warnaTema.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    kuota,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: warnaTema.primary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      if (!bisaBooking) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Maaf, kuota kelas ini sudah penuh!'), backgroundColor: Colors.red),
                        );
                        return;
                      }
    
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
                        
                        // FIX: handle if status_member is string 'aktif' or boolean true
                        bool isMember = false;
                        if (userDoc.data()?['status_member'] is bool) {
                          isMember = userDoc.data()?['status_member'];
                        } else if (userDoc.data()?['status_member'] is String) {
                          isMember = userDoc.data()?['status_member'] == 'true' || userDoc.data()?['status_member'] == 'aktif';
                        }
                        
                        int sisaKuota = userDoc.data()?['sisa_kuota_pertemuan'] ?? 0;

                        if (!isMember || sisaKuota <= 0) {
                          if (context.mounted) {
                            _tampilkanDialogLangganan(context, warnaTema);
                          }
                          return;
                        }
                      }
    
                      if (!context.mounted) return;
    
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
                                Icon(Icons.event_available, size: 50, color: Theme.of(context).colorScheme.primaryContainer),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Konfirmasi Booking Kelas',
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: warnaTema.onSurface),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Ikuti kelas $nama pada pukul $jam?\nKuota kelas akan berkurang 1.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.pop(context);
                                      try {
                                        await FirebaseFirestore.instance
                                            .collection('jadwal_kelas')
                                            .doc(kodeJadwal)
                                            .update({
                                          'kuota_terisi': FieldValue.increment(1),
                                        });
    
                                        final user = FirebaseAuth.instance.currentUser;
                                        if (user != null) {
                                          // Tambahkan riwayat booking
                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(user.uid)
                                              .collection('riwayat_booking')
                                              .add({
                                            'kode_jadwal': kodeJadwal,
                                            'nama_kelas': nama,
                                            'jam': jam,
                                            'waktu_booking': FieldValue.serverTimestamp(),
                                          });

                                          // Kurangi kuota pengguna
                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(user.uid)
                                              .update({
                                            'sisa_kuota_pertemuan': FieldValue.increment(-1),
                                          });
                                        }
    
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Berhasil mem-booking kelas! Sampai jumpa di gym.'),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Gagal booking: $e'), backgroundColor: Colors.red),
                                          );
                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                    child: const Text('Ya, Amankan Kursi Saya', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: bisaBooking ? warnaTema.primaryContainer : Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        bisaBooking ? 'Ikut' : 'Penuh',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: bisaBooking 
                              ? warnaTema.onPrimaryContainer
                              : Colors.grey, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _tampilkanDialogLangganan(BuildContext context, ColorScheme warnaTema) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: warnaTema.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).padding.bottom + 24,
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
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
              Icon(Icons.lock_outline, size: 50, color: warnaTema.primary),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tidak ada token kelas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: warnaTema.onSurface),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Silakan berlangganan untuk mengikuti kelas.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('paket').orderBy('urutan').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('Belum ada paket gym yang tersedia.'));
                    }
                    var daftarPaket = snapshot.data!.docs;

                    return ListView.separated(
                      shrinkWrap: true,
                      itemCount: daftarPaket.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        var data = daftarPaket[index].data() as Map<String, dynamic>;
                        data['kode_paket'] = daftarPaket[index].id;
                        
                        // Konversi data agar kompatibel dengan PackageDetailScreen
                        if (!data.containsKey('nama')) {
                          data['nama'] = data['nama_paket'] ?? 'Paket Gym';
                        }
                        if (!data.containsKey('harga')) {
                          data['harga'] = (data['harga_paket'] ?? 0).toString();
                        }
                        String warnaStr = data['warna_tema'] ?? '0xFF00E5FF';
                        data['warna'] = Color(int.tryParse(warnaStr) ?? 0xFF00E5FF);

                        return ListTile(
                          tileColor: warnaTema.surfaceContainer,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: warnaTema.outlineVariant.withValues(alpha: 0.3))),
                          leading: Icon(Icons.card_membership, color: data['warna']),
                          title: Text(data['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(CurrencyFormat.convertToIdr(data['harga'])),
                          trailing: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PackageDetailScreen(packageData: data),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: warnaTema.primary,
                              foregroundColor: warnaTema.onPrimary,
                              elevation: 0,
                            ),
                            child: const Text('Beli'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===========================================================================
// WIDGET BANNER PROMO (AUTO-SLIDE DARI FIREBASE DENGAN FILTER TIMELINE)
// ===========================================================================
class BannerPromoCarousel extends StatefulWidget {
  const BannerPromoCarousel({super.key});

  @override
  State<BannerPromoCarousel> createState() => _BannerPromoCarouselState();
}

class _BannerPromoCarouselState extends State<BannerPromoCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide(int totalItems) {
    _timer?.cancel();
    if (totalItems > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
        if (_pageController.hasClients) {
          _currentPage++;
          if (_currentPage >= totalItems) {
            _currentPage = 0;
            _pageController.jumpToPage(0);
          } else {
            _pageController.animateToPage(
              _currentPage,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeIn,
            );
          }
        }
      });
    }
  }

  // Widget Pembantu untuk Tampilan Kosong / Expired
  Widget _tampilanKosong(ColorScheme warnaTema) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: warnaTema.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade800),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.campaign_outlined, size: 40, color: Colors.grey.withValues(alpha: 0.5)),
            const SizedBox(height: 8),
            const Text(
              'Informasi promo akan segera datang...',
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return StreamBuilder<QuerySnapshot>(
      // Mengambil data dari koleksi "posters" di Firebase
      stream: FirebaseFirestore.instance.collection('posters').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 140,
            decoration: BoxDecoration(
              color: warnaTema.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer)),
          );
        }

        // KONDISI 1: Database benar-benar kosong
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _tampilanKosong(warnaTema);
        }

        // -------------------------------------------------------------
        // LOGIKA PENYARINGAN BERDASARKAN TIMELINE (BERLAKU DARI & SAMPAI)
        // -------------------------------------------------------------
        DateTime waktuSekarang = DateTime.now();
        
        var daftarPosterAktif = snapshot.data!.docs.where((doc) {
          var data = doc.data() as Map<String, dynamic>;
          
          // Filter 1: Cek berlaku_dari (Menunggu Jadwal)
          if (data['berlaku_dari'] != null) {
            DateTime waktuMulai = (data['berlaku_dari'] as Timestamp).toDate();
            if (waktuSekarang.isBefore(waktuMulai)) {
              return false; // Jangan tampilkan jika belum waktunya
            }
          }

          // Filter 2: Cek berlaku_sampai (Kadaluarsa)
          if (data['berlaku_sampai'] != null) {
            DateTime batasWaktu = (data['berlaku_sampai'] as Timestamp).toDate();
            if (waktuSekarang.isAfter(batasWaktu)) {
              return false; // Jangan tampilkan jika sudah kadaluarsa
            }
          }
          
          // Lolos filter atau tidak diset jadwal
          return true;
        }).toList();

        // KONDISI 2: Poster ada di database, tapi semuanya sudah EXPIRED / KEDALUWARSA
        if (daftarPosterAktif.isEmpty) {
          return _tampilanKosong(warnaTema);
        }

        // Memulai timer otomatis sesuai jumlah poster yang AKTIF saja
        WidgetsBinding.instance.addPostFrameCallback((_) {
           _startAutoSlide(daftarPosterAktif.length);
        });

        return Container(
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade800),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15), 
            child: PageView.builder(
              controller: _pageController,
              itemCount: daftarPosterAktif.length,
              onPageChanged: (index) {
                _currentPage = index;
              },
              itemBuilder: (context, index) {
                var data = daftarPosterAktif[index].data() as Map<String, dynamic>;
                String urlGambar = data['image_url'] ?? '';

                if (urlGambar.isEmpty) {
                  return Container(
                    color: warnaTema.surface,
                    child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                  );
                }

                // Menampilkan gambar poster
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CarouselDetailScreen(promoData: data),
                      ),
                    );
                  },
                  child: urlGambar.startsWith('data:image') 
                    ? Image.memory(base64Decode(urlGambar.split(',').last), fit: BoxFit.cover, width: double.infinity)
                    : Image.network(
                    urlGambar,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: warnaTema.surface,
                      child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer));
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ===========================================================================
// WIDGET PALETTE PAKET GYM (IKLAN / PENAWARAN) DENGAN ANIMASI TEKAN
// ===========================================================================
class PalettePaketGym extends StatelessWidget {
  final bool isMemberAktif;
  final String? namaPaketAktif;
  
  const PalettePaketGym({super.key, required this.isMemberAktif, this.namaPaketAktif});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Penawaran Paket Gym 🔥',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        // Runtunan Horizontal (Bisa digeser ke samping)
        SizedBox(
          height: 180, // Tinggi kartu iklan
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('paket').orderBy('urutan').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('Belum ada paket gym yang tersedia.'));
              }
              
              var daftarPaket = snapshot.data!.docs;

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(), 
                itemCount: daftarPaket.length,
                itemBuilder: (context, index) {
                  var data = daftarPaket[index].data() as Map<String, dynamic>;
                  data['kode_paket'] = daftarPaket[index].id;
                  
                  // Warna diambil dari hex string ke Color object
                  String warnaStr = data['warna_tema'] ?? '0xFF00E5FF';
                  data['warna'] = Color(int.tryParse(warnaStr) ?? 0xFF00E5FF);
                  
                  // Pastikan key nama_paket digunakan untuk konsistensi
                  if (!data.containsKey('nama')) {
                    data['nama'] = data['nama_paket'] ?? 'Paket Gym';
                  }

                  // Handle missing durasi key since petugas app saves it as durasi_hari
                  if (!data.containsKey('durasi')) {
                    if (data.containsKey('durasi_hari')) {
                      int hari = data['durasi_hari'] ?? 0;
                      data['durasi'] = hari == 0 ? 'Tanpa Batas Waktu' : '$hari Hari';
                    } else {
                      data['durasi'] = 'Durasi tidak diketahui';
                    }
                  }
                  
                  if (!data.containsKey('deskripsi')) {
                    data['deskripsi'] = '';
                  }
                  
                  // Convert harga to String since Text widget requires it
                  if (data['harga'] is int || data['harga'] is double) {
                    data['harga'] = data['harga'].toString();
                  } else if (data['harga'] == null) {
                    data['harga'] = '0';
                  }

                  // Validasi apakah paket ini adalah paket yang SEDANG DIMILIKI pengguna (sama persis namanya)
                  bool isPaketDimiliki = isMemberAktif && (namaPaketAktif == data['nama_paket']);

                  return _AnimatedPackageCard(
                    data: data,
                    isPaketDimiliki: isPaketDimiliki,
                    isMemberAktif: isMemberAktif,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// LOGIKA ANIMASI "TEKAN / MENGECIL" PADA KARTU (AnimatedScale)
// ===========================================================================
class _AnimatedPackageCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isPaketDimiliki;
  final bool isMemberAktif;

  const _AnimatedPackageCard({required this.data, this.isPaketDimiliki = false, this.isMemberAktif = false});

  @override
  State<_AnimatedPackageCard> createState() => _AnimatedPackageCardState();
}

class _AnimatedPackageCardState extends State<_AnimatedPackageCard> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color warnaAksen = widget.data['warna'];
    final warnaKeterangan = isDark ? Colors.grey : const Color(0xFF546E7A);

    Color warnaTeksAksen = warnaAksen;
    if (!isDark) {
      if (warnaAksen == Theme.of(context).colorScheme.primaryContainer) {
        warnaTeksAksen = Colors.green.shade800;
      } else if (warnaAksen == const Color(0xFF00E5FF)) {
        warnaTeksAksen = Colors.cyan.shade800;
      } else if (warnaAksen == const Color(0xFFFFEA00)) {
        warnaTeksAksen = Colors.orange.shade700; 
      } else if (warnaAksen == const Color(0xFFFF9100)) {
        warnaTeksAksen = Colors.orange.shade900;
      } else if (warnaAksen == const Color(0xFFAA00FF)) {
        warnaTeksAksen = Colors.purple.shade800;
      } else if (warnaAksen == const Color(0xFFD50000)) {
        warnaTeksAksen = Colors.red.shade900;
      }
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _ditekan = true),
      onTapUp: (_) {
        setState(() => _ditekan = false);
        if (widget.isPaketDimiliki) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MyClassesScreen(),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PackageDetailScreen(
                packageData: widget.data,
                isMemberAktif: widget.isMemberAktif, 
              ),
            ),
          );
        }
      },
      onTapCancel: () => setState(() => _ditekan = false),
      
      child: AnimatedScale(
        scale: _ditekan ? 0.93 : 1.0, // Mengecil 7% saat ditekan
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          opacity: _ditekan ? 0.7 : 1.0, // Sedikit memudar
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: 260, 
            margin: const EdgeInsets.only(right: 16),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.isPaketDimiliki ? Colors.grey.shade600 : warnaAksen.withValues(alpha: 0.5), 
                      width: widget.isPaketDimiliki ? 1 : 2
                    ),
                    boxShadow: widget.isPaketDimiliki ? [] : [
                      BoxShadow(
                        color: warnaAksen.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.isPaketDimiliki ? Colors.grey.withValues(alpha: 0.2) : warnaAksen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.data['durasi'],
                          style: TextStyle(
                            color: widget.isPaketDimiliki ? Colors.grey : warnaTeksAksen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.data['nama'],
                        style: TextStyle(
                          fontSize: 16, 
                          fontWeight: FontWeight.bold,
                          color: widget.isPaketDimiliki ? Colors.grey : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.data['deskripsi'],
                        style: TextStyle(
                          fontSize: 12, 
                          color: widget.isPaketDimiliki ? Colors.grey.shade600 : warnaKeterangan,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: FittedBox(
                                    alignment: Alignment.centerLeft,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      CurrencyFormat.convertToIdr(widget.data['harga']),
                                      style: TextStyle(
                                        fontSize: 22, 
                                        fontWeight: FontWeight.bold, 
                                        color: widget.isPaketDimiliki ? Colors.grey : warnaTeksAksen,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                'Lihat Detail',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              Icon(Icons.chevron_right, size: 14, color: Colors.grey.shade500),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // CAP SUDAH DI BELI MIRING 45 DERAJAT
                if (widget.isPaketDimiliki)
                  Positioned(
                    top: 15,
                    right: -15,
                    child: Transform.rotate(
                      angle: 0.785398, // 45 derajat dalam radian (pi / 4)
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.9),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))
                          ]
                        ),
                        child: const Text(
                          'SUDAH DI BELI',
                          style: TextStyle(
                            color: Colors.white, 
                            fontWeight: FontWeight.bold, 
                            fontSize: 10,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}







