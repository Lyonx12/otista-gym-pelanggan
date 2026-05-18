import 'package:flutter/material.dart';
import '../../widgets/empty_state_widget.dart';
import '../../models/paket_model.dart';
import '../../services/firestore_service.dart';
import 'checkout_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF39FF14), // Header tetap Hijau
          elevation: 0, // Matikan shadow agar rapi
          iconTheme: const IconThemeData(color: Colors.black),
          title: const Text(
            'Katalog Otista Gym',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
              onPressed: () {},
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(120), 
            child: Container(
              color: Colors.black, 
              child: Column(
                children: [
                  // 1. Kotak Pencarian
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Cari paket atau suplemen...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[900], 
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  // 2. Tab Bar
                  const TabBar(
                    indicatorColor: Color(0xFF39FF14), 
                    indicatorWeight: 3,
                    labelColor: Color(0xFF39FF14), 
                    unselectedLabelColor: Colors.grey, 
                    tabs: [
                      Tab(text: 'Paket Gym'),
                      Tab(text: 'Produk & Suplemen'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            _DaftarPaketGym(), // Terhubung ke Firebase
            _DaftarProduk(),   // Statis
          ],
        ),
      ),
    );
  }
}

// === TAB 1: DAFTAR PAKET GYM (TERHUBUNG FIREBASE) ===
class _DaftarPaketGym extends StatefulWidget {
  const _DaftarPaketGym();

  @override
  State<_DaftarPaketGym> createState() => _DaftarPaketGymState();
}

class _DaftarPaketGymState extends State<_DaftarPaketGym> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<PaketModel>> _futurePaket;

  @override
  void initState() {
    super.initState();
    // Memanggil data saat widget pertama kali dirender
    _futurePaket = _firestoreService.ambilDaftarPaket();
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return FutureBuilder<List<PaketModel>>(
      future: _futurePaket,
      builder: (context, snapshot) {
        // Status 1: Sedang memuat (Loading)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const EmptyStateWidget(pesan: 'Belum ada paket gym yang tersedia saat ini.');
        }

        // Status 2: Terjadi galat (Error)
        if (snapshot.hasError) {
          return const Center(
            child: Text('Gagal memuat data. Periksa koneksi internet.'),
          );
        }

        // Status 3: Data berhasil ditarik, tapi kosong
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Belum ada paket gym yang tersedia saat ini.'),
          );
        }

        // Status 4: Data tersedia
        List<PaketModel> daftarPaket = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: daftarPaket.length,
          itemBuilder: (context, index) {
            final paket = daftarPaket[index];
            return Card(
              color: warnaTema.surface,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFF39FF14).withValues(alpha: 0.15),
                  child: const Icon(Icons.fitness_center, color: Color(0xFF39FF14)),
                ),
                title: Text(
                  paket.namaPaket,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(paket.deskripsi),
                trailing: Text(
                  'Rp ${paket.harga}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF39FF14),
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckoutScreen(paket: paket),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// === TAB 2: DAFTAR PRODUK (TETAP STATIS UNTUK SEMENTARA) ===
class _DaftarProduk extends StatelessWidget {
  const _DaftarProduk();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buatItemProduk(
          context,
          'Air Mineral 600ml',
          'Hidrasi selama latihan',
          'Rp 5.000',
          Icons.water_drop,
        ),
        _buatItemProduk(
          context,
          'Whey Protein (Eceran)',
          'Pemulihan otot pasca-latihan',
          'Rp 15.000',
          Icons.bolt,
        ),
        _buatItemProduk(
          context,
          'Pre-Workout Shot',
          'Energi ekstra sebelum latihan',
          'Rp 20.000',
          Icons.flash_on,
        ),
      ],
    );
  }

  Widget _buatItemProduk(
    BuildContext context,
    String judul,
    String deskripsi,
    String harga,
    IconData ikon,
  ) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF39FF14).withValues(alpha: 0.15),
          child: Icon(ikon, color: const Color(0xFF39FF14)),
        ),
        title: Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(deskripsi),
        trailing: Text(
          harga,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF39FF14),
          ),
        ),
      ),
    );
  }
}