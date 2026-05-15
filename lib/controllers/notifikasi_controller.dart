// lib/controllers/notifikasi_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/notifikasi_model.dart';
import '../services/api_service.dart';

class NotifikasiController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<NotifikasiModel> daftarNotifikasi = <NotifikasiModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifikasi();
  }

  // lib/controllers/notifikasi_controller.dart

  // lib/controllers/notifikasi_controller.dart

  Future<void> fetchNotifikasi() async {
    isLoading.value = true;
    try {
      final result = await ApiService.get('/pelanggan/notifikasi');

      debugPrint('NOTIFIKASI RESULT: $result');

      if (result['success']) {
        // ✅ Ambil dari result['data']['data'] bukan result langsung
        final raw = result['data'];

        List dataList = [];

        // Handle dua kemungkinan struktur response
        if (raw is List) {
          // Kalau response langsung array
          dataList = raw;
        } else if (raw is Map && raw['data'] != null) {
          // Kalau response dibungkus {"data": [...]}
          dataList = raw['data'] as List;
        }

        daftarNotifikasi.value = dataList
            .map((e) => NotifikasiModel.fromJson(e as Map<String, dynamic>))
            .toList();

        debugPrint('Berhasil load ${daftarNotifikasi.length} notifikasi');
      }
    } catch (e) {
      debugPrint('Error fetch notifikasi: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
