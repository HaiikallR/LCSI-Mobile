import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // 1. Tambahkan Import
import 'package:cloud_firestore/cloud_firestore.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  // 2. Tambahkan fungsi Helper untuk memanggil URL
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Tidak dapat membuka $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // ... (Header Gradient tetap sama seperti kode Anda)
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color.fromARGB(255, 0, 66, 235),
                        Color(0xFF0046A0),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  padding: const EdgeInsets.only(top: 70, left: 35, right: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Pusat Bantuan",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Kami siap membantu Anda dengan pertanyaan atau masalah yang Anda hadapi.",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                // 2. FLOATING CONTACT CARD
                Padding(
                  padding: const EdgeInsets.only(top: 170, left: 20, right: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Kontak Kami",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- TOMBOL WHATSAPP ---
                        _buildContactButton(
                          icon: Icons.chat_bubble_rounded,
                          title: "WhatsApp",
                          subtitle: "Tersedia 24/7",
                          color: const Color.fromARGB(255, 1, 196, 66),
                          onTap: () {
                            // Ganti dengan nomor WA Anda (gunakan kode negara 62)
                            _launchURL(
                              "https://wa.me/628975900703?text=Halo%20Admin%20Laju%20Cahaya%20Speed%20Indonesia%2C%20saya%20ingin%20bertanya%20tentang%20layanan%20internet...",
                            );
                          },
                        ),

                        // --- TOMBOL EMAIL ---
                        _buildContactButton(
                          icon: Icons.email_rounded,
                          title: "Email",
                          subtitle: "lajucahayaspeedindonesia@gmail.com",
                          color: const Color(0xFFE91E63),
                          onTap: () {
                            _launchURL(
                              "mailto:lajucahayaspeedindonesia@gmail.com?subject=Tanya%20Layanan%20Internet&body=Halo%20Admin...",
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // --- BUTTON KELUAR ---
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "FAQ",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- FAQ DARI FIREBASE ---
                  StreamBuilder<QuerySnapshot>(
                    // Mengambil data dari koleksi 'faqs' urut berdasarkan field 'urutan'
                    stream: FirebaseFirestore.instance
                        .collection('faqs')
                        .orderBy('urutan')
                        .snapshots(),
                    builder: (context, snapshot) {
                      // Menangani kondisi saat data sedang loading
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // Menangani jika terjadi error
                      if (snapshot.hasError) {
                        return const Text("Gagal memuat FAQ");
                      }

                      // Menangani jika data kosong
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Text("Tidak ada FAQ saat ini.");
                      }

                      // Mengonversi data dokumen Firestore menjadi list widget _buildFaqTile
                      return Column(
                        children: snapshot.data!.docs.map((doc) {
                          Map<String, dynamic> data =
                              doc.data() as Map<String, dynamic>;

                          // Menggunakan fungsi _buildFaqTile asli Anda
                          return _buildFaqTile(
                            context,
                            data['pertanyaan'] ?? "Tanpa Pertanyaan",
                            data['jawaban'] ?? "Tanpa Jawaban",
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),

            SafeArea(
              top: false, // Hanya fokus menjaga jarak di bagian bawah
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 20,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Color.fromARGB(255, 37, 0, 202),
                    ),
                    label: const Text(
                      "Kembali Ke Beranda",
                      style: TextStyle(
                        color: Color.fromARGB(255, 37, 0, 202),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color.fromARGB(255, 37, 0, 202),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget tetap sama
  Widget _buildContactButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white),
      ),
    );
  }

  // _buildFaqTile tetap sama ...

  // FAQ Tile dengan bayangan halus (Shadow) sesuai gambar
  Widget _buildFaqTile(BuildContext context, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        // Menghilangkan garis divider default milik ExpansionTile
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(
            Icons.help_outline_rounded,
            color: Color(0xFF6200EE),
          ),
          title: Text(
            question,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          iconColor: const Color(0xFF6200EE), // Warna panah saat terbuka
          collapsedIconColor: Colors.grey, // Warna panah saat tertutup
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Text(
                answer,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
