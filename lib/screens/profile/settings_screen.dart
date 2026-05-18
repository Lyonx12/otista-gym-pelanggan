import 'package:flutter/material.dart';
import '../help/help_chat_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black, // Background hitam Otista Gym
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon
        foregroundColor: Colors.black,
        title: const Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildGroup(warnaTema, 'UMUM', [
            _buildItem(Icons.language, 'Bahasa', 'Indonesia'),
            _buildItem(Icons.notifications_active_outlined, 'Notifikasi Push', 'Aktif'),
          ]),
          const SizedBox(height: 24),
          _buildGroup(warnaTema, 'KEAMANAN', [
            _buildItem(Icons.lock_outline, 'Ubah Kata Sandi', ''),
            _buildItem(Icons.fingerprint, 'Biometrik / Face ID', 'Nonaktif'),
          ]),
          const SizedBox(height: 24),
          _buildGroup(warnaTema, 'TENTANG', [
            _buildItem(Icons.info_outline, 'Versi Aplikasi', 'v1.0.0 (Build KP)'),
            _buildItem(Icons.description_outlined, 'Syarat & Ketentuan', ''),
            _buildItem(
              Icons.support_agent, 
              'Pusat Bantuan (Live Chat)', 
              '',
              onTap: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const HelpChatScreen()),
                );
              }
            ),
          ]),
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
          style: const TextStyle(
            color: Colors.grey, 
            fontWeight: FontWeight.bold, 
            letterSpacing: 2
          )
        ),
        const SizedBox(height: 16),
        Card(
          color: warnaTema.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          // Membungkus children dengan fungsi untuk menyisipkan garis pemisah
          child: Column(
            children: _tambahkanGarisPemisah(children),
          ),
        ),
      ],
    );
  }

  // Fungsi pembantu untuk membuat garis (Divider) antar menu agar lebih rapi
  List<Widget> _tambahkanGarisPemisah(List<Widget> children) {
    List<Widget> result = [];
    for (int i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(Divider(height: 1, color: Colors.grey.shade800));
      }
    }
    return result;
  }

  Widget _buildItem(IconData icon, String title, String trailing, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF39FF14)), // Ikon Neon
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(trailing, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap ?? () {}, 
    );
  }
}