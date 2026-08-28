import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'currency_format.dart';

class TransactionHelper {
  static Future<String?> buatQrisMidtrans(String kodePesanan, int harga) async {
    String serverKey = 'sYBBbAhLnho2N1cpJ7Oq';
    String basicAuth = 'Basic ${base64Encode(utf8.encode('$serverKey:'))}';
    var url = Uri.parse('https://api.midtrans.com/v2/charge');

    try {
      var response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode({
          "payment_type": "gopay",
          "transaction_details": {"order_id": kodePesanan, "gross_amount": harga},
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = jsonDecode(response.body);
        List actions = data['actions'] ?? [];
        for (var action in actions) {
          if (action['name'] == 'generate-qr-code') {
            return action['url'];
          }
        }
      }
    } catch (e) {
      debugPrint("Terblokir CORS/Jaringan di Web: $e");
    }
    return 'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=SIMULASI-QRIS-OTISTA-GYM-$kodePesanan';
  }

  static void tampilkanDialogPrototype(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('Fitur Prototipe', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
        content: const Text(
          'Fitur ini masih berupa prototype yang masih bisa dikembangkan lebih lanjut di luar cakupan kerja praktik.',
          style: TextStyle(color: Colors.grey, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup', style: TextStyle(color: Theme.of(context).colorScheme.primaryContainer)),
          ),
        ],
      ),
    );
  }

  static Future<void> prosesBookingDatabase(
    BuildContext context,
    String? kodeBarang, // Null if it's a package and not an inventory item
    String namaBarang,
    String kategori,
    int harga,
    String metode,
  ) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String kodePesanan = "INV-${DateTime.now().millisecondsSinceEpoch}";
    String? urlGambarQris;

    try {
      if (metode == 'QR') {
        urlGambarQris = await buatQrisMidtrans(kodePesanan, harga);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('riwayat_transaksi')
          .add({
            'order_id': kodePesanan,
            'kode_pelanggan': user.uid,
            'nama_pelanggan': user.displayName ?? 'Pelanggan',
            'nama_paket': namaBarang,
            'kategori': kategori,
            'harga': harga,
            'metode_pembayaran': metode,
            'status': metode == 'QR' ? 'Menunggu Pembayaran QR' : 'Belum Lunas (Bayar di Kasir)',
            'tanggal_booking': FieldValue.serverTimestamp(),
            'url_qris': urlGambarQris ?? '',
          });

      if (kodeBarang != null) {
        await FirebaseFirestore.instance
            .collection('inventaris')
            .doc(kodeBarang)
            .update({'stok': FieldValue.increment(-1)});
      }

      if (context.mounted) {
        Navigator.pop(context); // Tutup BottomSheet
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(metode == 'QR' ? 'Booking berhasil! Silakan cek riwayat untuk scan QR.' : 'Booking berhasil! Silakan bayar tunai di resepsionis.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  static void tampilkanDialogBooking(
    BuildContext context,
    String namaBarang,
    int harga,
    String kategori,
    {String? kodeBarang}
  ) {
    String metodePembayaran = 'Cash';
    bool isProses = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBottomSheet) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final warnaHijau = Theme.of(context).colorScheme.primaryContainer;
            final boxBg = isDark ? Colors.grey[900] : Colors.grey[100];
            final borderColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
            final unselectedText = isDark ? Colors.grey : Colors.grey.shade600;

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Konfirmasi Transaksi',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: boxBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(namaBarang, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(kategori, style: TextStyle(color: unselectedText, fontSize: 12)),
                          ],
                        ),
                        Text(CurrencyFormat.convertToIdr(harga), style: TextStyle(color: warnaHijau, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Pilih Metode Pembayaran:', style: TextStyle(color: unselectedText, fontSize: 14)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setStateBottomSheet(() => metodePembayaran = 'Cash'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: metodePembayaran == 'Cash' ? warnaHijau.withValues(alpha: 0.1) : boxBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: metodePembayaran == 'Cash' ? warnaHijau : borderColor),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.money, color: metodePembayaran == 'Cash' ? warnaHijau : unselectedText, size: 28),
                                const SizedBox(height: 8),
                                Text('Tunai Kasir', style: TextStyle(color: metodePembayaran == 'Cash' ? warnaHijau : unselectedText, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setStateBottomSheet(() => metodePembayaran = 'QR'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: metodePembayaran == 'QR' ? warnaHijau.withValues(alpha: 0.1) : boxBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: metodePembayaran == 'QR' ? warnaHijau : borderColor),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.qr_code_scanner, color: metodePembayaran == 'QR' ? warnaHijau : unselectedText, size: 28),
                                const SizedBox(height: 8),
                                Text('QRIS', style: TextStyle(color: metodePembayaran == 'QR' ? warnaHijau : unselectedText, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isProses
                          ? null
                          : () async {
                              setStateBottomSheet(() => isProses = true);
                              await prosesBookingDatabase(context, kodeBarang, namaBarang, kategori, harga, metodePembayaran);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isProses
                          ? const SizedBox(
                              height: 24, width: 24,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : const Text('Beli Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static Future<String> cekStatusMidtrans(String orderId) async {
    // API endpoint for checking status in sandbox
    String serverKey = 'sYBBbAhLnho2N1cpJ7Oq';
    String basicAuth = 'Basic ${base64Encode(utf8.encode('$serverKey:'))}';
    var url = Uri.parse('https://api.midtrans.com/v2/$orderId/status');

    try {
      var response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
      );
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data['transaction_status'] ?? 'unknown';
      } else {
        return 'error';
      }
    } catch (e) {
      return 'error';
    }
  }
}