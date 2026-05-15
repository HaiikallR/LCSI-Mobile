// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // Ganti sesuai environment kamu
  // Emulator Android  → 10.0.2.2:8000
  // HP Asli           → IP WiFi komputer kamu
  // Production        → https://domain-kamu.com
  static const String baseUrl = 'http://192.168.31.83:8000/api';

  // ─── Ambil token tersimpan ───────────────────────
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ─── Simpan token ────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // ─── Hapus token (logout) ────────────────────────
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('pelanggan');
  }

  // ─── Header standar ──────────────────────────────
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ─── GET ──────────────────────────────────────────
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool auth = true,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: await _headers(auth: auth),
          )
          .timeout(const Duration(seconds: 20));

      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Tidak bisa konek ke server: $e'};
    }
  }

  // ─── POST ─────────────────────────────────────────
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: await _headers(auth: auth),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Tidak bisa konek ke server: $e'};
    }
  }

  // ─── PUT ──────────────────────────────────────────
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: await _headers(auth: auth),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      return _handleResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Tidak bisa konek ke server: $e'};
    }
  }

  // ─── Handle Response ──────────────────────────────
  static Map<String, dynamic> _handleResponse(http.Response response) {
    debugPrint('STATUS CODE: ${response.statusCode}');
    debugPrint('RESPONSE BODY: ${response.body}');
    try {
      final body = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'data': body};
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Sesi habis, silakan login ulang.',
        };
      } else if (response.statusCode == 422) {
        // Validation error dari Laravel
        final errors = body['errors'] as Map<String, dynamic>?;
        final firstError = errors?.values.first?[0] ?? body['message'];
        return {'success': false, 'message': firstError};
      } else {
        return {
          'success': false,
          'message': body['message'] ?? 'Terjadi kesalahan.',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Gagal membaca response server.'};
    }
  }
}
