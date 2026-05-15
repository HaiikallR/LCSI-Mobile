// lib/controllers/auth_controller.dart

import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/pelanggan_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthController extends GetxController {
  // Observable
  final RxBool isLoading = false.obs;
  final Rxn<PelangganModel> pelanggan = Rxn<PelangganModel>();

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  // ─── Cek apakah sudah login ────────────────────
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final pelangganJson = prefs.getString('pelanggan');

    if (token != null && pelangganJson != null) {
      // Restore data pelanggan dari local storage
      pelanggan.value = PelangganModel.fromJson(jsonDecode(pelangganJson));
      Get.offAllNamed('/user-dashboard');
    }
  }

  // ─── Login ─────────────────────────────────────
  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Email dan password wajib diisi.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final result = await ApiService.post('/pelanggan/login', {
        'email': email.trim(),
        'password': password,
      });

      if (result['success']) {
        final data = result['data'];

        // Simpan token ke local storage
        await ApiService.saveToken(data['token']);

        // Simpan data pelanggan ke local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('pelanggan', jsonEncode(data['pelanggan']));

        // Set pelanggan ke state
        pelanggan.value = PelangganModel.fromJson(data['pelanggan']);

        // Kirim FCM token ke Laravel
        await _sendFcmToken();

        Get.offAllNamed('/user-dashboard');
        Get.snackbar(
          'Selamat Datang!',
          'Halo, ${pelanggan.value?.nama}!',
          backgroundColor: const Color(0xFF003DA5),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Login Gagal',
          result['message'] ?? 'Email atau password salah.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Kirim FCM Token ke Laravel ───────────────
  Future<void> _sendFcmToken() async {
    try {
      // ✅ Uncomment dan ganti endpoint
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken != null) {
        await ApiService.put(
          '/pelanggan/fcm-token', // ← pakai endpoint baru
          {'device_token': fcmToken},
          auth: true,
        );
        print('✅ FCM token berhasil dikirim: $fcmToken');
      }
    } catch (e) {
      // FCM gagal tidak perlu stop login
      print('FCM token error: $e');
    }
  }

  // ─── Logout ────────────────────────────────────
  Future<void> logout() async {
    isLoading.value = true;
    try {
      // Beritahu server untuk hapus token
      await ApiService.post('/pelanggan/logout', {}, auth: true);
    } catch (_) {
      // Kalau server tidak bisa dihubungi, tetap logout lokal
    } finally {
      await ApiService.removeToken();
      pelanggan.value = null;
      isLoading.value = false;
      Get.offAllNamed('/login');
    }
  }
}
