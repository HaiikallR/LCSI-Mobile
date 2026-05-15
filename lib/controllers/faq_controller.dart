// lib/controllers/faq_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/faq_model.dart';
import '../services/api_service.dart';

class FaqController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<FaqModel> listFaq = <FaqModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFaq();
  }

  Future<void> fetchFaq() async {
    isLoading.value = true;
    try {
      final result = await ApiService.get('/pelanggan/pertanyaan');

      debugPrint('FAQ RESULT: $result');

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

        listFaq.value = dataList
            .map((e) => FaqModel.fromJson(e as Map<String, dynamic>))
            .toList();

        debugPrint('Berhasil load ${listFaq.length} faq');
      }
    } catch (e) {
      debugPrint('Error fetch faq: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
