// lib/models/pelanggan_model.dart

class PelangganModel {
  final int id;
  final String nama;
  final String email;
  final String noHp;
  final String alamat;
  final String paketLangganan;
  final String status;

  PelangganModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.alamat,
    required this.paketLangganan,
    required this.status,
  });

  // 🟢 TAMBAHKAN METODE COPYWITH INI
  PelangganModel copyWith({
    int? id,
    String? nama,
    String? email,
    String? noHp,
    String? alamat,
    String? paketLangganan,
    String? status,
  }) {
    return PelangganModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      paketLangganan: paketLangganan ?? this.paketLangganan,
      status: status ?? this.status,
    );
  }

  factory PelangganModel.fromJson(Map<String, dynamic> json) {
    return PelangganModel(
      id: json['id'],
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      noHp: json['no_hp'] ?? '',
      alamat: json['alamat'] ?? '',
      paketLangganan: json['paket_langganan'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
