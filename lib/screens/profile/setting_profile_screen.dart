import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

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
  bool _sedangUnggahFoto = false; // Indikator loading saat upload foto
  String? _fotoProfilUrl;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _teleponController = TextEditingController();
    _tarikDataProfil(); // Mengambil data asli dari Firebase saat layar dibuka
  }

  // Fungsi memilih dan mengunggah foto profil
  Future<void> _pilihDanUnggahFoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50, maxWidth: 400, maxHeight: 400);

    if (image == null) return;

    setState(() {
      _sedangUnggahFoto = true;
    });

    final userAuth = FirebaseAuth.instance.currentUser;
    if (userAuth != null) {
      try {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        final base64Image = "data:image/jpeg;base64,$base64String";

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userAuth.uid)
            .update({'foto_profil': base64Image});

        setState(() {
          _fotoProfilUrl = base64Image;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengunggah foto: $e'), 
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _sedangUnggahFoto = false;
          });
        }
      }
    }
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
          final data = doc.data() as Map<String, dynamic>;
          setState(() {
            _namaController.text = doc['nama_lengkap'] ?? '';
            _teleponController.text = doc['no_telepon'] ?? '';
            _fotoProfilUrl = data.containsKey('foto_profil') ? doc['foto_profil'] : null;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 14),
      floatingLabelStyle: TextStyle(color: Theme.of(context).colorScheme.primaryContainer),
      prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.primaryContainer),
      filled: true,
      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primaryContainer, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final warnaHijau = Theme.of(context).colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        iconTheme: Theme.of(context).appBarTheme.iconTheme,
        title: Text('UBAH PROFIL', 
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300,
            height: 1.0,
          ),
        ),
        actions: [
          _sedangMemuat
              ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: warnaHijau,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  icon: Icon(
                    Icons.check, 
                    size: 28, 
                    color: warnaHijau,
                    shadows: [Shadow(color: warnaHijau, blurRadius: isDark ? 10 : 4)],
                  ),
                  onPressed: _simpanProfil,
                )
        ],
      ),
      body: _sedangMengambilData
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primaryContainer))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Bagian Foto Profil
                    Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
                            border: Border.all(color: warnaHijau, width: 2),
                            boxShadow: isDark ? [
                              BoxShadow(
                                color: warnaHijau.withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ] : [
                              BoxShadow(
                                color: warnaHijau.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            image: _fotoProfilUrl != null
                                ? DecorationImage(
                                    image: _fotoProfilUrl!.startsWith('data:image')
                                        ? MemoryImage(base64Decode(_fotoProfilUrl!.split(',').last)) as ImageProvider
                                        : NetworkImage(_fotoProfilUrl!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _fotoProfilUrl == null
                              ? Center(
                                  child: Icon(Icons.person, size: 60, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _sedangUnggahFoto ? null : _pilihDanUnggahFoto,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: warnaHijau,
                                shape: BoxShape.circle,
                                border: Border.all(color: bgColor, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _sedangUnggahFoto
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                                    )
                                  : const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    // Input Nama
                    TextFormField(
                      controller: _namaController,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                      decoration: _inputStyle('Nama Lengkap', Icons.badge),
                      validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 20),

                    // Input Telepon
                    TextFormField(
                      controller: _teleponController,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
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




