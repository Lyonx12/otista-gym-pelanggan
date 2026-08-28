class PaketModel {
  final String kodePaket;
  final String namaPaket;
  final String deskripsi;
  final int harga;
  final int masaAktifHari;

  PaketModel({
    required this.kodePaket,
    required this.namaPaket,
    required this.deskripsi,
    required this.harga,
    required this.masaAktifHari,
  });

  // Fungsi mengubah data dari Firebase (Map/JSON) menjadi Objek Dart
  factory PaketModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PaketModel(
      kodePaket: documentId,
      namaPaket: map['nama_paket'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      // Penggunaan toInt() mencegah error jika Firebase mengembalikan tipe double
      harga: map['harga']?.toInt() ?? 0,
      masaAktifHari: map['masa_aktif_hari']?.toInt() ?? 0,
    );
  }

  // Fungsi mengubah Objek Dart menjadi data yang siap dikirim ke Firebase
  Map<String, dynamic> toMap() {
    return {
      'nama_paket': namaPaket,
      'deskripsi': deskripsi,
      'harga': harga,
      'masa_aktif_hari': masaAktifHari,
    };
  }
}