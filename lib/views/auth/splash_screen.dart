import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() async {
    // Tunggu 3 detik
    await Future.delayed(const Duration(seconds: 2));

    // Pindah ke Login dan hapus semua stack (agar tidak bisa back ke splash)
    Get.offAllNamed(AppRoutes.LOGIN);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF003DA5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animasi Sederhana
            TweenAnimationBuilder(
              duration: const Duration(seconds: 4),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(opacity: value, child: child);
              },
              child: const Icon(
                Icons.wifi_tethering,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Laju Cahaya Speed Indonesia",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
