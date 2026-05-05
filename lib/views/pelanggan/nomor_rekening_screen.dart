import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NomorRekeningScreen extends StatelessWidget {
  final String namaPaket;
  final String harga;

  const NomorRekeningScreen({
    super.key,
    required this.namaPaket,
    required this.harga,
  });

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Konfirmasi & Pembayaran",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. RINCIAN TAGIHAN
            Text("Total Tagihan", style: TextStyle(color: Colors.grey[600])),
            Text(
              "Rp $harga",
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),

            // 2. DAFTAR REKENING (Scrollable)
            const Text(
              "Transfer Ke Rekening Berikut:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            // Ganti height ke 180 agar muat 2 kartu rekening dengan pas
            SizedBox(
              height: 180,
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  _buildBankCard(
                    context,
                    "Bank BCA",
                    "1234567890",
                    "A/N PT INTERNET CEPAT",
                  ),
                  _buildBankCard(
                    context,
                    "Bank Mandiri",
                    "0987654321",
                    "A/N PT INTERNET CEPAT",
                  ),
                  _buildBankCard(
                    context,
                    "Bank BNI",
                    "1122334455",
                    "A/N PT INTERNET CEPAT",
                  ),
                  _buildBankCard(
                    context,
                    "Bank BRI",
                    "5544332211",
                    "A/N PT INTERNET CEPAT",
                  ),
                ], // Tutup kurung siku ListView
              ),
            ),
            SizedBox(height: 10),
            Text(
              "Scroll untuk melihat bank lainnya",
              style: TextStyle(color: Colors.grey[600]),
            ),

            const SizedBox(height: 10),

            // 3. BAGIAN UPLOAD
            const Text(
              "Upload Bukti Pembayaran",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                // Logika image_picker nanti di sini
              },
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    style: BorderStyle.solid,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 40,
                      color: Colors.blue,
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Klik untuk upload foto bukti bayar",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 4. TOMBOL KIRIM
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Bukti berhasil dikirim! Mohon tunggu verifikasi.",
                      ),
                    ),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "KIRIM BUKTI",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ); // Tutup Scaffold
  }

  Widget _buildBankCard(
    BuildContext context,
    String bank,
    String norek,
    String nama,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bank, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                norek,
                style: const TextStyle(fontSize: 16, color: Colors.blue),
              ),
              Text(
                nama,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 20, color: Colors.grey),
            onPressed: () async {
              // 1. FUNGSI COPY ASLI: Menyimpan teks ke clipboard sistem HP
              await Clipboard.setData(ClipboardData(text: norek));

              // 2. MEMBERI TAHU USER: Munculkan pesan snackbar
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).hideCurrentSnackBar(); // Tutup snackbar sebelumnya jika ada
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Nomor rekening $norek berhasil disalin!"),
                    backgroundColor: Colors.blue,
                    duration: const Duration(seconds: 2),
                  ),
                );
              } /* Logika Copy No Rekening */
            },
          ),
        ],
      ),
    );
  }
}
