import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // Pastikan sudah tambah dependency lottie di pubspec.yaml

class PendingPaymentWidget extends StatelessWidget {
  final Map<String, dynamic> tagihan;

  const PendingPaymentWidget({super.key, required this.tagihan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 5,
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animasi Lottie (Gunakan file json animasi menunggu/proses)
          SizedBox(
            height: 150,
            child: Image.asset(
              'assets/icons8-pending-480.png', // Pastikan file gambar ada di folder assets
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Pembayaran Sedang Diverifikasi",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3F37C9),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            "Pembayaran Anda sudah diupload. Mohon tunggu Admin memverifikasi pembayaran Anda.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),

          const Divider(height: 40),

          // Detail Tagihan Tetap Ditampilkan
          _buildDetailRow("Bulan", tagihan['bulan'] ?? "-"),
          _buildDetailRow("Tahun", tagihan['tahun'] ?? "-"),
          _buildDetailRow("Jumlah", "Rp ${tagihan['jumlah']}"),

          const SizedBox(height: 10),

          // Informasi tambahan
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Proses verifikasi biasanya memakan waktu 1x24 jam.",
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
