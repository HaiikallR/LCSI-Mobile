// lib/models/dashboard_model.dart

import 'pelanggan_model.dart';
import 'tagihan_model.dart';

class DashboardModel {
  final PelangganModel pelanggan;
  final int totalBelumBayar;
  final int totalMenungguVerifikasi;
  final int jumlahTagihanAktif;
  final List<TagihanModel> tagihanTerbaru;
  final int id;
  final String nama;
  final String email;
  final String noHp;
  final String alamat;
  final String paketLangganan;
  final String status;

  DashboardModel({
    required this.pelanggan,
    required this.totalBelumBayar,
    required this.totalMenungguVerifikasi,
    required this.jumlahTagihanAktif,
    required this.tagihanTerbaru,
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.alamat,
    required this.paketLangganan,
    required this.status,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final tagihan = json['tagihan'] as Map<String, dynamic>;
    final terbaru = tagihan['terbaru'] as List? ?? [];

    return DashboardModel(
      id: json['id'],
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      noHp: json['no_hp'] ?? '',
      alamat: json['alamat'] ?? '',
      paketLangganan: json['paket_langganan'] ?? '',
      status: json['status'] ?? '',

      pelanggan: PelangganModel.fromJson(
        json['pelanggan'] as Map<String, dynamic>,
      ),
      // ✅ toInt() untuk handle double dari JSON
      totalBelumBayar: (tagihan['total_belum_bayar'] ?? 0).toInt(),
      totalMenungguVerifikasi: (tagihan['total_menunggu_verifikasi'] ?? 0)
          .toInt(),
      jumlahTagihanAktif: (tagihan['jumlah_tagihan_aktif'] ?? 0).toInt(),
      tagihanTerbaru: terbaru
          .map((t) => TagihanModel.fromJson(t as Map<String, dynamic>))
          .toList(),
    );
  }
}
