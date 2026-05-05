import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_http/routes.dart';
import 'package:get/get.dart';
import 'controllers/auth_controller.dart';
import 'controllers/speedtest_controller.dart';
import 'controllers/download_gallery_controller.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// FUNGSI TAMBAHAN: Untuk menangani notifikasi saat aplikasi di background
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Setup Notifikasi (TAMBAHAN)
  await setupNotification();

  // 3. Injeksi Controllers
  Get.put(AuthController());
  Get.put(SpeedTestController());
  Get.put(DownloadGalleryController());

  runApp(MyApp());
}

// FUNGSI SETUP NOTIFIKASI (TAMBAHAN)
Future<void> setupNotification() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Meminta izin untuk iOS dan Android 13+
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('✅ User granted permission');

    // Berlangganan ke topik "pengumuman" agar sama dengan yang dikirim Admin
    await messaging.subscribeToTopic("pengumuman");
    print('✅ Subscribed to topic: pengumuman');
  } else {
    print('❌ User declined or has not accepted permission');
  }

  // Menangani notifikasi saat aplikasi berjalan (Foreground)
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message while in the foreground!');
    if (message.notification != null) {
      // Tampilkan notifikasi dalam bentuk Snackbar GetX jika aplikasi sedang terbuka
      Get.snackbar(
        message.notification!.title ?? "Notifikasi",
        message.notification!.body ?? "",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.white.withOpacity(0.9),
        colorText: Colors.black,
        icon: const Icon(Icons.notifications_active, color: Colors.blue),
        duration: const Duration(seconds: 5),
      );
    }
  });

  // Daftarkan handler untuk background/terminated
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RT RW Net App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: AppRoutes.SPLASH,
      getPages: AppPages.pages,
    );
  }
}
