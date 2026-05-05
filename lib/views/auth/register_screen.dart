import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class RegisterPage extends StatelessWidget {
  final authC = Get.find<AuthController>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background Biru Tua yang sama dengan Login
      backgroundColor: const Color(0xFF003DA5),
      body: Column(
        children: [
          // Header: "Create New Account"
          Container(
            height: 180,
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 20, top: 40),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Create New Account",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    color: Color(0xFFDFE9F7),
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Area Form Putih Melengkung
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF1FDF6),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(60),
                  topRight: Radius.circular(60),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 40,
                ),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      children: [
                        // Input Nama Lengkap
                        _buildLabel("Nama Lengkap"),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: nameController,
                          hint: "John Doe",
                          prefixIcon: Icons.person_outline,
                        ),

                        const SizedBox(height: 20),

                        // Input Email
                        _buildLabel("Email"),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: emailController,
                          hint: "example@example.com",
                          prefixIcon: Icons.email_outlined,
                        ),

                        const SizedBox(height: 20),

                        // Input Password
                        _buildLabel("Password"),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: passController,
                          hint: "••••••••••",
                          isPassword: true,
                          prefixIcon: Icons.lock_outline,
                          suffixIcon: Icons.visibility_off_outlined,
                        ),

                        const SizedBox(height: 40),

                        // Tombol Daftar (Menjalankan authC.signUp)
                        _buildPrimaryButton(
                          text: "DAFTAR SEKARANG",
                          onPressed: () {
                            authC.signUp(
                              emailController.text,
                              passController.text,
                              nameController.text,
                            );
                          },
                        ),

                        const SizedBox(height: 30),

                        // Link kembali ke Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Sudah punya akun? "),
                            GestureDetector(
                              onTap: () =>
                                  Get.back(), // Kembali ke halaman sebelumnya (Login)
                              child: const Text(
                                "Login di sini",
                                style: TextStyle(
                                  color: Colors.lightBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget Helpers untuk konsistensi desain ---

  Widget _buildLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    IconData? prefixIcon,
    IconData? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon != null ? Icon(suffixIcon) : null,
        filled: true,
        fillColor: const Color(0xFFE3E9F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF003DA5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 4, // Sedikit shadow agar lebih menonjol
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
