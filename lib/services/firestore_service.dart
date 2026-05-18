import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// Pastikan import model ini sesuai dengan struktur folder kamu
import '../models/user_model.dart';
import '../models/paket_model.dart';

/// Kelas ini bertugas sebagai "Kurir" yang mengambil dan mengirim
/// data antara aplikasi UI dan Firestore Database.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =======================================================================
  // 1. FUNGSI PROFIL: MENGAMBIL DATA USER (REAL-TIME)
  // =======================================================================
  // Menggunakan Stream agar jika status member diubah dari dashboard Admin,
  // tampilan di aplikasi pelanggan akan otomatis berubah seketika.
  Stream<UserModel?> streamProfilUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return UserModel.fromMap(snapshot.data() as Map<String, dynamic>, snapshot.id);
      }
      return null; // Jika data tidak ditemukan
    });
  }

  // =======================================================================
  // 2. FUNGSI KATALOG: MENGAMBIL DAFTAR PAKET GYM
  // =======================================================================
  // Menggunakan Future karena data katalog jarang berubah setiap detik,
  // cukup diambil sekali saat halaman Katalog dibuka untuk menghemat kuota.
  Future<List<PaketModel>> ambilDaftarPaket() async {
    try {
      QuerySnapshot snapshot = await _db.collection('paket').get();
      return snapshot.docs.map((doc) {
        return PaketModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      debugPrint("Sistem: Gagal mengambil data paket. Error: $e");
      return []; // Kembalikan list kosong jika terjadi error/offline
    }
  }

  // =======================================================================
  // 3. FUNGSI TRANSAKSI: BOOKING KELAS / PAKET
  // =======================================================================
  Future<bool> bookingPaket(String uid, String idPaket, String namaPaket) async {
    try {
      // Menyimpan riwayat transaksi ke dalam sub-koleksi user tersebut
      await _db.collection('users').doc(uid).collection('riwayat_transaksi').add({
        'id_paket': idPaket,
        'nama_paket': namaPaket,
        'tanggal_booking': FieldValue.serverTimestamp(),
        'status': 'Menunggu Pembayaran', // Status default
      });
      return true;
    } catch (e) {
      debugPrint("Sistem: Gagal melakukan booking. Error: $e");
      return false;
    }
  }
}