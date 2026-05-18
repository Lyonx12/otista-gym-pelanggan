import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black, // Background tema gelap konsisten
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon Otista
        foregroundColor: Colors.black,
        elevation: 2,
        title: const Text('Statistik Latihan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu Ringkasan Utama (Gradien Neon)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF39FF14).withValues(alpha: 0.2),
                    warnaTema.surface,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF39FF14).withValues(alpha: 0.5)),
              ),
              child: Column(
                children: [
                  const Text('Total Kunjungan Bulan Ini', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('12', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF39FF14))),
                      Text(' kali', style: TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Progress Bar Target Mingguan
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Target Mingguan (4x)', style: TextStyle(fontSize: 14, color: Colors.white)),
                          Text('75%', style: TextStyle(color: Color(0xFF39FF14), fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: 0.75, // 75% selesai (3 dari 4 kali kunjungan)
                          minHeight: 12,
                          backgroundColor: Colors.grey.shade800,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF39FF14)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Metrik Kebugaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),

            // Grid Metrik (Kotak-kotak kecil 2x2)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(), // Agar bisa di-scroll bersama halaman utama
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buatKartuMetrik(context, 'Kalori Terbakar', '3.240', 'kcal', Icons.local_fire_department, Colors.orange),
                _buatKartuMetrik(context, 'Durasi Latihan', '18', 'jam', Icons.timer, Colors.blueAccent),
                _buatKartuMetrik(context, 'Kelas Diikuti', '5', 'sesi', Icons.event_available, Colors.purpleAccent),
                _buatKartuMetrik(context, 'Massa Otot', '+1.2', 'kg', Icons.fitness_center, const Color(0xFF39FF14)),
              ],
            ),

            const SizedBox(height: 32),
            
            // Simulasi Grafik Aktivitas
            const Text('Aktivitas 7 Hari Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            Container(
              height: 180, 
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900], // Abu gelap senada
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buatBatangGrafik('Sen', 0.8),
                  _buatBatangGrafik('Sel', 0.0),
                  _buatBatangGrafik('Rab', 0.6),
                  _buatBatangGrafik('Kam', 0.9),
                  _buatBatangGrafik('Jum', 0.4),
                  _buatBatangGrafik('Sab', 1.0), // Puncak latihan
                  _buatBatangGrafik('Min', 0.0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi pembantu membuat kartu metrik kecil
  Widget _buatKartuMetrik(BuildContext context, String judul, String nilai, String satuan, IconData ikon, Color warnaIkon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900], 
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10), // Tambah border tipis agar elegan
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(ikon, color: warnaIkon, size: 28),
          const Spacer(),
          Text(judul, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(nilai, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(width: 4),
              Text(satuan, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  // Fungsi pembantu membuat tiang grafik bar
  Widget _buatBatangGrafik(String hari, double persentase) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 20,
          height: 100 * persentase, // Tinggi tiang berdasarkan persentase
          decoration: BoxDecoration(
            color: persentase > 0 ? const Color(0xFF39FF14) : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Text(hari, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}