// lib/models/notifikasi_model.dart

class NotifikasiModel {
  final int id;
  final int idPelanggan;
  final String judul;
  final String pesan;
  final String kategori;
  final DateTime createdAt;

  NotifikasiModel({
    required this.id,
    required this.idPelanggan,
    required this.judul,
    required this.pesan,
    required this.kategori,
    required this.createdAt,
  });

  factory NotifikasiModel.fromJson(Map<String, dynamic> json) {
    return NotifikasiModel(
      id: json['id'] ?? 0,
      idPelanggan: json['id_pelanggan'] ?? 0,
      judul: json['judul'] ?? '',
      pesan: json['pesan'] ?? '',
      kategori: json['kategori'] ?? 'info',

      // ✅ Ganti 'created_at' → 'dibuat_pada' sesuai response Laravel
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}
