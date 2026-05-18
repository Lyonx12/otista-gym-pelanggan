import 'package:flutter/material.dart';

class HistoryDetailScreen extends StatelessWidget {
  final String judul;
  final String tanggal;
  final String harga;
  final String status;

  const HistoryDetailScreen({
    super.key, 
    required this.judul, 
    required this.tanggal, 
    required this.harga, 
    required this.status
  });

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    // --- LOGIKA STATUS DINAMIS ---
    String statusLower = status.toLowerCase();
    bool isSelesai = statusLower.contains('lunas') || statusLower.contains('selesai') || statusLower.contains('aktif');
    bool isBatal = statusLower.contains('batal') || statusLower.contains('gagal');

    // Menentukan Warna dan Ikon berdasarkan status
    Color warnaUtama = isSelesai ? const Color(0xFF39FF14) : (isBatal ? Colors.redAccent : Colors.orangeAccent);
    IconData ikonUtama = isSelesai ? Icons.check_circle_outline : (isBatal ? Icons.cancel_outlined : Icons.pending_actions_outlined);
    String teksBesar = isSelesai ? 'TRANSAKSI BERHASIL' : (isBatal ? 'TRANSAKSI DIBATALKAN' : 'MENUNGGU PEMBAYARAN');

    // Memisahkan tanggal dan jam (Jika formatnya "DD/MM/YYYY HH:MM")
    List<String> pisahWaktu = tanggal.split(' ');
    String tanggalSaja = pisahWaktu.isNotEmpty ? pisahWaktu[0] : tanggal;
    String jamSaja = pisahWaktu.length > 1 ? '${pisahWaktu[1]} WIB' : '-';

    return Scaffold(
      backgroundColor: Colors.black, // Tema gelap konsisten
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14),
        foregroundColor: Colors.black,
        title: const Text('Detail Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Ikon Utama Dinamis
            CircleAvatar(
              radius: 40,
              backgroundColor: warnaUtama.withValues(alpha: 0.2),
              child: Icon(ikonUtama, color: warnaUtama, size: 50),
            ),
            const SizedBox(height: 16),
            
            // Judul Status Dinamis
            Text(
              teksBesar, 
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: warnaUtama, letterSpacing: 1.5),
            ),
            const SizedBox(height: 8),
            // Dummy ID transaksi (Karena di database kita belum menyimpan ID unik secara spesifik)
            Text('ID: TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            
            // Struk Digital
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: warnaTema.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: Column(
                children: [
                  _buildRow('Nama Produk', judul),
                  const Divider(height: 30, color: Colors.grey),
                  _buildRow('Tanggal', tanggalSaja),
                  _buildRow('Waktu', jamSaja),
                  _buildRow('Metode', 'Transfer Bank / E-Wallet'),
                  _buildRow('Status', status),
                  const Divider(height: 30, color: Colors.grey),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Bayar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text(
                        harga, 
                        style: TextStyle(color: warnaUtama, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            // Tombol Unduh Struk
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('E-Receipt berhasil diunduh ke galeri.'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: Icon(Icons.download, color: warnaUtama),
              label: const Text('Unduh E-Receipt', style: TextStyle(color: Colors.white)),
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

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value, 
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}