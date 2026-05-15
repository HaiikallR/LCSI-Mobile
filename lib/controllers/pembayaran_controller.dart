// lib/controllers/pembayaran_controller.dart

import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tagihan_model.dart';
import '../services/api_service.dart';
import 'dart:typed_data';

class PembayaranController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;
  final RxList<TagihanModel> semuaTagihan = <TagihanModel>[].obs;

  // Getter: filter per status
  List<TagihanModel> get belumBayar =>
      semuaTagihan.where((t) => t.status == 'belum bayar').toList();

  List<TagihanModel> get menunggu =>
      semuaTagihan.where((t) => t.status == 'menunggu').toList();

  List<TagihanModel> get sudahBayar =>
      semuaTagihan.where((t) => t.status == 'sudah bayar').toList();

  @override
  void onInit() {
    super.onInit();
    fetchTagihan();
  }

  // ── Ambil semua tagihan pelanggan dari Laravel ────
  Future<void> fetchTagihan() async {
    isLoading.value = true;
    try {
      final result = await ApiService.get('/pelanggan/tagihan');
      // 🟢 TAMBAHKAN PRINT DI SINI
      print(result);
      if (result['success']) {
        final list = result['data']['data'] as List;
        print("DEBUG: Jumlah data dari API -> ${list.length}");
        if (list.isNotEmpty) {
          print("DEBUG: Data pertama -> ${list[0]}");
        }
        semuaTagihan.value = list
            .map((t) => TagihanModel.fromJson(t as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Fetch tagihan error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Upload bukti bayar ke Laravel ─────────────────
  Future<bool> uploadBukti({
    required int idTagihan,
    File? file,
    Uint8List? webFile,
    required String metodeBayar,
    String? keterangan,
  }) async {
    isUploading.value = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      // Pakai multipart/form-data k  arena ada file upload
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/pelanggan/bayar'),
      );

      // Header auth
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Field data
      request.fields['id_tagihan'] = idTagihan.toString();
      request.fields['metode_bayar'] = metodeBayar;
      if (keterangan != null) request.fields['keterangan'] = keterangan;

      // File bukti bayar
      if (file != null) {
        request.files.add(
          await http.MultipartFile.fromPath('bukti_bayar', file.path),
        );
      } else if (webFile != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'bukti_bayar',
            webFile,
            filename: 'bukti_bayar.jpg',
          ),
        );
      }

      // Kirim request
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );

      final statusCode = streamedResponse.statusCode;

      if (statusCode == 201) {
        // Refresh data tagihan setelah upload berhasil
        await fetchTagihan();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Upload bukti error: $e');
      return false;
    } finally {
      isUploading.value = false;
    }
  }
}
