// lib/controllers/dashboard_controller.dart

import 'package:get/get.dart';
import '../services/api_service.dart';
import '../models/pelanggan_model.dart';
import '../models/tagihan_model.dart';
import 'auth_controller.dart';

class DashboardController extends GetxController {
  // Observable state
  final RxBool isLoading = true.obs;
  final Rxn<PelangganModel> dashboard = Rxn<PelangganModel>();
  final RxInt totalBelumBayar = 0.obs;
  final RxInt totalMenungguVerifikasi = 0.obs;
  final RxInt jumlahTagihanAktif = 0.obs;
  final RxList<TagihanModel> tagihanTerbaru = <TagihanModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    try {
      final result = await ApiService.get('/pelanggan/dashboard');

      if (result['success']) {
        // Ambil root data (sesuai JSON yang kamu kirim)
        final data = result['data'];

        // 1. Ambil data pelanggan (Isinya: id, nama, paket_langganan, status)
        dashboard.value = PelangganModel.fromJson(data['pelanggan']);

        // 2. Ambil data tagihan (Isinya: total_belum_bayar, dll)
        final tagihan = data['tagihan'];

        // ✅ KUNCI PERBAIKAN: Gunakan .toInt() atau int.parse()
        // Karena di JSON kamu "300000" adalah String (ada tanda kutip)
        totalBelumBayar.value = int.parse(
          tagihan['total_belum_bayar'].toString(),
        );
        totalMenungguVerifikasi.value =
            (tagihan['total_menunggu_verifikasi'] ?? 0).toInt();
        jumlahTagihanAktif.value = (tagihan['jumlah_tagihan_aktif'] ?? 0)
            .toInt();

        // 3. Mapping List Tagihan Terbaru
        final terbaru = tagihan['terbaru'] as List? ?? [];
        tagihanTerbaru.value = terbaru
            .map((t) => TagihanModel.fromJson(t as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      print("Error mapping data: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
