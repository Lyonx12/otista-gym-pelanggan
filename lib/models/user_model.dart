import 'package:cloud_firestore/cloud_firestore.dart'; // Wajib ditambahkan untuk membaca tipe Timestamp

class UserModel {
  final String idUser;
  final String namaLengkap;
  final String noTelepon;
  final bool statusMember;
  final DateTime? tanggalBerakhirMember;

  UserModel({
    required this.idUser,
    required this.namaLengkap,
    required this.noTelepon,
    this.statusMember = false,
    this.tanggalBerakhirMember,
  });

  // Fungsi mengubah data dari Firebase (Map/JSON) menjadi Objek Dart
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      idUser: documentId,
      namaLengkap: map['nama_lengkap'] ?? '',
      noTelepon: map['no_telepon'] ?? '',
      statusMember: map['status_member'] ?? false,
      // Menggunakan .toDate() bawaan Firestore agar lebih aman dan tidak crash
      tanggalBerakhirMember: map['tanggal_berakhir_member'] != null 
          ? (map['tanggal_berakhir_member'] as Timestamp).toDate() 
          : null,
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
    };
  }
}