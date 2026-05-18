import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import '../progress/progress_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Fungsi pembantu untuk membuat inisial nama
  String _dapatkanInisial(String nama) {
    if (nama.isEmpty || nama == 'Memuat Nama...') return '?';
    List<String> kata = nama.trim().split(' ');
    if (kata.length > 1) {
      return '${kata[0][0]}${kata[1][0]}'.toUpperCase();
    }
    return nama[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;
    final authService = AuthService();

    // Instansiasi layanan Firebase
    final userAuth = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon Otista
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Profil Saya',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.black), // Ikon pensil
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: userAuth != null
            ? firestoreService.streamProfilUser(userAuth.uid)
            : const Stream.empty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF39FF14)),
            );
          }

          // Ekstrak data dari Firebase
          UserModel? userData = snapshot.data;
          String namaLengkap = userData?.namaLengkap ?? 'Memuat Nama...';
          String noTelepon = userData?.noTelepon ?? 'Memuat Nomor...';

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const SizedBox(height: 20),
              // Foto Profil dengan Inisial Nama
              Center(
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: const Color(0xFF39FF14), // Garis luar Neon
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: Colors.black, // Latar dalam Hitam
                    child: Text(
                      _dapatkanInisial(namaLengkap),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF39FF14),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Informasi Pengguna (Data Asli Firebase)
              Card(
                color: warnaTema.surface,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.badge, color: Colors.grey),
                      title: const Text('Nama Lengkap'),
                      subtitle: Text(
                        namaLengkap,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone, color: Colors.grey),
                      title: const Text('Nomor Telepon'),
                      subtitle: Text(
                        noTelepon,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Menu Pengaturan
              Card(
                color: warnaTema.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.settings, color: Colors.grey),
                  title: const Text('Pengaturan Aplikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ),

              // Menu Statistik Latihan
              Card(
                color: warnaTema.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.bar_chart,
                    color: Color(0xFF39FF14),
                  ),
                  title: const Text('Statistik & Progres Latihan'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProgressScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Logout
              ElevatedButton.icon(
                onPressed: () async {
                  await authService.keluar();

                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.black),
                label: const Text(
                  'Keluar Aplikasi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF39FF14),
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}