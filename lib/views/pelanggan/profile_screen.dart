import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart'; // Pastikan path import ini benar
import '../../services/api_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // 1. Cari AuthController yang sudah aktif di memory GetX
  final authC = Get.find<AuthController>();

  // Controller untuk input field
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _paketController = TextEditingController();

  final RxBool _isSubmitting = false.obs;

  @override
  void initState() {
    super.initState();
    // 2. Ambil data dari variabel 'pelanggan' yang ada di AuthController kamu
    final p = authC.pelanggan.value;
    if (p != null) {
      _nameController.text = p.nama;
      _phoneController.text = p.noHp;
      _emailController.text = p.email;
      _addressController.text = p.alamat;
      _paketController.text = p.paketLangganan;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _paketController.dispose();
    super.dispose();
  }

  // FUNGSI UPDATE PROFIL KE LARAVEL
  Future<void> _updateData() async {
    _isSubmitting.value = true;
    try {
      // Menyesuaikan dengan standar ApiService.put proyekmu
      final result = await ApiService.put(
        '/pelanggan/update-profil',
        {'nama': _nameController.text, 'no_hp': _phoneController.text},
        auth: true,
      ); // Pastikan auth: true jika route di Laravel menggunakan middleware auth:sanctum

      if (result != null && result['success'] == true) {
        // 3. Update data local GetX agar halaman dashboard/drawer ikut berubah namanya
        if (authC.pelanggan.value != null) {
          authC.pelanggan.value = authC.pelanggan.value!.copyWith(
            nama: _nameController.text,
            noHp: _phoneController.text,
          );
          // Jika di model tidak ada copyWith, alternatifnya panggil fungsi fetch user info
          // dari server atau simpan ulang ke shared preferences jika diperlukan.
        }

        Get.snackbar(
          "Berhasil",
          "Profil Anda berhasil diperbarui!",
          backgroundColor: const Color(0xFF003DA5),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          "Gagal",
          result?['message'] ?? "Gagal memperbarui data.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Error update profil: $e");
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double avatarRadius = screenWidth * 0.15;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        // Memastikan jika data pelanggan lambat dimuat
        if (authC.pelanggan.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              // HEADER GRADIENT (Desain Asli)
              Container(
                width: double.infinity,
                height: screenHeight * 0.28,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF003DA5), Color(0xFF0046A8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, top: 60),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 80, bottom: 40),
                        child: Text(
                          "Profil Saya",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // AVATAR USER
              Transform.translate(
                offset: Offset(0, -avatarRadius),
                child: CircleAvatar(
                  radius: avatarRadius + 4,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: const Color(0xFFE6EEFA),
                    child: Icon(
                      Icons.person,
                      size: avatarRadius * 1.2,
                      color: const Color(0xFF0046A8),
                    ),
                  ),
                ),
              ),

              // FORM FIELDS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildProfileField("Nama Lengkap", _nameController, false),
                    const SizedBox(height: 16),
                    _buildProfileField(
                      "Nomor Handphone",
                      _phoneController,
                      false,
                    ),
                    const SizedBox(height: 16),
                    _buildProfileField(
                      "Email",
                      _emailController,
                      false,
                    ), // Email tidak bisa diubah
                    const SizedBox(height: 16),
                    _buildProfileField(
                      "Alamat Rumah",
                      _addressController,
                      false,
                    ), // Alamat hanya bisa diubah admin
                    const SizedBox(height: 16),
                    _buildProfileField(
                      "Paket Internet Aktif",
                      _paketController,
                      false,
                    ), // Paket dikunci
                    const SizedBox(height: 30),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfileField(
    String label,
    TextEditingController controller,
    bool enabled,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFF5F7FA) : const Color(0xFFEAECEF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black12),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            style: TextStyle(color: enabled ? Colors.black87 : Colors.grey),
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
      ],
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
}
