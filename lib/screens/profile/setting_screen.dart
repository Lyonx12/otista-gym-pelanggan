import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme_notifier.dart';
import '../help/inventory_complaint_screen.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // =========================================================
  // 1. (Dihapus: Pengaturan Bahasa dan Notifikasi Dummy)
  // =========================================================

  // =========================================================
  // 2. FUNGSI UBAH KATA SANDI (DENGAN VERIFIKASI SANDI LAMA)
  // =========================================================
  void _tampilkanDialogUbahSandi(BuildContext context, ColorScheme warnaTema) {
    final TextEditingController sandiLamaController = TextEditingController();
    final TextEditingController sandiBaruController = TextEditingController();
    bool sedangMemuat = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: warnaTema.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('UBAH KATA SANDI', style: TextStyle(color: warnaTema.onSurface, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Demi keamanan, masukkan kata sandi Anda saat ini sebelum membuat kata sandi baru (minimal 6 karakter).',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  
                  // Input Sandi Lama
                  TextField(
                    controller: sandiLamaController,
                    obscureText: true,
                    style: TextStyle(color: warnaTema.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Kata Sandi Saat Ini',
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[900] : Colors.grey[200],
                      prefixIcon: const Icon(Icons.lock_clock, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Input Sandi Baru
                  TextField(
                    controller: sandiBaruController,
                    obscureText: true,
                    style: TextStyle(color: warnaTema.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Kata Sandi Baru',
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[900] : Colors.grey[200],
                      prefixIcon: Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.primaryContainer),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Theme.of(context).colorScheme.primaryContainer, width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: sedangMemuat ? null : () => Navigator.pop(ctx),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: sedangMemuat ? null : () async {
                    String sandiLama = sandiLamaController.text.trim();
                    String sandiBaru = sandiBaruController.text.trim();
                    
                    if (sandiLama.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sandi saat ini harus diisi!'), backgroundColor: Colors.red));
                      return;
                    }
                    if (sandiBaru.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kata sandi baru minimal 6 karakter!'), backgroundColor: Colors.red));
                      return;
                    }

                    setStateDialog(() => sedangMemuat = true);

                    try {
                      User? user = FirebaseAuth.instance.currentUser;
                      if (user != null && user.email != null) {
                        // 1. Re-autentikasi dengan sandi lama
                        AuthCredential credential = EmailAuthProvider.credential(
                          email: user.email!,
                          password: sandiLama,
                        );
                        await user.reauthenticateWithCredential(credential);

                        // 2. Jika sandi lama benar, langsung update ke sandi baru
                        await user.updatePassword(sandiBaru);
                        
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kata sandi berhasil diubah!')),
                          );
                        }
                      }
                    } on FirebaseAuthException catch (e) {
                      if (context.mounted) {
                        setStateDialog(() => sedangMemuat = false);
                        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gagal. Kata sandi saat ini salah!'), backgroundColor: Colors.red),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Terjadi kesalahan: ${e.message}'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,

                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: sedangMemuat
                      ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black))
                      : const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================
  // 3. FUNGSI WHATSAPP ADMIN
  // =========================================================
  Future<void> _bukaWhatsAppGym(BuildContext context) async {
    const String nomorWhatsApp = '6281234567890'; 
    const String pesan = 'Halo Petugas Otista Gym, saya butuh bantuan terkait aplikasi / keanggotaan saya.';
    
    final Uri urlWhatsApp = Uri.parse('https://wa.me/$nomorWhatsApp?text=${Uri.encodeComponent(pesan)}');

    try {
      if (await canLaunchUrl(urlWhatsApp)) {
        await launchUrl(urlWhatsApp, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aplikasi WhatsApp tidak terdeteksi di perangkat Anda.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching WhatsApp: $e');
    }
  }

  // =========================================================
  // 4. FUNGSI FITUR BELUM TERSEDIA
  // =========================================================
  void _tampilkanFiturBelumTersedia(BuildContext context) {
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

  // =========================================================
  // 5. FUNGSI HAPUS AKUN
  // =========================================================
  Future<void> _hapusAkun(BuildContext context) async {
    final TextEditingController noTeleponController = TextEditingController();
    final TextEditingController sandiController = TextEditingController();
    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              title: const Text('Hapus Akun', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Akun Anda akan dibekukan selama 30 hari sebelum dihapus secara otomatis. Selama masa pembekuan, riwayat data Anda masih disimpan oleh sistem manajemen. Silakan masukkan nomor telepon dan kata sandi Anda untuk konfirmasi pembekuan akun.',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noTeleponController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: const InputDecoration(labelText: 'Nomor Telepon (contoh: 08123...)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: sandiController,
                    obscureText: true,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: const InputDecoration(labelText: 'Kata Sandi'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(ctx),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    String noTelp = noTeleponController.text.trim();
                    String sandi = sandiController.text.trim();
                    
                    if (noTelp.isEmpty || sandi.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor telepon dan sandi wajib diisi!'), backgroundColor: Colors.red));
                      return;
                    }

                    setState(() { isLoading = true; });

                    try {
                      String cleanPhone = noTelp.replaceAll(' ', '');
                      String emailInternal = '$cleanPhone@otistagym.com';
                      User? user = FirebaseAuth.instance.currentUser;
                      
                      if (user != null) {
                        // Re-authenticate
                        AuthCredential credential = EmailAuthProvider.credential(email: emailInternal, password: sandi);
                        await user.reauthenticateWithCredential(credential);
                        
                        // Flag firestore document for deletion in 30 days instead of deleting it immediately
                        DateTime tanggalHapus = DateTime.now().add(const Duration(days: 30));
                        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                          'status_akun': 'dibekukan',
                          'tanggal_hapus_otomatis': Timestamp.fromDate(tanggalHapus),
                        });
                        
                        // Delete firebase auth account (mencegah login kembali tanpa bantuan petugas)
                        await user.delete();

                        // Clean local preferences
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('sudah_login', false);

                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                            (route) => false,
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesi telah berakhir, silakan login ulang.'), backgroundColor: Colors.orangeAccent));
                          Navigator.pop(ctx);
                        }
                      }
                    } on FirebaseAuthException catch (e) {
                      String pesanError = 'Gagal menghapus akun.';
                      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
                        pesanError = 'Nomor telepon atau kata sandi salah!';
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesanError), backgroundColor: Colors.red));
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Terjadi kesalahan.'), backgroundColor: Colors.red));
                      }
                    } finally {
                      setState(() { isLoading = false; });
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  child: isLoading 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                      : const Text('Bekukan Akun'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      appBar: AppBar( 
        title: Text('PENGATURAN', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildGroup(warnaTema, 'UMUM', [
            _buildItem(
              Icons.dark_mode, 
              'Mode Gelap', 
              '',
              customTrailing: Switch(
                value: themeNotifier.value == ThemeMode.dark || (themeNotifier.value == ThemeMode.system && Theme.of(context).brightness == Brightness.dark),
                activeTrackColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                activeThumbColor: Theme.of(context).colorScheme.primaryContainer,
                onChanged: (val) {
                  setState(() {
                    themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                  });
                },
              ),
            ),
          ]),
          const SizedBox(height: 24),
          _buildGroup(warnaTema, 'KEAMANAN', [
            _buildItem(
              Icons.lock_outline, 
              'Ubah Kata Sandi', 
              '',
              onTap: () => _tampilkanDialogUbahSandi(context, warnaTema),
            ),
            _buildItem(
              Icons.fingerprint, 
              'Biometrik / Face ID', 
              'Nonaktif',
              onTap: () => _tampilkanFiturBelumTersedia(context),
            ),
          ]),
          const SizedBox(height: 24),
          _buildGroup(warnaTema, 'TENTANG', [
            _buildItem(Icons.info_outline, 'Versi Aplikasi', 'v1.0.0 (Build KP)'),
            _buildItem(Icons.description_outlined, 'Syarat & Ketentuan', '', onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: warnaTema.surface,
                  title: Text('SYARAT & KETENTUAN', style: TextStyle(color: warnaTema.onSurface)),
                  content: const Text(
                    '1. Keanggotaan Gym Otista bersifat mutlak dan tidak dapat dipindahtangankan.\n2. Wajib memindai QR Code saat masuk ke area gym.\n3. Menjaga kebersihan fasilitas bersama.',
                    style: TextStyle(color: Colors.grey, height: 1.5),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Tutup', style: TextStyle(color: Theme.of(context).colorScheme.primaryContainer))),
                  ],
                ),
              );
            }),
            _buildItem(
              Icons.report_problem_outlined, 
              'Laporkan Kerusakan / Kendala', 
              '',
              onTap: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const ComplaintFormScreen()),
                );
              }
            ),
            _buildItem(
              Icons.chat, // Ikon Chat diubah
              'WhatsApp Petugas Gym', // Judul langsung tembak ke nama aplikasi WhatsApp
              '',
              onTap: () => _bukaWhatsAppGym(context), 
            ),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _hapusAkun(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.delete_forever),
                  SizedBox(width: 16),
                  Text(
                    'Hapus Akun',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroup(ColorScheme warnaTema, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 2)
        ),
        const SizedBox(height: 16),
        Card(
          color: warnaTema.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: _tambahkanGarisPemisah(children),
          ),
        ),
      ],
    );
  }

  List<Widget> _tambahkanGarisPemisah(List<Widget> children) {
    List<Widget> result = [];
    for (int i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(Divider(height: 1, color: Colors.grey.withValues(alpha: 0.3)));
      }
    }
    return result;
  }

  Widget _buildItem(IconData icon, String title, String trailing, {VoidCallback? onTap, Widget? customTrailing, Color? iconColor}) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primaryContainer), 
      title: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
      trailing: customTrailing ?? ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                trailing, 
                style: const TextStyle(color: Colors.grey),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              )
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
      onTap: onTap ?? () {}, 
    );
  }
}





