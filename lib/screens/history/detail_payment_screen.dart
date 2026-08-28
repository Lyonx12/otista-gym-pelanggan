import 'package:flutter/material.dart';
import '../../utils/transaction_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryDetailScreen extends StatelessWidget {
  final String judul;
  final String tanggal;
  final String harga;
  final String status;
  final String urlQris;
  final String docId;
  final String orderId;

  const HistoryDetailScreen({
    super.key, 
    required this.judul, 
    required this.tanggal, 
    required this.harga, 
    required this.status,
    required this.urlQris,
    this.docId = '',
    this.orderId = '',
  });

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // --- LOGIKA STATUS DINAMIS ---
    String statusLower = status.toLowerCase();
    bool isSelesai = !statusLower.contains('belum lunas') && (statusLower.contains('lunas') || statusLower.contains('selesai') || statusLower.contains('aktif') || statusLower.contains('berhasil'));
    bool isBatal = statusLower.contains('batal') || statusLower.contains('gagal');

    // Menentukan Warna dan Ikon berdasarkan status (Adaptif Tema)
    Color warnaUtama;
    if (isDark) {
      warnaUtama = isSelesai ? Theme.of(context).colorScheme.primaryContainer : (isBatal ? Colors.redAccent : Colors.orangeAccent);
    } else {
      warnaUtama = isSelesai ? Colors.green.shade800 : (isBatal ? Colors.red.shade700 : Colors.orange.shade800);
    }
    
    IconData ikonUtama = isSelesai ? Icons.check_circle_outline : (isBatal ? Icons.cancel_outlined : Icons.pending_actions_outlined);
    String teksBesar = isSelesai ? 'TRANSAKSI BERHASIL' : (isBatal ? 'TRANSAKSI DIBATALKAN' : 'MENUNGGU PEMBAYARAN');
    
    final warnaAbuTeks = isDark ? Colors.grey : Colors.grey.shade700;
    final warnaBorder = isDark ? Colors.grey.shade800 : Colors.grey.shade300;

    // Memisahkan tanggal dan jam
    List<String> pisahWaktu = tanggal.split(' ');
    String tanggalSaja = pisahWaktu.isNotEmpty ? pisahWaktu[0] : tanggal;
    String jamSaja = pisahWaktu.length > 1 ? '${pisahWaktu[1]} WIB' : '-';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('DETAIL TRANSAKSI', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // ===================================================================
            // 1. STATUS DI BAGIAN PALING ATAS
            // ===================================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikonUtama, color: warnaUtama, size: 22),
                const SizedBox(width: 8),
                Text(
                  teksBesar, 
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: warnaUtama, letterSpacing: 1.2),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('ID: TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}', style: TextStyle(color: warnaAbuTeks, fontSize: 11)),
            const SizedBox(height: 24),

            // ===================================================================
            // 2. QR PEMBAYARAN DI BAGIAN TENGAH (Hanya muncul jika urlQris tersedia)
            // ===================================================================
            if (urlQris.isNotEmpty) ...[
              Text(
                'Scan QR Pembayaran',
                style: TextStyle(color: warnaAbuTeks, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.primaryContainer, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    urlQris,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ===================================================================
            // 3. STRUK / RINCIAN DIGITAL
            // ===================================================================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: warnaTema.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: warnaBorder),
              ),
              child: Column(
                children: [
                  _buildRow(context, 'Nama Produk', judul),
                  Divider(height: 24, color: warnaBorder),
                  _buildRow(context, 'Tanggal', tanggalSaja),
                  _buildRow(context, 'Waktu', jamSaja),
                  _buildRow(context, 'Metode', 'QRIS / E-Wallet'),
                  _buildRow(context, 'Status', status),
                  Divider(height: 24, color: warnaBorder),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Bayar', style: TextStyle(fontWeight: FontWeight.bold, color: warnaAbuTeks)),
                      Text(
                        harga, 
                        style: TextStyle(color: warnaUtama, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (urlQris.isNotEmpty && !isSelesai && !isBatal)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Cek Status Pembayaran (Midtrans)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      if (orderId.isEmpty || docId.isEmpty) {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID pesanan tidak valid untuk cek status')));
                         return;
                      }
                      
                      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
                      
                      String newStatus = await TransactionHelper.cekStatusMidtrans(orderId);
                      
                      if (context.mounted) Navigator.pop(context); // close dialog
                      
                      if (newStatus == 'settlement' || newStatus == 'capture') {
                         // Update status locally
                         String uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                         if (uid.isNotEmpty) {
                           var txDoc = await FirebaseFirestore.instance.collection('users').doc(uid).collection('riwayat_transaksi').doc(docId).get();
                           if (txDoc.exists) {
                             String namaPaket = txDoc.data()?['nama_paket'] ?? '';
                             String kategori = txDoc.data()?['kategori'] ?? '';
                             
                             await FirebaseFirestore.instance.collection('users').doc(uid).collection('riwayat_transaksi').doc(docId).update({
                               'status': 'Berhasil',
                               'tanggal_pembayaran': FieldValue.serverTimestamp(),
                             });
                             
                             if (kategori.toLowerCase() == 'paket' || kategori.toLowerCase() == 'membership') {
                               int durasi = 0;
                               if (namaPaket.toLowerCase().contains('1 bulan')) durasi = 30;
                               else if (namaPaket.toLowerCase().contains('3 bulan')) durasi = 90;
                               else if (namaPaket.toLowerCase().contains('6 bulan')) durasi = 180;
                               else if (namaPaket.toLowerCase().contains('1 tahun')) durasi = 365;
                               else if (namaPaket.toLowerCase().contains('1 minggu')) durasi = 7;
                               
                               Map<String, dynamic> userUpdate = {
                                 'status_member': true,
                                 'paket_aktif': namaPaket,
                               };
                               if (durasi > 0) {
                                 userUpdate['tanggal_berakhir_member'] = Timestamp.fromDate(DateTime.now().add(Duration(days: durasi)));
                               }
                               await FirebaseFirestore.instance.collection('users').doc(uid).update(userUpdate);
                             }
                           }
                           if (context.mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran berhasil dikonfirmasi!'), backgroundColor: Colors.green));
                             Navigator.pop(context); // go back to history which will refresh
                           }
                         }
                      } else {
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status pembayaran saat ini: $newStatus')));
                         }
                      }
                    },
                  ),
                ),
              ),

            // ===================================================================
            // 4. TOMBOL UNDUH E-RECEIPT DI BAGIAN BAWAH
            // ===================================================================
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('E-Receipt berhasil diunduh ke galeri.'),
                  ),
                );
              },
              icon: Icon(Icons.download, color: warnaUtama),
              label: Text('Unduh E-Receipt', style: TextStyle(color: warnaTema.onSurface)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: warnaUtama),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    final warnaTema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey : Colors.grey.shade700)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value, 
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w500, color: warnaTema.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

