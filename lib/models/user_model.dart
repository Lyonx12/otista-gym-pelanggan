import 'package:cloud_firestore/cloud_firestore.dart'; // Wajib ditambahkan untuk membaca tipe Timestamp

class UserModel {
  final String kodePelanggan;
  final String namaLengkap;
  final String noTelepon;
  final bool statusMember;
  final DateTime? tanggalBerakhirMember;
  final int sisaKuotaPertemuan;
  final String? fotoProfil;
  final String? paketAktif;
  final String? paketMenungguAktivasi;
  final String? namaPaketMenunggu;
  final String? kodeTransaksiMenunggu;

  UserModel({
    required this.kodePelanggan,
    required this.namaLengkap,
    required this.noTelepon,
    this.statusMember = false,
    this.tanggalBerakhirMember,
    this.sisaKuotaPertemuan = 0,
    this.fotoProfil,
    this.paketAktif,
    this.paketMenungguAktivasi,
    this.namaPaketMenunggu,
    this.kodeTransaksiMenunggu,
  });

  // Fungsi mengubah data dari Firebase (Map/JSON) menjadi Objek Dart
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    // Penanganan agar tidak crash kalau tipe statusMember jadi string (misalnya 'dibekukan')
    bool isActive = false;
    if (map['status_member'] is bool) {
      isActive = map['status_member'];
    } else if (map['status_member'] is String) {
      isActive = map['status_member'] == 'true' || map['status_member'] == 'aktif';
    }

    return UserModel(
      kodePelanggan: documentId,
      namaLengkap: map['nama_lengkap'] ?? '',
      noTelepon: map['no_telepon'] ?? '',
      statusMember: isActive,
      // Menggunakan .toDate() bawaan Firestore agar lebih aman dan tidak crash
      tanggalBerakhirMember: map['tanggal_berakhir_member'] != null 
          ? (map['tanggal_berakhir_member'] as Timestamp).toDate() 
          : null,
      sisaKuotaPertemuan: map['sisa_kuota_pertemuan']?.toInt() ?? 0,
      fotoProfil: map['foto_profil'],
      paketAktif: map['paket_aktif'],
      paketMenungguAktivasi: map['paket_menunggu_aktivasi'],
      namaPaketMenunggu: map['nama_paket_menunggu'],
      kodeTransaksiMenunggu: map['kode_transaksi_menunggu'],
    );
  }

  // Fungsi mengubah Objek Dart menjadi data yang siap dikirim ke Firebase
  Map<String, dynamic> toMap() {
    return {
      'nama_lengkap': namaLengkap,
      'no_telepon': noTelepon,
      'status_member': statusMember,
      // Mengubah kembali DateTime Flutter menjadi Timestamp Firebase saat disimpan
      'tanggal_berakhir_member': tanggalBerakhirMember != null
          ? Timestamp.fromDate(tanggalBerakhirMember!)
          : null,
      'sisa_kuota_pertemuan': sisaKuotaPertemuan,
      'foto_profil': fotoProfil,
      'paket_aktif': paketAktif,
      'paket_menunggu_aktivasi': paketMenungguAktivasi,
      'nama_paket_menunggu': namaPaketMenunggu,
      'kode_transaksi_menunggu': kodeTransaksiMenunggu,
    };
  }
}