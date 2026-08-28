import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class AccountFrozenScreen extends StatefulWidget {
  final String userId;
  final String namaLengkap;

  const AccountFrozenScreen({super.key, required this.userId, required this.namaLengkap});

  @override
  State<AccountFrozenScreen> createState() => _AccountFrozenScreenState();
}

class _AccountFrozenScreenState extends State<AccountFrozenScreen> {
  bool _sedangMemproses = false;

  void _pulihkanAkun() async {
    setState(() => _sedangMemproses = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.userId).update({
        'status_member': 'tidak aktif', // Kembalikan ke status dasar
        'tanggal_dibekukan': FieldValue.delete(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun berhasil dipulihkan! Silakan login kembali.'), backgroundColor: Colors.green));
        await FirebaseAuth.instance.signOut();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memulihkan akun: $e'), backgroundColor: Colors.red));
      }
      setState(() => _sedangMemproses = false);
    }
  }

  void _keluar() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.ac_unit, size: 100, color: Colors.blueAccent),
              const SizedBox(height: 24),
              Text(
                'Akun Anda Dibekukan',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: warnaTema.onSurface),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Halo ${widget.namaLengkap}, akun Anda saat ini sedang dalam status dibekukan dan menunggu proses penghapusan permanen. Apakah Anda ingin membatalkan proses penghapusan dan memulihkan akun Anda?',
                style: TextStyle(fontSize: 14, color: Theme.of(context).brightness == Brightness.dark ? Colors.grey : Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (_sedangMemproses)
                Center(child: CircularProgressIndicator(color: warnaTema.primary))
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _pulihkanAkun,
                    child: const Text('Ya, Kembalikan Akun Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _keluar,
                    child: const Text('Tidak, Keluar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
