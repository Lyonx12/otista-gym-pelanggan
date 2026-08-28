import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ComplaintFormScreen extends StatefulWidget {
  const ComplaintFormScreen({super.key});

  @override
  State<ComplaintFormScreen> createState() => _ComplaintFormScreenState();
}

class _ComplaintFormScreenState extends State<ComplaintFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _deskripsiController = TextEditingController();
  String _kategoriPilihan = 'Alat Gym';
  bool _sedangMemuat = false;

  void _kirimLaporan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemuat = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      
      // Ambil nama user atau gunakan default
      String namaPelapor = user?.email ?? 'Pelanggan Otista';

      // Simpan ke collection 'pengaduan' yang dibaca oleh Owner
      await FirebaseFirestore.instance.collection('pengaduan').add({
        'kategori': _kategoriPilihan,
        'deskripsi': _deskripsiController.text.trim(),
        'pelapor': namaPelapor,
        'status': 'Menunggu', // Sesuai dengan filter di aplikasi manajemen
        'tanggal': FieldValue.serverTimestamp(),
        'foto_url': '', // Dikosongkan sementara
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan berhasil dikirim ke pihak manajemen!'),
          ),
        );
        Navigator.pop(context); // Kembali ke halaman sebelumnya
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim laporan: $e'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('FORM PENGADUAN / KERUSAKAN', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.report_problem_outlined, size: 60, color: Theme.of(context).colorScheme.primaryContainer),
              const SizedBox(height: 16),
              Text(
                'Ada Alat Rusak atau Kendala?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sampaikan laporan Anda agar segera ditangani oleh tim operasional Otista Gym.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 32),

              // Pilihan Kategori
              DropdownButtonFormField<String>(
                initialValue: _kategoriPilihan,
                dropdownColor: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surfaceContainer : Colors.grey[100],
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'Kategori Kendala',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surfaceContainer : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primaryContainer, width: 2),
                  ),
                ),
                items: ['Alat Gym', 'Fasilitas / Ruangan', 'Lain-lain'].map((String val) {
                  return DropdownMenuItem(value: val, child: Text(val));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _kategoriPilihan = val);
                },
              ),
              const SizedBox(height: 20),

              // Input Deskripsi Kendala
              TextFormField(
                controller: _deskripsiController,
                maxLines: 4,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'Deskripsi Kendala Secara Detail',
                  labelStyle: const TextStyle(color: Colors.grey),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surfaceContainer : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primaryContainer, width: 2),
                  ),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 32),

              // Tombol Kirim
              ElevatedButton(
                onPressed: _sedangMemuat ? null : _kirimLaporan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,

                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _sedangMemuat
                    ? SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, strokeWidth: 2),
                      )
                    : const Text(
                        'KIRIM LAPORAN',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



