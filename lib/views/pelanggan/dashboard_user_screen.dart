import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/menu-item-widget.dart';
import 'pembayaran_screen.dart';
import 'support_screen.dart';
import 'upgrade_paket_screen.dart';
import 'speedtest_screen.dart';
import 'qris_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';

class UserDashboard extends StatelessWidget {
  final authC = Get.find<AuthController>();

  UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0046A0), // Biru tua background
      body: Stack(
        children: [
          // --- LAYER 1: Background Gambar ---
          Opacity(
            opacity: 0.1,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/bg-pelanggan.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // --- LAYER 2: Konten Utama ---
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 20),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F9F5), // Putih soft
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60),
                        topRight: Radius.circular(60),
                      ),
                    ),
                    // STEP 1: Ambil data dari koleksi 'users' (Data Permanen)
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(authC.auth.currentUser!.uid)
                          .snapshots(),
                      builder: (context, userSnapshot) {
                        String paketUser = "-";

                        if (userSnapshot.hasData && userSnapshot.data!.exists) {
                          var userData =
                              userSnapshot.data!.data() as Map<String, dynamic>;
                          paketUser = (userData['paket'] ?? "-").toString();
                        }

                        // STEP 2: Ambil data dari koleksi 'tagihan' (Data Dinamis)
                        return StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('tagihan')
                              .where(
                                'idUser',
                                isEqualTo: authC.auth.currentUser!.uid,
                              )
                              .where(
                                'status',
                                whereIn: ['Belum Dibayar', 'Menunggu Admin'],
                              )
                              .snapshots(),
                          builder: (context, tagihanSnapshot) {
                            if (tagihanSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF0046A0),
                                ),
                              );
                            }

                            final docs = tagihanSnapshot.data?.docs ?? [];

                            // Menjumlahkan seluruh nominal tagihan
                            int totalUangTagihan = docs.fold(0, (sum, doc) {
                              var rawJumlah = doc['jumlah'];
                              int nilai = 0;
                              if (rawJumlah is String) {
                                nilai = int.tryParse(rawJumlah) ?? 0;
                              } else if (rawJumlah is num) {
                                nilai = rawJumlah.toInt();
                              }
                              return sum + nilai;
                            });

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                              ),
                              child: Column(
                                children: [
                                  // --- BAGIAN 1: STATIS (Card Biru) ---
                                  const SizedBox(height: 30),
                                  _buildBlueCard(paketUser, totalUangTagihan),
                                  const SizedBox(height: 20),

                                  // --- BAGIAN 2: SCROLLABLE (Menu List) ---
                                  Expanded(
                                    child: SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Column(
                                        children: [
                                          MenuItemWidget(
                                            icon: Icons
                                                .account_balance_wallet_rounded,
                                            title: "Pembayaran",
                                            subtitle: "Upload bukti pembayaran",
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PembayaranScreen(),
                                              ),
                                            ),
                                          ),
                                          MenuItemWidget(
                                            icon: Icons.chat_bubble_rounded,
                                            title: "Pusat Bantuan",
                                            subtitle:
                                                "Laporkan gangguan internet",
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    SupportScreen(),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(height: 120),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- LAYER 3: Custom Bottom Navbar ---
          Align(alignment: Alignment.bottomCenter, child: _buildBottomNavbar()),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildHeader() {
    return FutureBuilder<DocumentSnapshot>(
      future: authC.firestore
          .collection('users')
          .doc(authC.auth.currentUser!.uid)
          .get(),
      builder: (context, snapshot) {
        String nama = 'User';
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          var data = snapshot.data!.data() as Map<String, dynamic>?;
          nama = data?['nama'] ?? 'User';
        }

        return Padding(
          padding: const EdgeInsets.only(left: 25.0, right: 25.0, top: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/logo_lcsi.png', height: 40),
                      const SizedBox(width: 8),
                      const Text(
                        "CV. Laju Cahaya Speed\nIndonesia",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => authC.logout(),
                    icon: const Icon(Icons.logout, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                "Hi, Welcome $nama",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _getGreeting(),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildBlueCard(String paket, int totalTagihan) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF007BFF),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _cardInfo(
            "Paket Dipilih",
            paket == "Corporate" || paket == "-" ? paket : "$paket Mbps",
          ),
          Container(width: 1, height: 40, color: Colors.white30),
          _cardInfo("Total Tagihan", "Rp $totalTagihan"),
        ],
      ),
    );
  }

  Widget _buildBottomNavbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double qrisSize = constraints.maxWidth < 360 ? 60 : 70;
        double barHeight = 65;

        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _navItem(Icons.home_rounded, "Home", true),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UpgradePaketScreen(),
                            ),
                          ),
                          child: _navItem(
                            Icons.arrow_upward_rounded,
                            "Upgrade",
                            false,
                          ),
                        ),
                      ),
                      SizedBox(width: qrisSize - 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationPage(),
                            ),
                          ),
                          child: _navItem(
                            Icons.notifications_rounded,
                            "Notif",
                            false,
                            hasBadge: true,
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfilePage(),
                            ),
                          ),
                          child: _navItem(
                            Icons.person_rounded,
                            "Profile",
                            false,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: barHeight / 4,
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QrisPage()),
                    ),
                    child: Container(
                      height: qrisSize,
                      width: qrisSize,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0046A0),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                        size: qrisSize * 0.45,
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
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool isActive, {
    bool hasBadge = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF0046A0) : Colors.black54,
              size: 24,
            ),
            if (hasBadge)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  height: 9,
                  width: 9,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? const Color(0xFF0046A0) : Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardInfo(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 12)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
