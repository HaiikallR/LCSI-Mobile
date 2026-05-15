// lib/models/upgrade_model.dart

class UpgradeModel {
  final int id;
  final String paketLama;
  final String paketBaru;
  final int hargaBaru;
  final String status;
  final String? catatan;
  final String? disetujuiPada;
  final String? ditolakPada;
  final String? createdAt;

  UpgradeModel({
    required this.id,
    required this.paketLama,
    required this.paketBaru,
    required this.hargaBaru,
    required this.status,
    this.catatan,
    this.disetujuiPada,
    this.ditolakPada,
    this.createdAt,
  });

  factory UpgradeModel.fromJson(Map<String, dynamic> json) {
    return UpgradeModel(
      id: json['id'] ?? 0,
      paketLama: json['paket_lama'] ?? '',
      paketBaru: json['paket_baru'] ?? '',
      hargaBaru: (json['harga_baru'] ?? 0).toInt(),
      status: json['status'] ?? '',
      catatan: json['catatan'],
      disetujuiPada: json['disetujui_pada'],
      ditolakPada: json['ditolak_pada'],
      createdAt: json['created_at'],
    );
  }
}
