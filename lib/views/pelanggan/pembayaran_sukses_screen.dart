import 'package:flutter/material.dart';

class PembayaranSuksesScreen extends StatelessWidget {
  const PembayaranSuksesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: InkWell(
        // Klik di mana saja untuk kembali ke beranda
        onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gambar Ilustrasi (Pastikan asset sudah terdaftar atau gunakan icon sementara)
                Image.asset(
                  'assets/checklist.png', // Ganti dengan path gambar yang sesuai
                  width: 150,
                  height: 150,
                ),
                const SizedBox(height: 40),
                const Text(
                  "Pembayaran berhasil",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3F37C9),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Upload Bukti transfer Berhasil ! Tunggu\nPersetujuan dari admin",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 60),
                const Text(
                  "Klik Dimana Saja Untuk Kembali Ke Beranda",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
