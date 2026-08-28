import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/currency_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/empty_state_widget.dart';

// Wajib import halaman detail agar bisa ditekan
import 'detail_payment_screen.dart'; 

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userAuth = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('RIWAYAT TRANSAKSI',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        automaticallyImplyLeading: false,
      ),
      body: userAuth == null
          ? Center(
              child: Text(
                'Silakan login terlebih dahulu.', 
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface)
              )
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userAuth.uid)
                  .collection('riwayat_transaksi')
                  .orderBy('tanggal_booking', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer));
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const EmptyStateWidget(pesan: 'Belum ada riwayat transaksi.');
                }

                return ListView.builder(
                  padding: EdgeInsets.only(
                    left: 20.0,
                    right: 20.0,
                    top: 16.0,
                    bottom: kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 16.0,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;

                    String judul = data['nama_paket'] ?? 'Paket Tidak Diketahui';
                    String status = data['status'] ?? 'Menunggu Pembayaran';
                    String harga = data['harga'] != null ? CurrencyFormat.convertToIdr(data['harga']) : '-'; 
                    String metode = data['metode_pembayaran'] ?? 'QRIS';

                    String tanggal = 'Tanggal Tidak Diketahui';
                    if (data['tanggal_booking'] != null) {
                      DateTime dt = (data['tanggal_booking'] as Timestamp).toDate();
                      tanggal = '${dt.day.toString().padLeft(2, '0')} ${_getMonthStr(dt.month)} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} WIB';
                    }

                    Color warnaStatus = Colors.orange; // MENUNGGU
                    String statusLower = status.toLowerCase();
                    if (statusLower.contains('belum lunas')) {
                        warnaStatus = Colors.orange;
                        status = 'MENUNGGU';
                      } else if (statusLower.contains('lunas') || statusLower.contains('selesai') || statusLower.contains('aktif') || statusLower.contains('berhasil')) {
                      warnaStatus = Theme.of(context).colorScheme.primaryContainer; // Hijau LUNAS
                      status = 'LUNAS';
                    } else if (statusLower.contains('batal') || statusLower.contains('gagal')) {
                      warnaStatus = Colors.redAccent; // Merah BATAL
                      status = 'BATAL';
                    } else {
                      status = 'MENUNGGU';
                    }

                    IconData iconData = Icons.receipt_long;
                    if (judul.toLowerCase().contains('pelajar')) iconData = Icons.school;
                    if (judul.toLowerCase().contains('reguler') || judul.toLowerCase().contains('member')) iconData = Icons.card_membership;
                    if (judul.toLowerCase().contains('personal') || judul.toLowerCase().contains('trainer')) iconData = Icons.fitness_center;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HistoryDetailScreen(
                              judul: judul,
                              tanggal: tanggal,
                              harga: harga,
                              status: status,
                              urlQris: data['url_qris'] ?? '', 
                              docId: snapshot.data!.docs[index].id,
                              orderId: data['order_id'] ?? '',
                            ),
                          ),
                        );
                      },
                      child: _buatKartuRiwayat(
                        context: context,
                        judul: judul,
                        tanggal: tanggal,
                        harga: harga,
                        status: status,
                        warnaStatus: warnaStatus,
                        iconData: iconData,
                        metode: metode,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  String _getMonthStr(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  Widget _buatKartuRiwayat({
    required BuildContext context,
    required String judul,
    required String tanggal,
    required String harga,
    required String status,
    required Color warnaStatus,
    required IconData iconData,
    required String metode,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBatal = status == 'BATAL';
    
    final cardColor = isDark ? const Color(0x991E1E1E) : Theme.of(context).colorScheme.surfaceContainerLowest;
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3);
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFFBACCB0) : const Color(0xFF5F6263);

    return Opacity(
      opacity: isBatal ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          judul,
                          style: TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: warnaStatus.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(status, style: TextStyle(color: warnaStatus, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Metode: $metode', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(harga, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text(tanggal, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.outline)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: isDark ? Theme.of(context).colorScheme.surfaceContainer : Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(iconData, size: 30, color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
