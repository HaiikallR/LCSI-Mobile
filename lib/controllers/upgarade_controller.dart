// lib/controllers/upgrade_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/upgrade_model.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class UpgradeController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxList<UpgradeModel> riwayat = <UpgradeModel>[].obs;

  // Cek apakah ada permintaan yang masih menunggu
  bool get adaPermintaanAktif => riwayat.any((u) => u.status == 'menunggu');

  @override
  void onInit() {
    super.onInit();
    fetchRiwayat();
  }

  // ── Ambil riwayat upgrade ──────────────────────
  Future<void> fetchRiwayat() async {
    isLoading.value = true;
    try {
      final result = await ApiService.get('/pelanggan/upgrade');
      if (result['success']) {
        final list = result['data']['data'] as List;
        riwayat.value = list
            .map((u) => UpgradeModel.fromJson(u as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Fetch upgrade error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Ajukan permintaan upgrade ──────────────────
  Future<bool> ajukanUpgrade({
    required String paketBaru,
    required int hargaBaru,
  }) async {
    isSubmitting.value = true;

    try {
      final result = await ApiService.post('/pelanggan/upgrade', {
        'paket_baru': paketBaru,
        'harga_baru': hargaBaru,
      }, auth: true);

      if (result['success']) {
        // Refresh riwayat
        await fetchRiwayat();

        // Update paket di authController (opsional, tergantung flow)
        Get.snackbar(
          'Berhasil',
          'Permintaan upgrade berhasil dikirim!',
          backgroundColor: const Color(0xFF003DA5),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        Get.snackbar(
          'Gagal',
          result['message'] ?? 'Terjadi kesalahan.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      debugPrint('Upgrade error: $e');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
