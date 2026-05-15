// lib/services/fcm_service.dart

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class FCMService {
  static Future<void> saveTokenToDatabase() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // 1. Minta izin (sama seperti sebelumnya)
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // 2. Ambil FCM Token (sama seperti sebelumnya)
      final String? token = await messaging.getToken();

      if (token == null) {
        print("❌ FCM Token null");
        return;
      }

      print("✅ FCM Token: $token");

      // 3. Cek apakah pelanggan sudah login
      // ✅ Ganti Firebase Auth → SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('token');
      final pelangganJson = prefs.getString('pelanggan');
      print("🔍 Cek login: token=$authToken, pelanggan=$pelangganJson");
      if (authToken == null || pelangganJson == null) {
        print("❌ Pelanggan belum login, skip simpan FCM token");
        return;
      }

      // 4. Kirim FCM token ke Laravel
      // ✅ Ganti Firestore → Laravel API
      print("🔍 Mencoba mengirim ke API Laravel...");

      try {
        final result = await ApiService.put('/pelanggan/fcm-token', {
          'device_token': token,
        }, auth: true);

        // Pastikan pengecekan success sesuai dengan format ApiService kamu
        if (result != null &&
            (result['success'] == true || result['message'] != null)) {
          print("✅ FCM Token berhasil disimpan ke Laravel");
        }
      } catch (e) {
        print("❌ Terjadi error saat request ke API: $e");
      }

      // 5. Handle refresh token
      // Dipanggil otomatis saat token berubah
      messaging.onTokenRefresh.listen((newToken) async {
        print("🔄 FCM Token refresh: $newToken");
        await ApiService.put('/pelanggan/fcm-token', {
          'device_token': newToken,
        }, auth: true);
      });
    } catch (e) {
      print("❌ Error saving FCM token: $e");
    }
  }
}
