import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/dashboard_controller.dart';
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

  // ✅ Tambahkan DashboardController — inject di sini
  // Otomatis fetch data dari Laravel saat pertama dibuka
  final dashC = Get.put(DashboardController());

  UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0046A0),
      body: Stack(
        children: [
          // --- LAYER 1: Background Gambar --- (tidak diubah)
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
                      color: Color(0xFFF3F9F5),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60),
                        topRight: Radius.circular(60),
                      ),
                    ),

                    // ✅ Ganti StreamBuilder Firebase → Obx GetX
                    // Obx otomatis rebuild saat data dari Laravel berubah
                    child: Obx(() {
                      // Loading — tampilkan spinner (sama seperti sebelumnya)
                      if (dashC.isLoading.value) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF0046A0),
                          ),
                        );
                      }

                      // ✅ Ambil data dari controller (dari Laravel API)
                      final paketUser =
                          dashC.dashboard.value?.paketLangganan ?? '-';

                      // ✅ Total tagihan belum bayar + menunggu verifikasi
                      // Sama seperti logika Firebase sebelumnya yang menjumlahkan
                      // Benar
                      Text("Rp ${dashC.totalBelumBayar.value}");

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Column(
                          children: [
                            // --- BAGIAN 1: STATIS (Card Biru) ---
                            const SizedBox(height: 30),
                            _buildBlueCard(
                              paketUser,
                              dashC.totalBelumBayar.value,
                            ),
                            const SizedBox(height: 20),

                            // --- BAGIAN 2: SCROLLABLE (Menu List) ---
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Column(
                                  children: [
                                    MenuItemWidget(
                                      icon:
                                          Icons.account_balance_wallet_rounded,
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
                                      subtitle: "Laporkan gangguan internet",
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => SupportScreen(),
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
                    }),
                  ),
                ),
              ],
            ),
          ),

          // --- LAYER 3: Custom Bottom Navbar --- (tidak diubah)
          Align(alignment: Alignment.bottomCenter, child: _buildBottomNavbar()),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---

  // ✅ Header — ganti FutureBuilder Firebase → Obx
  // Nama diambil dari authController yang sudah simpan data saat login
  Widget _buildHeader() {
    return Obx(() {
      // Nama dari data yang sudah disimpan saat login
      // Tidak perlu fetch lagi karena sudah ada di authC.pelanggan
      final nama = authC.pelanggan.value?.nama ?? 'User';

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
                      ),
                    ),
                  ],
                ),

                // Tombol notifikasi di header (tidak diubah)
                GestureDetector(
                  onTap: () => Get.to(() => NotificationPage()),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // ✅ Nama dari Laravel API (via authC)
            Text(
              "Halo, $nama 👋",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              "Selamat datang kembali!",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    });
  }

  // ✅ Blue Card — parameter sama, hanya sumber data yang berubah
  // Desain/styling tidak diubah sama sekali
  Widget _buildBlueCard(String paket, int totalTagihan) {
    // Format rupiah — sama seperti sebelumnya
    String formattedTagihan = totalTagihan.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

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
            // ✅ Logic paket sama persis dengan sebelumnya
            paket == "Corporate" || paket == "-" ? paket : "$paket Mbps",
          ),
          Container(width: 1, height: 40, color: Colors.white30),
          _cardInfo(
            "Total Tagihan",
            // ✅ Format Rp sama seperti sebelumnya
            "Rp $formattedTagihan",
          ),
        ],
      ),
    );
  }

  // --- Bottom Navbar & semua widget lain tidak diubah sama sekali ---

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
                              builder: (context) => NotificationPage(),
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
