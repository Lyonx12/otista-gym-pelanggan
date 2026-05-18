import 'package:flutter/material.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _halamanSaatIni = 0;

  final List<Map<String, String>> _dataOnboarding = [
    {
      "judul": "Selamat Datang di Gym Otista",
      "deskripsi": "Pengalaman kebugaran masa depan ada di genggaman Anda. Pantau aktivitas dan jadwal dengan mudah.",
      "ikon": "fitness_center"
    },
    {
      "judul": "Booking Kelas Cepat",
      "deskripsi": "Jangan sampai kehabisan kuota! Pesan kelas Yoga, Zumba, atau Power Lifting favorit Anda dalam hitungan detik.",
      "ikon": "event_available"
    },
    {
      "judul": "Akses Tanpa Kartu Fisik",
      "deskripsi": "Gunakan QR Code cerdas Anda untuk masuk ke area Gym dan nikmati transaksi yang serba digital.",
      "ikon": "qr_code_scanner"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Tombol Lewati (Skip)
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => _menujuLogin(context),
                child: const Text('Lewati', style: TextStyle(color: Colors.grey)),
              ),
            ),
            
            // Konten Geser (PageView)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _halamanSaatIni = index;
                  });
                },
                itemCount: _dataOnboarding.length,
                itemBuilder: (context, index) {
                  return _buatHalamanKonten(
                    _dataOnboarding[index]["judul"]!,
                    _dataOnboarding[index]["deskripsi"]!,
                    _dapatkanIkon(_dataOnboarding[index]["ikon"]!),
                  );
                },
              ),
            ),
            
            // Indikator Titik dan Tombol Lanjut
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Titik Indikator
                  Row(
                    children: List.generate(
                      _dataOnboarding.length,
                      (index) => _buatTitikIndikator(index),
                    ),
                  ),
                  
                  // Tombol Lanjut / Mulai
                  ElevatedButton(
                    onPressed: () {
                      if (_halamanSaatIni == _dataOnboarding.length - 1) {
                        _menujuLogin(context);
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF39FF14),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      _halamanSaatIni == _dataOnboarding.length - 1 ? 'Mulai' : 'Lanjut',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi Pembantu untuk membuat konten halaman
  Widget _buatHalamanKonten(String judul, String deskripsi, IconData ikon) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF39FF14).withValues(alpha: 0.1),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF39FF14).withValues(alpha: 0.2),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Icon(ikon, size: 100, color: const Color(0xFF39FF14)),
          ),
          const SizedBox(height: 50),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            deskripsi,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }

  // Fungsi Pembantu untuk menggambar titik
  Widget _buatTitikIndikator(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _halamanSaatIni == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _halamanSaatIni == index ? const Color(0xFF39FF14) : Colors.grey,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  // Fungsi untuk konversi string ke IconData
  IconData _dapatkanIkon(String namaIkon) {
    switch (namaIkon) {
      case 'event_available': return Icons.event_available;
      case 'qr_code_scanner': return Icons.qr_code_scanner;
      case 'fitness_center': default: return Icons.fitness_center;
    }
  }

  void _menujuLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }
}