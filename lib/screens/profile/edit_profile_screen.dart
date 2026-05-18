import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _teleponController;
  
  bool _sedangMemuat = false; // Indikator loading saat menyimpan
  bool _sedangMengambilData = true; // Indikator loading saat membuka layar

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _teleponController = TextEditingController();
    _tarikDataProfil(); // Mengambil data asli dari Firebase saat layar dibuka
  }

  // Fungsi mengambil data profil dari Firestore
  Future<void> _tarikDataProfil() async {
    final userAuth = FirebaseAuth.instance.currentUser;
    if (userAuth != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userAuth.uid)
            .get();

        if (doc.exists) {
          setState(() {
            _namaController.text = doc['nama_lengkap'] ?? '';
            _teleponController.text = doc['no_telepon'] ?? '';
            _sedangMengambilData = false;
          });
        }
      } catch (e) {
        debugPrint("Gagal mengambil data: $e");
        setState(() {
          _sedangMengambilData = false;
        });
      }
    }
  }

  // Fungsi menyimpan perubahan ke Firestore
  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemuat = true;
    });

    final userAuth = FirebaseAuth.instance.currentUser;
    if (userAuth != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userAuth.uid)
            .update({
          'nama_lengkap': _namaController.text.trim(),
          'no_telepon': _teleponController.text.trim(),
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profil berhasil diperbarui!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context); // Kembali ke halaman profil
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal memperbarui profil. Periksa koneksi internet.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _sedangMemuat = false;
          });
        }
      }
    }
  }

  // FUNGSI PEMBANTU: Desain input seragam Otista Gym
  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: const Color(0xFF39FF14)),
      filled: true,
      fillColor: Colors.grey[900],
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF39FF14), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Tema gelap Otista Gym
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14),
        foregroundColor: Colors.black,
        elevation: 2,
        title: const Text('Ubah Profil', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          _sedangMemuat
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.black,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.check, size: 28),
                  onPressed: _simpanProfil,
                )
        ],
      ),
      body: _sedangMengambilData
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Bagian Foto Profil
                    Stack(
                      children: [
                        const CircleAvatar(
                          radius: 60,
                          backgroundColor: Color(0xFF39FF14),
                          child: CircleAvatar(
                            radius: 56,
                            backgroundColor: Colors.black,
                            child: Icon(Icons.person, size: 60, color: Color(0xFF39FF14)),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF39FF14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 20, color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    // Input Nama
                    TextFormField(
                      controller: _namaController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle('Nama Lengkap', Icons.badge),
                      validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 20),

                    // Input Telepon
                    TextFormField(
                      controller: _teleponController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle('Nomor Telepon', Icons.phone),
                      validator: (value) => value!.length < 10 ? 'Nomor tidak valid' : null,
                    ),
                    const SizedBox(height: 40),
                    
                    const Text(
                      'Data ini akan digunakan untuk keperluan verifikasi keanggotaan Anda di resepsionis.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}