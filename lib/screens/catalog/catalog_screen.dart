import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../dashboard/navigation_and_dashboard_screen.dart';
import '../../utils/transaction_helper.dart';
import '../../widgets/header_logo.dart';
import '../../utils/currency_format.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  // ===========================================================================
  // TAMPILAN HALAMAN KATALOG UTAMA
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header (Replaces AppBar)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'KATALOG PAKET',
                      style: Theme.of(context).appBarTheme.titleTextStyle,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search Box
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: TextField(
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontFamily: 'Inter',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cari...',
                        hintStyle: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('inventaris').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: colorScheme.primaryContainer));
                  }
                  
                  List<QueryDocumentSnapshot> docs = snapshot.hasData ? snapshot.data!.docs : [];
                  
                  // Extract unique categories from DB
                  Set<String> catSet = {};
                  for (var doc in docs) {
                    var data = doc.data() as Map<String, dynamic>;
                    if (data['kategori'] != null && data['kategori'].toString().trim().isNotEmpty) {
                      catSet.add(data['kategori']);
                    }
                  }
                  // Force include 'Semua' and any specific ones if needed, but the prompt says 'mengikuti yang ditambahkan pihak aplikasi'
                  List<String> categories = ['Semua', ...catSet.toList()..sort()];

                  return StreamBuilder<UserModel?>(
                    stream: FirebaseAuth.instance.currentUser != null 
                        ? FirestoreService().streamProfilUser(FirebaseAuth.instance.currentUser!.uid) 
                        : const Stream.empty(),
                    builder: (context, userSnapshot) {
                      bool isMemberAktif = userSnapshot.data?.statusMember ?? false;
                      if (isMemberAktif && userSnapshot.data?.tanggalBerakhirMember != null && DateTime.now().isAfter(userSnapshot.data!.tanggalBerakhirMember!)) {
                        isMemberAktif = false;
                      }

                      // Filter products
                      var filteredDocs = docs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        String nama = (data['nama_barang'] ?? '').toLowerCase();
                        String kat = data['kategori'] ?? '';

                        bool matchesSearch = nama.contains(_searchQuery.toLowerCase());
                        bool matchesCategory = _selectedCategory == 'Semua' || kat.toLowerCase() == _selectedCategory.toLowerCase();

                        return matchesSearch && matchesCategory;
                      }).toList();

                      return Column(
                        children: [
                          // Category Tabs
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: categories.map((cat) {
                                bool isSelected = _selectedCategory == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 12.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedCategory = cat;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? (isDark ? colorScheme.primaryContainer.withValues(alpha: 0.1) : colorScheme.primaryContainer)
                                            : (isDark ? Colors.transparent : colorScheme.surfaceContainerLowest),
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(
                                          color: isSelected
                                              ? (colorScheme.primaryContainer)
                                              : colorScheme.outlineVariant,
                                        ),
                                      ),
                                      child: Text(
                                        cat,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? (isDark ? colorScheme.primaryContainer : Colors.white)
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Content Area (Scrollable)
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(
                                bottom: kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 16.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Palette Paket Gym (Always above products, but maybe hidden if a specific category other than 'Semua' or 'Paket Gym' is selected? User said "selalu di atas kartu produk")
                                  if (_selectedCategory == 'Semua' || _selectedCategory.toLowerCase().contains('paket'))
                                    Padding(
                                      padding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
                                      child: PalettePaketGym(isMemberAktif: isMemberAktif, namaPaketAktif: userSnapshot.data?.paketAktif),
                                    ),
                                  
                                  // Product Grid
                                  if (filteredDocs.isEmpty)
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Text(
                                          'Tidak ada barang yang cocok.',
                                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                                        ),
                                      ),
                                    )
                                  else
                                    GridView.builder(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        mainAxisExtent: 280, 
                                      ),
                                      itemCount: filteredDocs.length,
                                      itemBuilder: (context, index) {
                                        var doc = filteredDocs[index];
                                        var data = doc.data() as Map<String, dynamic>;

                      String namaBarang = data['nama_barang'] ?? 'Unknown';
                      String kategori = data['kategori'] ?? 'Lain-lain';
                      int stok = (data['stok'] as num?)?.toInt() ?? 0;
                      bool stokTersedia = stok > 0;
                      int harga = (data['harga'] as num?)?.toInt() ?? 0;

                      IconData catIcon = kategori == 'Minuman'
                          ? Icons.local_drink
                          : (kategori == 'Suplemen'
                                ? Icons.medication
                                : Icons.fitness_center);
                      String dummyDesc = kategori == 'Minuman'
                          ? 'Intra-workout hydration formula.'
                          : 'High-quality supplement for your workout.';

                      return Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0x991E1E1E)
                              : colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : colorScheme.outlineVariant.withValues(
                                    alpha: 0.3,
                                  ),
                          ),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Image/Icon Placeholder
                                Container(
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? colorScheme.surfaceContainer
                                        : colorScheme.surfaceContainerLow,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      catIcon,
                                      size: 64,
                                      color: stokTersedia
                                          ? (colorScheme.primaryContainer)
                                          : colorScheme.error,
                                    ),
                                  ),
                                ),

                                // Details
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Category Label
                                        Row(
                                          children: [
                                            Icon(
                                              catIcon,
                                              size: 14,
                                              color: colorScheme.primaryContainer,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                kategori.toUpperCase(),
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 10,
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.5,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),

                                        // Title
                                        Text(
                                          namaBarang,
                                          style: TextStyle(
                                            fontFamily: 'Montserrat',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: colorScheme.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),

                                        // Description
                                        Text(
                                          data['deskripsi'] ?? dummyDesc,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 12,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),

                                        const Spacer(),

                                        // Price & Button
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              CurrencyFormat.convertToIdr(harga),
                                              style: TextStyle(
                                                fontFamily: 'Montserrat',
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16,
                                                color: colorScheme.primaryContainer,
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: stokTersedia
                                                  ? () =>
                                                        TransactionHelper.tampilkanDialogBooking(
                                                          context,
                                                          namaBarang,
                                                          harga,
                                                          kategori,
                                                          kodeBarang: doc.id,
                                                        )
                                                  : null,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: stokTersedia
                                                    ? colorScheme.primaryContainer
                                                    : colorScheme
                                                          .surfaceContainerHigh,
                                                foregroundColor: stokTersedia
                                                    ? Colors.black
                                                    : colorScheme
                                                          .onSurfaceVariant,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                elevation: stokTersedia ? 2 : 0,
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    stokTersedia
                                                        ? Icons
                                                              .add_shopping_cart
                                                        : Icons.block,
                                                    size: 16,
                                                  ),
                                                  if (stokTersedia) ...[
                                                    const SizedBox(width: 4),
                                                    const Text(
                                                      'Beli',
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Stock Badge
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: stokTersedia
                                      ? colorScheme.primaryContainer
                                      : colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: stokTersedia
                                        ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                                        : colorScheme.error.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Text(
                                  stokTersedia ? 'Stok: $stok' : 'Habis',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: stokTersedia
                                        ? (isDark ? Colors.black : Colors.white)
                                        : colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
