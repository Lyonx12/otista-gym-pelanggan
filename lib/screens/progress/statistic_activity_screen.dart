import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../services/workout_timer_service.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  // Helper untuk nama bulan dalam Bahasa Indonesia
  String _getNamaBulan(int bulan) {
    const daftarBulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return daftarBulan[bulan];
  }

  // Helper untuk nama hari dalam Bahasa Indonesia
  String _getNamaHari(int weekday) {
    const daftarHari = ['', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return daftarHari[weekday];
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;
    final userAuth = FirebaseAuth.instance.currentUser;

    if (userAuth == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text('AKTIVITAS & PROGRES', style: Theme.of(context).appBarTheme.titleTextStyle),
        ),
        body: Center(
          child: Text('Silakan login terlebih dahulu.', style: TextStyle(color: warnaTema.onSurface)),
        ),
      );
    }

    // Waktu Saat Ini
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    int currentMonth = now.month;
    int currentYear = now.year;
    String teksBulanTahun = "${_getNamaBulan(currentMonth)} $currentYear";

    // Jendela 7 hari untuk grafik (Hari ini di tengah)
    List<DateTime> windowDates = List.generate(7, (index) => today.subtract(Duration(days: 3 - index)));

            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            final warnaHijau = theme.colorScheme.primaryContainer;
            final bgColor = theme.scaffoldBackgroundColor;
            
            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar( 
                elevation: 0,
                backgroundColor: bgColor,
                surfaceTintColor: Colors.transparent,
                title: Text('AKTIVITAS & PROGRES', style: theme.appBarTheme.titleTextStyle?.copyWith(fontSize: 24)),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300,
                    height: 1.0,
                  ),
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === KETERANGAN BULAN & TAHUN INI ===
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      decoration: BoxDecoration(
                        color: warnaHijau.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: warnaHijau.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_month, color: warnaHijau, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Periode: Bulan Ini ($teksBulanTahun)',
                            style: TextStyle(color: warnaHijau, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
            const SizedBox(height: 20),

            // === 1. WIDGET TIMER TERISOLASI ===
            const _WorkoutTimerCard(),
            
            const SizedBox(height: 28),
            Text('Statistik Kehadiran & Riwayat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 16),

            // === 2. KARTU TOTAL HARI HADIR & RIWAYAT TIMER ===
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kotak Total Hari Hadir (Bulan Ini)
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 220, 
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white, 
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300), 
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: warnaHijau.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.calendar_today, color: warnaHijau, size: 28),
                        ),
                        const SizedBox(height: 12),
                        Text('Total Hadir', style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontSize: 13)),
                        const SizedBox(height: 4),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(userAuth.uid)
                              .collection('riwayat_kehadiran')
                              .snapshots(),
                          builder: (context, snapHadir) {
                            int totalHariHadir = 0;
                            if (snapHadir.hasData) {
                              for (var doc in snapHadir.data!.docs) {
                                var data = doc.data() as Map<String, dynamic>;
                                if (data['tanggal'] != null) {
                                  DateTime dt = (data['tanggal'] as Timestamp).toDate();
                                  if (dt.month == currentMonth && dt.year == currentYear) {
                                    totalHariHadir++;
                                  }
                                }
                              }
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text('$totalHariHadir', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                                const SizedBox(width: 4),
                                Text('hari', style: TextStyle(fontSize: 12, color: isDark ? Colors.grey : Colors.grey.shade600)),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Kotak Riwayat Timer
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 220,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white, 
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300), 
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.history, color: warnaHijau, size: 20),
                            const SizedBox(width: 8),
                            Text('Riwayat Timer', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Divider(color: isDark ? Colors.white10 : Colors.grey.shade300, height: 20),
                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(userAuth.uid)
                                .collection('riwayat_latihan')
                                .orderBy('tanggal', descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: warnaHijau)));
                              }
                              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                return const Center(child: Text('Belum ada riwayat', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center));
                              }
                              return ListView.builder(
                                itemCount: snapshot.data!.docs.length,
                                itemBuilder: (context, index) {
                                  var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                                  
                                  String keterangan = data['keterangan'] ?? 'Latihan Mandiri';
                                  String durasiString = data['durasi_string'] ?? '00:00:00';
                                  
                                  if (!data.containsKey('durasi_string') && data.containsKey('durasi_menit')) {
                                    int m = data['durasi_menit'];
                                    durasiString = '00:${m.toString().padLeft(2, '0')}:00';
                                  }

                                  String tgl = '';
                                  String waktuAMPM = '';
                                  if (data['tanggal'] != null) {
                                    DateTime dt = (data['tanggal'] as Timestamp).toDate();
                                    tgl = '${dt.day}/${dt.month}/${dt.year}';
                                    
                                    int jam = dt.hour;
                                    String ampm = jam >= 12 ? 'PM' : 'AM';
                                    jam = jam % 12;
                                    if (jam == 0) jam = 12;
                                    waktuAMPM = '${jam.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $ampm';
                                  }

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isDark ? Colors.black.withValues(alpha: 0.3) : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(keterangan, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  const Icon(Icons.calendar_today, size: 10, color: Colors.grey),
                                                  const SizedBox(width: 4),
                                                  Text(tgl, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                                  const SizedBox(width: 8),
                                                  const Icon(Icons.access_time, size: 10, color: Colors.grey),
                                                  const SizedBox(width: 4),
                                                  Text(waktuAMPM, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          durasiString, 
                                          style: TextStyle(color: warnaHijau, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // === 3. LIST DETAIL HARI & TANGGAL: HADIR / BELUM / TIDAK HADIR (BULAN INI) ===
            Text('Rincian Status Kehadiran Bulan Ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
              ),
              child: StreamBuilder<UserModel?>(
                stream: FirestoreService().streamProfilUser(userAuth.uid),
                builder: (context, snapshotUser) {
                  bool isMember = snapshotUser.data?.statusMember ?? false;
                  
                  return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(userAuth.uid)
                    .collection('riwayat_kehadiran')
                    .snapshots(),
                builder: (context, snapshotHadir) {
                  Set<int> tanggalHadirSet = {};
                  if (snapshotHadir.hasData) {
                    for (var doc in snapshotHadir.data!.docs) {
                      var data = doc.data() as Map<String, dynamic>;
                      if (data['tanggal'] != null) {
                        DateTime dt = (data['tanggal'] as Timestamp).toDate();
                        if (dt.month == currentMonth && dt.year == currentYear) {
                          tanggalHadirSet.add(dt.day);
                        }
                      }
                    }
                  }

                  int batasHari = (now.year == currentYear && now.month == currentMonth) ? now.day : DateTime(currentYear, currentMonth + 1, 0).day;

                  List<Widget> daftarWidgetTanggal = [];
                  for (int d = 1; d <= batasHari; d++) {
                    bool isHadir = tanggalHadirSet.contains(d);
                    DateTime targetDate = DateTime(currentYear, currentMonth, d);
                    bool isTodayDate = (targetDate.year == today.year && targetDate.month == today.month && targetDate.day == today.day);
                    
                    String statusLabel;
                    Color statusColor;
                    IconData statusIcon;

                    if (isHadir) {
                      statusLabel = 'HADIR';
                      statusColor = Theme.of(context).colorScheme.primaryContainer;
                      statusIcon = Icons.check_circle;
                    } else if (isTodayDate) {
                      statusLabel = 'HARI INI';
                      statusColor = isDark ? Colors.orangeAccent : Colors.orange.shade800;
                      statusIcon = Icons.access_time_filled;
                    } else {
                      if (!isMember) {
                        statusLabel = 'BELUM LANGGANAN';
                        statusColor = isDark ? Colors.grey.shade600 : Colors.grey.shade400;
                        statusIcon = Icons.info_outline;
                      } else {
                        statusLabel = 'TIDAK HADIR';
                        statusColor = isDark ? Colors.redAccent : Colors.red.shade700;
                        statusIcon = Icons.cancel;
                      }
                    }

                    String namaHari = _getNamaHari(targetDate.weekday);

                    daftarWidgetTanggal.add(
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(statusIcon, color: statusColor, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  '$namaHari, $d $teksBulanTahun',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                statusLabel,
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (daftarWidgetTanggal.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('Belum ada data kehadiran bulan ini.', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                    );
                  }

                  return SizedBox(
                    height: 200,
                    child: ListView(
                      children: daftarWidgetTanggal.reversed.toList(), 
                    ),
                  );
                },
              );
                },
              ),
            ),

            const SizedBox(height: 28),
            
            // === 4. GRAFIK DUAL-BAR (DURASI LATIHAN & KEHADIRAN 7 HARI TERAKHIR) ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Grafik Aktivitas (Jendela 7 Hari)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                // Legenda Warna Grafik
                Row(
                  children: [
                    _buatLegenda(warnaHijau, 'Latihan', isDark ? Colors.grey : Colors.grey.shade600),
                    const SizedBox(width: 12),
                    _buatLegenda(Colors.blueAccent, 'Hadir', isDark ? Colors.grey : Colors.grey.shade600),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // StreamBuilder untuk Mengambil Data Durasi Latihan DAN Kehadiran Sekaligus
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userAuth.uid)
                  .collection('riwayat_latihan')
                  .snapshots(),
              builder: (context, snapshotLatihan) {
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(userAuth.uid)
                      .collection('riwayat_kehadiran')
                      .snapshots(),
                  builder: (context, snapshotHadir) {
                    // Mapping data Durasi per tanggal
                    Map<String, double> durasiPerTanggal = {};
                    // Mapping data Kehadiran (1 jika hadir, 0 jika tidak) per tanggal
                    Map<String, int> hadirPerTanggal = {};

                    for (var d in windowDates) {
                      String key = "${d.year}-${d.month}-${d.day}";
                      durasiPerTanggal[key] = 0.0;
                      hadirPerTanggal[key] = 0;
                    }

                    // Isi data durasi latihan
                    if (snapshotLatihan.hasData) {
                      for (var doc in snapshotLatihan.data!.docs) {
                        var data = doc.data() as Map<String, dynamic>;
                        if (data['tanggal'] != null) {
                          DateTime dt = (data['tanggal'] as Timestamp).toDate();
                          String key = "${dt.year}-${dt.month}-${dt.day}";
                          if (durasiPerTanggal.containsKey(key)) {
                            int durasiDetik = (data['durasi_detik'] as num?)?.toInt() ?? 0;
                            double durasiMenitChart = durasiDetik > 0 ? (durasiDetik / 60.0) : ((data['durasi_menit'] as num?)?.toDouble() ?? 0);
                            durasiPerTanggal[key] = durasiPerTanggal[key]! + durasiMenitChart;
                          }
                        }
                      }
                    }

                    // Isi data kehadiran
                    if (snapshotHadir.hasData) {
                      for (var doc in snapshotHadir.data!.docs) {
                        var data = doc.data() as Map<String, dynamic>;
                        if (data['tanggal'] != null) {
                          DateTime dt = (data['tanggal'] as Timestamp).toDate();
                          String key = "${dt.year}-${dt.month}-${dt.day}";
                          if (hadirPerTanggal.containsKey(key)) {
                            hadirPerTanggal[key] = 1; // Ditandai 1 jika ada catatan hadir
                          }
                        }
                      }
                    }

                    // Cari max durasi untuk normalisasi tinggi batang hijau
                    double maxDurasi = 1.0;
                    for (var val in durasiPerTanggal.values) {
                      if (val > maxDurasi) maxDurasi = val;
                    }

                    return Container(
                      height: 220, 
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white, 
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: windowDates.map((dateObj) {
                          String key = "${dateObj.year}-${dateObj.month}-${dateObj.day}";
                          double durasi = durasiPerTanggal[key]!;
                          double rasioDurasi = durasi / maxDurasi;
                          int statusHadir = hadirPerTanggal[key]!;
                          
                          String namaHari = _ubahWeekdayKeString(dateObj.weekday);
                          String tglLabel = "${dateObj.day}/${dateObj.month}";
                          bool isToday = (dateObj.year == today.year && dateObj.month == today.month && dateObj.day == today.day);

                          return _buatDualBatangGrafik(
                            isToday ? 'Hari Ini' : namaHari, 
                            tglLabel, 
                            rasioDurasi, 
                            durasi, 
                            statusHadir, 
                            isToday,
                            isDark,
                            warnaHijau
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  String _ubahWeekdayKeString(int weekday) {
    switch (weekday) {
      case 1: return 'Sen'; case 2: return 'Sel'; case 3: return 'Rab';
      case 4: return 'Kam'; case 5: return 'Jum'; case 6: return 'Sab';
      case 7: return 'Min'; default: return 'Sen';
    }
  }

  // Widget Legenda Warna Grafik
  Widget _buatLegenda(Color warna, String label, Color warnaTeks) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: warna, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: warnaTeks, fontSize: 11)),
      ],
    );
  }

  // Widget Dual Batang (Hijau untuk Latihan, Biru untuk Kehadiran)
  Widget _buatDualBatangGrafik(String hari, String tanggal, double persentaseDurasi, double totalMenit, int statusHadir, bool isToday, bool isDark, Color warnaHijau) {
    double rasioDurasi = persentaseDurasi > 1.0 ? 1.0 : persentaseDurasi;
    Color warnaTeks = isToday ? warnaHijau : (isDark ? Colors.grey : Colors.grey.shade700);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Menampilkan keterangan durasi di atas batang jika ada latihan
        if (totalMenit > 0)
          Text('${totalMenit.toInt()}m', style: TextStyle(fontSize: 8, color: warnaHijau, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        
        // Dua Batang Berdampingan (Dual-Bar)
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Batang 1: Durasi Latihan (Hijau Neon)
            Container(
              width: 10,
              height: 90 * rasioDurasi, 
              decoration: BoxDecoration(
                color: rasioDurasi > 0 ? warnaHijau : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 3),
            // Batang 2: Kehadiran (Biru - Tinggi tetap 40px jika hadir, atau tipis jika tidak)
            Container(
              width: 10,
              height: statusHadir > 0 ? 50 : 4, 
              decoration: BoxDecoration(
                color: statusHadir > 0 ? Colors.blueAccent : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(hari, style: TextStyle(fontSize: 11, color: warnaTeks, fontWeight: isToday ? FontWeight.bold : FontWeight.normal)),
        const SizedBox(height: 2),
        Text(tanggal, style: TextStyle(fontSize: 9, color: warnaTeks.withValues(alpha: 0.7))),
      ],
    );
  }
}

// =======================================================================
// WIDGET KHUSUS TIMER — Terhubung ke Global WorkoutTimerService
// =======================================================================
class _WorkoutTimerCard extends StatefulWidget {
  const _WorkoutTimerCard();

  @override
  State<_WorkoutTimerCard> createState() => _WorkoutTimerCardState();
}

class _WorkoutTimerCardState extends State<_WorkoutTimerCard>
    with RouteAware {
  // RouteObserver untuk mendeteksi navigasi keluar/masuk halaman ini
  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Daftarkan halaman ini ke route observer
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    // User navigasi ke halaman lain, timer masih aktif → tampilkan bubble
    final service = context.read<WorkoutTimerService>();
    if (service.isActive) {
      service.showBubble(context);
    }
  }

  @override
  void didPopNext() {
    // User kembali ke halaman ini → sembunyikan bubble
    context.read<WorkoutTimerService>().hideBubble();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutTimerService>(
      builder: (context, timerSvc, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final warnaHijau =
            Theme.of(context).colorScheme.primaryContainer;
        final warnaMerah = isDark ? const Color(0xFFBA1A1A) : Colors.red.shade700;
        final warnaGrey = isDark ? const Color(0xFF5C5F60) : Colors.grey.shade600;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: warnaHijau, width: 1.5),
            boxShadow: isDark ? [
              BoxShadow(
                color: warnaHijau.withValues(alpha: 0.2),
                blurRadius: 15,
                spreadRadius: 2,
              )
            ] : [
              BoxShadow(
                color: warnaHijau.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.timer, color: warnaHijau),
                  const SizedBox(width: 8),
                  Text('Timer Latihan Mandiri',
                      style: TextStyle(
                          color: warnaHijau, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                timerSvc.formattedTime,
                style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    color: warnaHijau,
                    letterSpacing: 2,
                    shadows: isDark ? [
                      Shadow(
                        color: warnaHijau.withValues(alpha: 0.6),
                        blurRadius: 12,
                      )
                    ] : null,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: timerSvc.isActive ? null : timerSvc.startWorkout,
                        icon: const Icon(Icons.play_arrow, size: 16),
                        label: const FittedBox(child: Text('Mulai')),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          backgroundColor: warnaHijau,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: !timerSvc.isActive ? null : () => timerSvc.stopWorkout(context),
                        icon: const Icon(Icons.stop, size: 16),
                        label: const FittedBox(child: Text('Selesai')),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => timerSvc.resetWorkout(),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const FittedBox(child: Text('Reset')),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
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

