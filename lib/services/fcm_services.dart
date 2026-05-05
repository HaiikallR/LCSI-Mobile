// lib/services/fcm_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FCMService {
  static Future<void> saveTokenToDatabase() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;

      // 1. Minta Izin (Wajib untuk Android 13+ dan iOS)
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // 2. Ambil Token
      String? token = await messaging.getToken();

      // 3. Simpan ke Firestore
      if (token != null && FirebaseAuth.instance.currentUser != null) {
        String uid = FirebaseAuth.instance.currentUser!.uid;
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': token,
        }, SetOptions(merge: true));
        print("✅ FCM Token Updated: $token");
      }
    } catch (e) {
      print("❌ Error saving token: $e");
    }
  }
}
