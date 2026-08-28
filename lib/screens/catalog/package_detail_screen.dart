import 'package:flutter/material.dart';
import '../../utils/transaction_helper.dart';
import '../../utils/currency_format.dart';

class PackageDetailScreen extends StatelessWidget {
  final Map<String, dynamic> packageData;
  final bool isMemberAktif; // Tambahkan flag untuk mengecek status member aktif

  const PackageDetailScreen({super.key, required this.packageData, this.isMemberAktif = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFFC1C7CE) : const Color(0xFF5F6263);
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('DETAIL PAKET',
          style: theme.appBarTheme.titleTextStyle,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryContainer.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                packageData['durasi'] ?? '',
                style: TextStyle(
                  color: isDark ? primaryContainer : Colors.green.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              packageData['nama'] ?? '',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              packageData['deskripsi'] ?? '',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Harga', style: TextStyle(color: onSurfaceVariant, fontSize: 14)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormat.convertToIdr(packageData['harga']),
                          style: TextStyle(
                            fontSize: 32, 
                            fontWeight: FontWeight.bold, 
                            color: isDark ? primaryContainer : Colors.green.shade800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isMemberAktif
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Anda masih memiliki paket aktif. Tunggu hingga masa aktif langganan Anda berakhir untuk membeli paket baru.'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    : () {
                        String cleanHarga = (packageData['harga'] ?? packageData['harga'] ?? '0').toString().replaceAll('.', '');
                        int hargaVal = int.tryParse(cleanHarga) ?? 0;
                        TransactionHelper.tampilkanDialogBooking(
                          context,
                          packageData['nama'] ?? packageData['nama_paket'] ?? 'Paket Gym',
                          hargaVal,
                          'Paket Gym',
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isMemberAktif ? Colors.grey : primaryContainer,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isMemberAktif ? 'SUDAH BERLANGGANAN' : 'Beli Paket',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isMemberAktif ? Colors.white : Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


