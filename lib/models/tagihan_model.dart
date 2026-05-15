// lib/models/tagihan_model.dart

class TagihanModel {
  final int id;
  final String bulan;
  final String tahun;
  final int jumlah;
  final String status;
  final String? catatan; // ← untuk alasan penolakan
  final String? tanggalBayar;

  TagihanModel({
    required this.id,
    required this.bulan,
    required this.tahun,
    required this.jumlah,
    required this.status,
    this.catatan,
    this.tanggalBayar,
  });

  factory TagihanModel.fromJson(Map<String, dynamic> json) {
    return TagihanModel(
      id: json['id'] ?? 0,
      bulan: json['bulan'] ?? '',
      tahun: json['tahun'] ?? '',
      jumlah: (json['jumlah'] ?? 0).toInt(),
      status: json['status'] ?? '',
      catatan: json['catatan'],
      tanggalBayar: json['tanggal_bayar'],
    );
  }
}
