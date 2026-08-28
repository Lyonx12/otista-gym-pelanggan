import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/workout_timer_service.dart';
import 'theme_notifier.dart';

void main() async {
  // Wajib ditambahkan agar Flutter siap merender UI sebelum Firebase berjalan
  WidgetsFlutterBinding.ensureInitialized();

  // Menyalakan mesin Firebase sesuai platform yang berjalan
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Mengaktifkan mode offline Firestore
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  // Inisialisasi Notification Service
  await NotificationService().init();
  await NotificationService().requestPermission();
  NotificationService().startListeningToAuthAndNotifications();

  runApp(
    ChangeNotifierProvider<WorkoutTimerService>(
      create: (_) => WorkoutTimerService(),
      child: const AplikasiGym(),
    ),
  );
}

class AplikasiGym extends StatelessWidget {
  const AplikasiGym({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, ThemeMode currentMode, child) {
        // MENGAMANKAN UX: Bungkus dengan GestureDetector untuk Auto-Unfocus Keyboard
        return GestureDetector(
          onTap: () {
            // Otomatis menutup/menurunkan keyboard virtual saat area kosong di layar ditekan
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: MaterialApp(
            title: 'Aplikasi Gym',
            debugShowCheckedModeBanner: false,

            // === TEMA MODE TERANG (LIGHT MODE) ===
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFE6E6E6), // Abu-abu muda (10% lebih gelap dari putih)
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF106E00), // Hijau Gelap
                onPrimary: Color(0xFFFFFFFF),
                primaryContainer: Color(0xFF106E00), // Hijau Gelap
                onPrimaryContainer: Color(0xFFFFFFFF),
                secondary: Color(0xFFF5F5F5), // Abu Muda
                onSecondary: Color(0xFF000000),
                surface: Color(0xFFFFFFFF), // Putih
                onSurface: Color(0xFF000000), // Hitam
                error: Color(0xFFBA1A1A),
                onError: Color(0xFFFFFFFF),
              ),
              fontFamily: 'Montserrat',
              textTheme: const TextTheme(
                displayLarge: TextStyle(fontFamily: 'Montserrat'),
                displayMedium: TextStyle(fontFamily: 'Montserrat'),
                displaySmall: TextStyle(fontFamily: 'Montserrat'),
                headlineLarge: TextStyle(fontFamily: 'Montserrat'),
                headlineMedium: TextStyle(fontFamily: 'Montserrat'),
                headlineSmall: TextStyle(fontFamily: 'Montserrat'),
                titleLarge: TextStyle(fontFamily: 'Montserrat'),
                titleMedium: TextStyle(fontFamily: 'Montserrat'),
                titleSmall: TextStyle(fontFamily: 'Montserrat'),
                bodyLarge: TextStyle(fontFamily: 'Montserrat'),
                bodyMedium: TextStyle(fontFamily: 'Montserrat'),
                bodySmall: TextStyle(fontFamily: 'Montserrat'),
                labelLarge: TextStyle(fontFamily: 'Montserrat'),
                labelMedium: TextStyle(fontFamily: 'Montserrat'),
                labelSmall: TextStyle(fontFamily: 'Montserrat'),
              ).apply(bodyColor: const Color(0xFF000000), displayColor: const Color(0xFF000000)), // Hitam
              cardTheme: const CardThemeData(
                color: Color(0xFFFFFFFF), // Putih
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFFFFFFF), // Putih
                foregroundColor: Color(0xFF106E00), // Hijau Gelap
                elevation: 0,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  fontFamily: 'Montserrat',
                  color: Color(0xFF106E00),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Color(0xFF106E00),
                      blurRadius: 4, // Sinar gelap hijau tua
                    ),
                  ],
                ),
                iconTheme: IconThemeData(
                  color: Color(0xFF106E00),
                  shadows: [
                    Shadow(color: Color(0xFF106E00), blurRadius: 4),
                  ],
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF106E00), // Hijau Gelap
                  foregroundColor: const Color(0xFFFFFFFF), // Putih
                  shadowColor: const Color(0xFF106E00),
                  elevation: 8,
                ),
              ),
              snackBarTheme: const SnackBarThemeData(
                backgroundColor: Color(0xFF000000), // Hitam
                contentTextStyle: TextStyle(
                  color: Color(0xFFFFFFFF), // Putih
                  fontWeight: FontWeight.bold,
                ),
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFFFFFFFF), // Putih
                selectedItemColor: Color(0xFF106E00), // Hijau Gelap
                unselectedItemColor: Colors.grey,
              ),
            ),

            // === TEMA MODE GELAP (DARK MODE) ===
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF1A1A1A), // Abu-abu tua (10% lebih terang dari hitam)
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF39FF14), // Hijau Neon
                onPrimary: Color(0xFF000000),
                primaryContainer: Color(0xFF39FF14), // Hijau Neon
                onPrimaryContainer: Color(0xFF000000),
                secondary: Color(0xFF1E1E1E), // Abu Gelap
                onSecondary: Color(0xFFFFFFFF),
                surface: Color(0xFF000000), // Hitam
                onSurface: Color(0xFFFFFFFF), // Putih
                error: Color(0xFFFFB4AB),
                onError: Color(0xFF690005),
              ),
              fontFamily: 'Montserrat',
              textTheme: const TextTheme(
                displayLarge: TextStyle(fontFamily: 'Montserrat'),
                displayMedium: TextStyle(fontFamily: 'Montserrat'),
                displaySmall: TextStyle(fontFamily: 'Montserrat'),
                headlineLarge: TextStyle(fontFamily: 'Montserrat'),
                headlineMedium: TextStyle(fontFamily: 'Montserrat'),
                headlineSmall: TextStyle(fontFamily: 'Montserrat'),
                titleLarge: TextStyle(fontFamily: 'Montserrat'),
                titleMedium: TextStyle(fontFamily: 'Montserrat'),
                titleSmall: TextStyle(fontFamily: 'Montserrat'),
                bodyLarge: TextStyle(fontFamily: 'Montserrat'),
                bodyMedium: TextStyle(fontFamily: 'Montserrat'),
                bodySmall: TextStyle(fontFamily: 'Montserrat'),
                labelLarge: TextStyle(fontFamily: 'Montserrat'),
                labelMedium: TextStyle(fontFamily: 'Montserrat'),
                labelSmall: TextStyle(fontFamily: 'Montserrat'),
              ).apply(bodyColor: const Color(0xFFFFFFFF), displayColor: const Color(0xFFFFFFFF)), // Putih
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF000000), // Hitam
                foregroundColor: Color(0xFF39FF14), // Neon green
                elevation: 0,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  fontFamily: 'Montserrat',
                  color: Color(0xFF39FF14),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Color(0xFF39FF14),
                      blurRadius: 10, // Efek neon glow
                    ),
                  ],
                ),
                iconTheme: IconThemeData(
                  color: Color(0xFF39FF14),
                  shadows: [
                    Shadow(color: Color(0xFF39FF14), blurRadius: 10),
                  ],
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer, // Hijau Neon
                  foregroundColor: const Color(0xFF000000), // Hitam
                  shadowColor: Theme.of(context).colorScheme.primaryContainer,
                  elevation: 10,
                ),
              ),
              snackBarTheme: const SnackBarThemeData(
                backgroundColor: Color(0xFFFFFFFF), // Putih
                contentTextStyle: TextStyle(
                  color: Color(0xFF000000), // Hitam
                  fontWeight: FontWeight.bold,
                ),
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF000000), // Hitam
                selectedItemColor: Color(0xFF39FF14), // Hijau Neon
                unselectedItemColor: Colors.grey,
              ),
            ),

            // Tema dikendalikan oleh ValueNotifier secara dinamis
            themeMode: currentMode,
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}

