import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import '../progress/statistic_activity_screen.dart';
import 'setting_profile_screen.dart';
import 'setting_screen.dart';
import '../../widgets/header_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final primaryContainer = theme.colorScheme.primaryContainer;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = onSurface.withValues(alpha: 0.7);
    final cardColor = theme.colorScheme.secondary; // Container Abu
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);

    final authService = AuthService();
    final userAuth = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context) ? IconButton(
          icon: Icon(Icons.arrow_back, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
          onPressed: () => Navigator.pop(context),
        ) : null,
        title: Text(
          'PROFIL PELANGGAN',
          style: theme.appBarTheme.titleTextStyle,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfileScreen()),
              );
            },
          )
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: userAuth != null
            ? firestoreService.streamProfilUser(userAuth.uid)
            : const Stream.empty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer),
            );
          }

          // Ekstrak data dari Firebase
          UserModel? userData = snapshot.data;
          String namaLengkap = userData?.namaLengkap ?? 'Memuat Nama...';
          String noTelepon = userData?.noTelepon ?? 'Memuat Nomor...';
          bool isAktif = userData?.statusMember ?? false;
          String? urlFoto = userData?.fotoProfil; // asumsikan ini field-nya

          String? namaPaket = userData?.paketAktif;
          Color memberColor = Colors.amber; // Default Elite Member
          if (namaPaket != null) {
            final p = namaPaket.toLowerCase();
            if (p.contains('pelajar')) { memberColor = const Color(0xFF00E5FF); }
            else if (p.contains('1 bulan')) { memberColor = const Color(0xFFFFEA00); }
            else if (p.contains('3 bulan')) { memberColor = const Color(0xFFFF9100); }
            else if (p.contains('6 bulan')) { memberColor = const Color(0xFFAA00FF); }
            else if (p.contains('1 tahun') || p.contains('12 bulan')) { memberColor = const Color(0xFFD50000); }
            else if (p.contains('visit')) { memberColor = primaryContainer; }
          }

          return ListView(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 24.0,
              bottom: kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 24.0,
            ),
            children: [
              // Profile Section
              Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isAktif ? memberColor : primaryContainer,
                            width: 4,
                          ),
                          color: cardColor,
                          boxShadow: [
                            BoxShadow(
                              color: isAktif ? memberColor.withValues(alpha: 0.5) : primaryContainer.withValues(alpha: isDark ? 0.6 : 0.4),
                              blurRadius: isDark ? 20 : 10,
                              spreadRadius: isDark ? 5 : 2,
                            ),
                          ],
                          image: urlFoto != null && urlFoto.isNotEmpty
                              ? DecorationImage(
                                  image: urlFoto.startsWith('data:image')
                                      ? MemoryImage(base64Decode(urlFoto.split(',').last)) as ImageProvider
                                      : NetworkImage(urlFoto),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: urlFoto == null || urlFoto.isEmpty
                            ? Center(
                                child: Icon(
                                  Icons.person,
                                  size: 64,
                                  color: isAktif ? memberColor : primaryContainer,
                                ),
                              )
                            : null,
                      ),
                      if (isAktif)
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: memberColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: backgroundColor, width: 2),
                            boxShadow: [
                              BoxShadow(color: memberColor, blurRadius: 10),
                            ]
                          ),
                          child: const Icon(Icons.fitness_center, color: Colors.black, size: 16),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    namaLengkap,
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isAktif ? (namaPaket?.toUpperCase() ?? 'ELITE MEMBER') : 'REGULER',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Info Card
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Nama Lengkap
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.05) : primaryContainer.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.person, color: primaryContainer, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nama Lengkap',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  namaLengkap,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: borderColor, height: 1),
                    
                    // Nomor Telepon
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.05) : primaryContainer.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.phone, color: primaryContainer, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nomor Telepon',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  noTelepon,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Menu Cards
              Column(
                children: [
                  // Pengaturan Aplikasi
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4)
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.05) : primaryContainer.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.settings, color: primaryContainer, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Pengaturan Aplikasi',
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: onSurface,
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Statistik & Progres Latihan
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProgressScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4)
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: 4,
                            child: Container(color: primaryContainer),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: primaryContainer.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.bar_chart, color: primaryContainer, size: 20),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    'Statistik & Progres Latihan',
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: onSurface,
                                    ),
                                  ),
                                ),
                                Icon(Icons.chevron_right, color: onSurfaceVariant),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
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
                                      style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
                      shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 4,
                    ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Keluar Aplikasi',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Icon(Icons.logout),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}



