import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Controller untuk input field
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Variabel untuk menampung Stream agar tidak re-build saat keyboard muncul
  late Stream<DocumentSnapshot> _userStream;

  @override
  void initState() {
    super.initState();
    // Inisialisasi stream di sini (hanya dipanggil 1x saat page terbuka)
    _userStream = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser?.uid)
        .snapshots();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double avatarRadius = screenWidth * 0.15;

    return Scaffold(
      backgroundColor: const Color(0xFF0046A8),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _userStream, // Menggunakan stream yang sudah di-init
        builder: (context, snapshot) {
          // Hanya tampilkan loading jika data benar-benar belum ada (awal load)
          if (snapshot.connectionState == ConnectionState.waiting &&
              !_nameController.text.isNotEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                "User belum terdaftar di database",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Ambil data sesuai nama field di screenshot Firestore kamu
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String namaUser = userData['nama'] ?? 'Tanpa Nama';
          String emailUser = userData['email'] ?? '-';
          String noTelpUser = userData['noTelp'] ?? '-';
          String roleUser = userData['role'] ?? 'pelanggan';

          // Mengisi controller hanya jika controller masih kosong (agar tidak overwrite saat mengetik)
          if (_nameController.text.isEmpty) {
            _nameController.text = namaUser;
          }
          if (_phoneController.text.isEmpty) {
            _phoneController.text = noTelpUser;
          }

          return Stack(
            children: [
              // --- 1. BODY (BACKGROUND PUTIH) ---
              Column(
                children: [
                  SizedBox(height: screenHeight * 0.22),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1FAF3),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(50),
                          topRight: Radius.circular(50),
                        ),
                      ),
                      child: Column(
                        children: [
                          // NAMA & ROLE
                          Padding(
                            padding: EdgeInsets.only(
                              top: avatarRadius + 10,
                              bottom: 20,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  namaUser,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  roleUser.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue[800],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // FORM INPUT SCROLLABLE
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  _buildInputField(
                                    "Nama Lengkap",
                                    _nameController,
                                  ),
                                  _buildInputField(
                                    "Nomor Telepon",
                                    _phoneController,
                                  ),
                                  _buildInputField(
                                    "Email",
                                    TextEditingController(text: emailUser),
                                    enabled: false, // Email tidak bisa diubah
                                  ),

                                  const SizedBox(height: 40),
                                  _buildUpdateButton(),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // --- 2. HEADER BIRU ---
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: screenHeight * 0.22,
                  color: const Color(0xFF0046A8),
                  child: SafeArea(
                    child: Stack(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Center(
                          child: Text(
                            "Profile Saya",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- 3. FOTO AVATAR ---
              Positioned(
                top: (screenHeight * 0.22) - avatarRadius,
                left: (screenWidth / 2) - avatarRadius,
                child: _buildAvatar(avatarRadius),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar(double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: radius - 4,
        backgroundImage: const AssetImage('assets/profile_image.jpeg'),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller,
              enabled: enabled,
              style: TextStyle(color: enabled ? Colors.black87 : Colors.grey),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _updateData,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0046A8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          "Simpan Perubahan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _updateData() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser?.uid)
          .update({
            'nama': _nameController.text,
            'noTelp': _phoneController.text,
          });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data berhasil diperbarui!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    }
  }
}
