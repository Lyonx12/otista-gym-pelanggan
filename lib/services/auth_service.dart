import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Kelas ini bertugas sebagai jembatan antara Antarmuka (UI) dan Database Firebase.
class AuthService {
  // Instansiasi kunci akses ke Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Trik: Mengubah nomor telepon jadi format email internal Otista Gym
  // Agar kita bisa pakai fitur Email Auth Firebase yang 100% gratis
  String _generateEmailFromPhone(String phone) {
    // Menghilangkan spasi jika ada
    String cleanPhone = phone.replaceAll(' ', '');
    return "$cleanPhone@otistagym.com";
  }

  // Fungsi 1: Proses Masuk (Login)
  Future<bool> masuk(String nomorTelepon, String kataSandi) async {
    try {
      String emailInternal = _generateEmailFromPhone(nomorTelepon);
      
      // Menembak ke server Firebase untuk login
      await _auth.signInWithEmailAndPassword(
        email: emailInternal, 
        password: kataSandi
      );
      
      debugPrint("Sistem: Login Firebase berhasil untuk $nomorTelepon");
      return true;
    } catch (e) {
      debugPrint("Sistem: Login Firebase gagal. Error: $e");
      return false; // Gagal masuk (Sandi salah / Belum terdaftar)
    }
  }

  // Fungsi 2: Proses Pendaftaran (Register)
  Future<bool> daftar(String namaLengkap, String nomorTelepon, String kataSandi) async {
    try {
      String emailInternal = _generateEmailFromPhone(nomorTelepon);
      
      // 1. Buat akun di Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailInternal, 
        password: kataSandi
      );

      // 2. Simpan data lengkap profil ke Firestore (Database)
      if (userCredential.user != null) {
        await _db.collection('users').doc(userCredential.user!.uid).set({
          'nama_lengkap': namaLengkap,
          'no_telepon': nomorTelepon,
          'status_member': false, // Default: Member baru belum aktif/bayar
          'tanggal_berakhir_member': null,
          'created_at': FieldValue.serverTimestamp(), // Catat waktu daftar
        });
      }

      debugPrint("Sistem: Akun $namaLengkap berhasil dibuat di Firebase.");
      return true;
    } catch (e) {
      debugPrint("Sistem: Pendaftaran Firebase gagal. Error: $e");
      return false;
    }
  }

  // Fungsi 3: Proses Keluar (Logout)
  Future<void> keluar() async {
    await _auth.signOut();
    debugPrint("Sistem: Pengguna berhasil keluar dari Firebase.");
  }

  // Fungsi 4: Reset Kata Sandi
  Future<bool> resetKataSandi(String dataKontak) async {
    // Karena kita pakai email internal, fitur reset asli Firebase tidak bisa dipakai langsung
    // Untuk keperluan laporan proyek, kita buat logikanya mengembalikan 'true' sementara
    debugPrint("Sistem: Simulasi pengiriman instruksi sandi ke $dataKontak.");
    return true; 
  }
}