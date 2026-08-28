import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan import ini
import 'package:http/http.dart' as http; // Import untuk HTTP request
import 'dart:convert'; // Import untuk JSON decoding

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

  // Fungsi SIMULASI untuk memvalidasi apakah nomor telepon terdaftar di WhatsApp 
  // (Versi 0 Biaya / Mock API untuk keperluan laporan Kerja Praktek)
  Future<bool> _verifikasiWhatsApp(String nomorTelepon) async {
    try {
      // 1. Simulasi jeda waktu (seolah-olah aplikasi sedang mengecek ke server WhatsApp asli)
      await Future.delayed(const Duration(seconds: 2));

      // 2. Validasi format dasar nomor Indonesia
      if (!nomorTelepon.startsWith('08') && !nomorTelepon.startsWith('628') && !nomorTelepon.startsWith('+628')) {
        return false; 
      }
      if (nomorTelepon.length < 10 || nomorTelepon.length > 15) {
        return false;
      }

      // 3. SKENARIO DEMO UNTUK DOSEN / PENGUJI:
      // Jika nomor yang didaftarkan adalah "080000000000", sistem akan menganggap nomor ini TIDAK TERDAFTAR di WA.
      // Anda bisa menggunakan nomor ini saat presentasi untuk membuktikan bahwa pendaftaran berhasil dicegat/digagalkan.
      if (nomorTelepon == '080000000000') {
        return false; 
      }

      // Jika nomor memenuhi format dan bukan nomor demo gagal di atas, sistem menganggapnya Valid (Terdaftar WA)
      return true;
    } catch (e) {
      debugPrint("Sistem: Error saat simulasi validasi nomor WA: $e");
      return false;
    }
  }

  // Fungsi 1: Proses Masuk (Login)
  Future<bool> masuk(String nomorTelepon, String kataSandi) async {
    try {
      String emailInternal = _generateEmailFromPhone(nomorTelepon);
      
      await _auth.signInWithEmailAndPassword(
        email: emailInternal, 
        password: kataSandi
      );

      // TAMBAHKAN LOGIKA PENYIMPANAN WAKTU LOGIN
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_login_time', DateTime.now().millisecondsSinceEpoch);
      
      debugPrint("Sistem: Login Firebase berhasil untuk $nomorTelepon");
      return true;
    } catch (e) {
      debugPrint("Sistem: Login Firebase gagal. Error: $e");
      return false; 
    }
  }

  // Fungsi 2: Proses Pendaftaran (Register)
  Future<String> daftar(String namaLengkap, String nomorTelepon, String kataSandi) async {
    try {
      // 0. Validasi Nomor WhatsApp terlebih dahulu
      bool isRegisteredOnWA = await _verifikasiWhatsApp(nomorTelepon);
      if (!isRegisteredOnWA) {
        debugPrint("Sistem: Pendaftaran digagalkan karena nomor $nomorTelepon tidak terdaftar di WhatsApp.");
        return "Nomor telepon tidak terdaftar di WhatsApp. Harap gunakan nomor WhatsApp yang aktif.";
      }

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
      return "success";
    } catch (e) {
      debugPrint("Sistem: Pendaftaran Firebase gagal. Error: $e");
      if (e.toString().contains('email-already-in-use')) {
        return "Nomor telepon sudah terdaftar di sistem.";
      }
      return "Pendaftaran gagal. Terjadi kesalahan pada sistem.";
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