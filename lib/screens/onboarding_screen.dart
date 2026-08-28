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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryContainer = theme.colorScheme.primaryContainer;
    final onSurface = theme.colorScheme.onSurface;
    final bgColor = theme.scaffoldBackgroundColor;
    
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Tombol Lewati (Skip)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 8.0),
                child: TextButton(
                  onPressed: () => _menujuLogin(context),
                  child: Text('Lewati', style: TextStyle(color: onSurface.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                ),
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
                    isDark,
                    primaryContainer,
                    onSurface,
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
                      (index) => _buatTitikIndikator(index, primaryContainer, isDark),
                    ),
                  ),
                  
                  // Tombol Lanjut / Mulai
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: primaryContainer.withValues(alpha: isDark ? 0.4 : 0.6),
                          blurRadius: isDark ? 20 : 10,
                          spreadRadius: isDark ? 2 : 1,
                        ),
                      ],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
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
                        backgroundColor: primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _halamanSaatIni == _dataOnboarding.length - 1 ? 'Mulai' : 'Lanjut',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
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
  Widget _buatHalamanKonten(String judul, String deskripsi, IconData ikon, bool isDark, Color primaryContainer, Color onSurface) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
              border: Border.all(
                color: primaryContainer.withValues(alpha: 0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryContainer.withValues(alpha: 0.05),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                ikon, 
                size: 90, 
                color: primaryContainer,
                shadows: [
                  Shadow(
                    color: primaryContainer.withValues(alpha: 0.5),
                    blurRadius: isDark ? 20 : 10,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 50),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: onSurface, letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
          Text(
            deskripsi,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: onSurface.withValues(alpha: 0.7), height: 1.6),
          ),
        ],
      ),
    );
  }

  // Fungsi Pembantu untuk menggambar titik
  Widget _buatTitikIndikator(int index, Color primaryContainer, bool isDark) {
    bool isActive = _halamanSaatIni == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive ? primaryContainer : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
        boxShadow: isActive ? [
          BoxShadow(
            color: primaryContainer.withValues(alpha: 0.5),
            blurRadius: isDark ? 8 : 4,
          ),
        ] : null,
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
