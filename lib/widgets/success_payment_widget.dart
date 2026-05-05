import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SuccessPaymentWidget extends StatelessWidget {
  final Map<String, dynamic> tagihan;

  const SuccessPaymentWidget({super.key, required this.tagihan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.05),
            spreadRadius: 10,
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        children: [
          // Animasi Berhasil (Centang Hijau)
          Image.asset(
            'assets/checklist.png', // Ganti dengan path gambar yang sesuai
            width: 150,
            height: 150,
          ),

          const SizedBox(height: 10),

          const Text(
            "Pembayaran Berhasil!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            "Pembayaran telah berhasil diverifikasi. Terimakasih atas kepercayaan Anda menggunakan layanan internet kami. Tetap terhubung dan nikmati akses internet lancar tanpa batas!",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(thickness: 1, color: Color(0xFFEEEEEE)),
          ),

          // Bagian Detail sebagai Bukti/Arsip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                "Rincian Transaksi",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),

          const SizedBox(height: 15),

          _buildInfoRow(
            "Bulan Tagihan",
            "${tagihan['bulan']} ${tagihan['tahun']}",
          ),
          _buildInfoRow("Nominal Lunas", "Rp ${tagihan['jumlah']}"),
          _buildInfoRow("Status", "LUNAS", isStatus: true),

          const SizedBox(height: 20),

          // Tombol opsional jika ingin download invoice atau sekadar label
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: const Center(
              child: Text(
                "Simpan halaman ini sebagai bukti pembayaran sah",
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isStatus ? Colors.green : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
