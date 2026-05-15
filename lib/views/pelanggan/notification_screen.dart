import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/notifikasi_controller.dart';
import '../../models/notifikasi_model.dart';

class NotificationPage extends StatefulWidget {
  NotificationPage({super.key});

  final notificationC = Get.put(NotifikasiController());

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int expandedIndex = -1;

  // Fungsi untuk menentukan label kategori tanggal asli bawaan desainmu
  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final aDate = DateTime(date.year, date.month, date.day);

    if (aDate == today) return "Today";
    if (aDate == yesterday) return "Yesterday";
    return DateFormat('dd MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF0046A8),
      appBar: AppBar(
        toolbarHeight: screenHeight * 0.12,
        title: const Text(
          "Notification",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0046A8),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            // Menggunakan GetBuilder untuk memastikan siklus lifecycle inisialisasi berjalan optimal
            child: GetBuilder<NotifikasiController>(
              init: NotifikasiController(),
              initState: (_) {
                // Memaksa penarikan data terbaru dari API Laravel setiap kali halaman dibuka
                Get.find<NotifikasiController>().fetchNotifikasi();
              },
              builder: (notifikasiC) {
                return Obx(() {
                  // 1. State sewaktu loading memproses data API
                  if (notifikasiC.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF0046A8),
                        ),
                      ),
                    );
                  }

                  // 2. State jika data kosong
                  if (widget.notificationC.daftarNotifikasi.isEmpty) {
                    return const Center(
                      child: Text(
                        "Tidak ada notifikasi untuk Anda.",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    );
                  }

                  // 3. Tampilan Utama List Notifikasi dari Laravel
                  return ListView.builder(
                    itemCount: widget.notificationC.daftarNotifikasi.length,
                    itemBuilder: (context, index) {
                      final NotifikasiModel notif =
                          widget.notificationC.daftarNotifikasi[index];
                      final currentLabel = _getDateLabel(notif.createdAt);

                      // Logika pembagian header tanggal (Today, Yesterday, dll)
                      bool showDateLabel = false;
                      if (index == 0) {
                        showDateLabel = true;
                      } else {
                        final prevNotif =
                            widget.notificationC.daftarNotifikasi[index - 1];
                        if (_getDateLabel(prevNotif.createdAt) !=
                            currentLabel) {
                          showDateLabel = true;
                        }
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showDateLabel) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                currentLabel,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                          _buildNotificationItem(notif, index),
                        ],
                      );
                    },
                  );
                });
              },
            ),
          ),
        ),
      ),
    );
  }

  // Komponen Item Notifikasi Bawaan Desainmu
  Widget _buildNotificationItem(NotifikasiModel notif, int index) {
    bool isExpanded = expandedIndex == index;

    // Logika penentuan icon berdasarkan String kolom 'kategori' dari database Laravel
    IconData iconData = Icons.notifications_none_outlined;
    Color iconColor = Colors.blue;

    if (notif.kategori.toLowerCase() == 'pembayaran') {
      iconData = Icons.account_balance_wallet_outlined;
      iconColor = Colors.green;
    } else if (notif.kategori.toLowerCase() == 'info' ||
        notif.kategori.toLowerCase() == 'upgrade') {
      iconData = Icons.info_outline;
      iconColor = Colors.orange;
    }

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              expandedIndex = isExpanded ? -1 : index;
            });
          },
          child: Container(
            color: Colors.transparent, // Mengamankan area tap agar responsif
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Wadah lingkaran luar pembungkus Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(iconData, color: iconColor, size: 24),
                ),
                const SizedBox(width: 15),
                // Konten teks judul dan deskripsi pesan notifikasi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notif.judul,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notif.pesan,
                        maxLines: isExpanded ? 100 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isExpanded ? "Show Less" : "Read More",
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            DateFormat('HH:mm').format(notif.createdAt),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 30, thickness: 1, color: Colors.black12),
      ],
    );
  }
}
