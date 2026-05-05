import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UpgradePaketScreen extends StatelessWidget {
  const UpgradePaketScreen({super.key});

  // FUNGSI UNTUK MENGIRIM PERMINTAAN KE ADMIN (FIRESTORE)
  Future<void> kirimPermintaanUpgrade(
    BuildContext context,
    String uid,
    String namaUser,
    String paketLama,
    String paketBaru,
    String hargaBaru,
  ) async {
    try {
      // Menampilkan Loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await FirebaseFirestore.instance.collection('permintaan_upgrade').add({
        'idUser': uid,
        'namaUser': namaUser,
        'paketLama': paketLama,
        'paketBaru': paketBaru,
        'hargaBaru': hargaBaru,
        'status': 'pending', // Status awal pengajuan
        'timestamp': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context); // Tutup Loading
      Navigator.pop(context); // Tutup BottomSheet

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Berhasil mengirim pengajuan. Menunggu persetujuan admin.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal mengirim pengajuan: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .snapshots(),
        builder: (context, userSnapshot) {
          String paketDariFirestore = "";
          String namaUser = "";

          if (userSnapshot.hasData && userSnapshot.data!.exists) {
            var userData = userSnapshot.data!.data() as Map<String, dynamic>;
            paketDariFirestore = (userData['paket'] ?? "").toString();
            namaUser = (userData['nama'] ?? "Pelanggan").toString();
          }

          // Cek apakah ada permintaan yang berstatus 'pending' untuk user ini
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('permintaan_upgrade')
                .where('idUser', isEqualTo: uid)
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, reqSnapshot) {
              bool isRequestPending =
                  reqSnapshot.hasData && reqSnapshot.data!.docs.isNotEmpty;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGradientHeader(context),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isRequestPending)
                            Container(
                              margin: const EdgeInsets.only(bottom: 15),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.orange),
                              ),
                              child: const Text(
                                "Pengajuan upgrade Anda sedang diproses oleh admin.",
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          const Text(
                            "Pilih Paket Data",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 15),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                            childAspectRatio: 0.65,
                            children: [
                              _buildSmallPack(
                                context,
                                uid!,
                                namaUser,
                                paketDariFirestore,
                                "Paket Rumahan 1",
                                "40",
                                "1-5 Device Rumahan",
                                "150.000",
                                isPopular: true,
                                isCurrentPlan: paketDariFirestore == "40",
                                isRequestPending: isRequestPending,
                              ),
                              _buildSmallPack(
                                context,
                                uid,
                                namaUser,
                                paketDariFirestore,
                                "Paket Rumahan 2",
                                "60",
                                "5-10 Device Rumahan",
                                "250.000",
                                isCurrentPlan: paketDariFirestore == "60",
                                isRequestPending: isRequestPending,
                              ),
                              _buildSmallPack(
                                context,
                                uid,
                                namaUser,
                                paketDariFirestore,
                                "Paket Rumahan 3",
                                "100",
                                "10-20 Device Rumahan",
                                "500.000",
                                isCurrentPlan: paketDariFirestore == "100",
                                isRequestPending: isRequestPending,
                              ),
                              _buildSmallPack(
                                context,
                                uid,
                                namaUser,
                                paketDariFirestore,
                                "Paket Corporate",
                                "100",
                                "Kantor dan Bisnis",
                                "600.000",
                                isCurrentPlan:
                                    paketDariFirestore == "Corporate",
                                isRequestPending: isRequestPending,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSmallPack(
    BuildContext context,
    String uid,
    String namaUser,
    String paketLama,
    String name,
    String speed, // Isinya murni angka, misal "40"
    String desc,
    String price, {
    bool isPopular = false,
    bool isCurrentPlan = false,
    bool isRequestPending = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi, color: Colors.blue, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              const SizedBox(height: 4),
              // MODIFIKASI DISINI: Tambahkan "Mbps" secara manual di tampilan
              Text(
                "$speed Mbps",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2575FC),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  desc,
                  style: const TextStyle(color: Colors.black54, fontSize: 10),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    "Rp $price",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (isCurrentPlan || isRequestPending)
                          ? null
                          : () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(25),
                                  ),
                                ),
                                builder: (context) {
                                  return SafeArea(
                                    child: Padding(
                                      padding: const EdgeInsets.all(25),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "Konfirmasi Peningkatan Paket",
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          _buildDetailRow(
                                            "Paket Dipilih",
                                            name,
                                          ),
                                          // MODIFIKASI DISINI: Tambahkan "Mbps" di Modal
                                          _buildDetailRow(
                                            "Kecepatan",
                                            "$speed Mbps",
                                          ),
                                          _buildDetailRow(
                                            "Biaya Bulanan",
                                            "Rp $price",
                                          ),
                                          const Divider(height: 30),
                                          const Text(
                                            "Pengajuan ini akan ditinjau oleh Admin. Paket akan otomatis berubah setelah disetujui.",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 25),
                                          SizedBox(
                                            width: double.infinity,
                                            height: 55,
                                            child: ElevatedButton(
                                              onPressed: () =>
                                                  kirimPermintaanUpgrade(
                                                    context,
                                                    uid,
                                                    namaUser,
                                                    paketLama,
                                                    speed, // Tetap kirim angka murni "40" ke database
                                                    price,
                                                  ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFF2575FC,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                ),
                                              ),
                                              child: const Text(
                                                "Kirim Pengajuan",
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
                                  );
                                },
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2575FC),
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                      child: Text(
                        isCurrentPlan
                            ? "Paket Aktif"
                            : (isRequestPending ? "Pending" : "Pilih"),
                        style: TextStyle(
                          fontSize: 12,
                          color: (isCurrentPlan || isRequestPending)
                              ? Colors.grey[600]
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isPopular)
            Positioned(
              right: -5,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text(
                  "PROMO",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Header dan DetailRow tetap sama seperti design Anda
  Widget _buildGradientHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 50, 20, 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 15, top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tingkatkan Paketmu",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Dapatkan koneksi lebih cepat untuk aktivitasmu",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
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
