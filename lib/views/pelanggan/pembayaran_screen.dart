import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'upload_bukti_screen.dart'; // Pastikan import ini sesuai dengan lokasi file UploadBuktiScreen kamu
import '../../controllers/auth_controller.dart'; // Pastikan import ini sesuai dengan lokasi AuthController kamu
import 'package:get/get.dart';

class PembayaranScreen extends StatelessWidget {
  PembayaranScreen({super.key});

  final authC = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Jumlah filter: Belum Dibayar, Menunggu, Sudah Dibayar
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          toolbarHeight: 100,
          leading: IconButton(
            padding: const EdgeInsets.only(
              top: 10,
            ), // Geser tombol back sedikit ke bawah
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              "Pembayaran",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(70),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TabBar(
                isScrollable: false,
                indicatorColor: Colors.transparent,
                tabAlignment: TabAlignment.center,
                labelColor: Colors.white,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                labelPadding: EdgeInsets.symmetric(horizontal: 10),
                unselectedLabelColor: Colors.black54,

                // Style Tab agar berbentuk kapsul seperti di desain kamu
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: const Color(
                    0xFF3F37C9,
                  ), // Warna biru tua sesuai gambar
                ),
                tabs: [
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Center(child: Text("Belum Dibayar")),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Center(child: Text("Menunggu Persetujuan")),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Center(child: Text("Sudah Dibayar")),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildListRiwayat("Belum Dibayar"), // List untuk Belum Dibayar
            _buildListRiwayat("Menunggu Admin"), // List untuk Menunggu
            _buildListRiwayat("Lunas"), // List untuk Sudah Dibayar
          ],
        ),
      ),
    );
  }

  // Widget untuk membangun daftar kartu tagihan
  Widget _buildListRiwayat(String statusFilter) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tagihan')
          // 2. WAJIB TAMBAHKAN FILTER UID INI:
          .where('idUser', isEqualTo: authC.auth.currentUser!.uid)
          .where('status', isEqualTo: statusFilter)
          .snapshots(),
      builder: (context, snapshot) {
        // ... handling loading & empty data ...

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              "Tidak ada riwayat untuk $statusFilter",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        // 3. Jika ada data, tampilkan dalam ListView
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var data = doc.data() as Map<String, dynamic>;

            print("DEBUG DARI LIST: Document ID: ${doc.id}");
            print("DEBUG DARI LIST: idUser di Firestore: ${data['idUser']}");

            // Memanggil kartu desain kamu dengan data asli
            return _buildPaymentCard(
              context: context,
              docId: doc.id,
              data: data,
              // Tambahkan ?? "" (artinya: jika null, ganti jadi teks kosong)
              status: data['status'] ?? "Tanpa Status",
              namaPaket: data['paket'] ?? "Paket Tidak Diketahui",
              nominal: (data['jumlah'] ?? 0).toString(),
              bulan: data['bulan'] ?? "Januari",
            );
          },
        );
      },
    );
  }

  // Gunakan kurung kurawal {} agar parameter menjadi 'named parameter'
  Widget _buildPaymentCard({
    required BuildContext context,
    required String status,
    required String docId,
    required Map<String, dynamic> data,
    required String namaPaket,
    required String nominal,
    required String bulan,
  }) {
    // 1. Ambil catatan admin dari data Firestore
    String? catatanAdmin = data['catatan_admin'];

    // 2. Logika warna status
    Color statusColor;
    if (status == "Lunas") {
      statusColor = Colors.blue;
    } else if (status == "Menunggu Admin") {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return InkWell(
      onTap: () {
        // 3. Logika navigasi: Jika ditolak, tampilkan alasan dulu via Dialog
        if (status == "Belum Dibayar" &&
            catatanAdmin != null &&
            catatanAdmin.isNotEmpty) {
          _showRejectionReason(context, catatanAdmin, docId, data);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UploadBuktiScreen(docId: docId, data: data),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  bulan,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              "$namaPaket Mbps",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),

            // 4. Tampilkan Box Peringatan jika ada alasan penolakan
            if (status == "Belum Dibayar" &&
                catatanAdmin != null &&
                catatanAdmin.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red[100]!),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Ditolak: $catatanAdmin",
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      const Text(
                        "Status ",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      Flexible(
                        child: Text(
                          status,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  flex: 3,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        "Total ",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      Flexible(
                        child: Text(
                          "Rp $nominal",
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF3F37C9),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 5. Helper Dialog untuk menampilkan alasan penolakan secara detail
  void _showRejectionReason(
    BuildContext context,
    String reason,
    String docId,
    Map<String, dynamic> data,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          // Hilangkan 'const' di sini karena ada Expanded
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red),
            const SizedBox(width: 10),
            // GUNAKAN EXPANDED DI SINI
            const Expanded(
              child: Text(
                "Pembayaran Ditolak",
                style: TextStyle(
                  fontSize: 18,
                ), // Opsional: sesuaikan ukuran agar pas
              ),
            ),
          ],
        ),
        content: Text(
          "Admin memberikan catatan: \n\n\"$reason\"\n\nSilakan periksa kembali bukti transfer Anda dan lakukan upload ulang.",
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F37C9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UploadBuktiScreen(docId: docId, data: data),
                ),
              );
            },
            child: const Text(
              "Upload Ulang",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
