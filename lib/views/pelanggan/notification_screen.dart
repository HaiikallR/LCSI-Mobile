import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int expandedIndex = -1;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi untuk menentukan label kategori tanggal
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
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Color(0xFFF1FAF3),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          // Ambil data dari koleksi 'notifications' urut berdasarkan tanggal terbaru
          stream: _firestore
              .collection('notifications')
              .orderBy('tanggalSent', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return const Center(child: Text("Error loading data"));
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text("No notifications yet"));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(25),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                var data = docs[index].data() as Map<String, dynamic>;
                DateTime timestamp = (data['tanggalSent'] as Timestamp)
                    .toDate();

                // Logika Grouping Header (Today/Yesterday)
                bool showHeader = false;
                String currentLabel = _getDateLabel(timestamp);

                if (index == 0) {
                  showHeader = true;
                } else {
                  var prevData = docs[index - 1].data() as Map<String, dynamic>;
                  DateTime prevTimestamp =
                      (prevData['tanggalSent'] as Timestamp).toDate();
                  if (_getDateLabel(prevTimestamp) != currentLabel) {
                    showHeader = true;
                  }
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader) _buildSectionHeader(currentLabel),
                    _buildExpandableNotif(
                      index,
                      _getIconForCategory(data['kategori']),
                      _getColorForCategory(data['kategori']),
                      data['judul'] ?? "No Title",
                      data['isiPesan'] ?? "",
                      timestamp,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Fungsi dinamis untuk Icon berdasarkan kategori dari database
  IconData _getIconForCategory(String? kategori) {
    switch (kategori) {
      case 'Gangguan':
        return Icons.warning_amber_rounded;
      case 'Promo':
        return Icons.local_offer_rounded;
      default:
        return Icons.notifications;
    }
  }

  // Fungsi dinamis untuk Warna berdasarkan kategori
  Color _getColorForCategory(String? kategori) {
    switch (kategori) {
      case 'Gangguan':
        return Colors.orange[800]!;
      case 'Promo':
        return Colors.green[800]!;
      default:
        return Colors.blue[800]!;
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildExpandableNotif(
    int index,
    IconData icon,
    Color iconBg,
    String title,
    String content,
    DateTime time,
  ) {
    bool isExpanded = expandedIndex == index;

    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => expandedIndex = isExpanded ? -1 : index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            color: Colors.transparent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        content,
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
                            DateFormat('HH:mm').format(time),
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
