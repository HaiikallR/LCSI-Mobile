import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../services/fcm_services.dart';
import 'package:flutter/material.dart';

class AuthController extends GetxController {
  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Variabel reaktif untuk memantau status login
  Rxn<User> firebaseUser = Rxn<User>();
  RxString role = "".obs;

  @override
  void onInit() {
    super.onInit();
    // Menghubungkan variabel firebaseUser dengan stream dari Firebase Auth
    firebaseUser.bindStream(auth.userChanges());
    FCMService.saveTokenToDatabase();

    // Setiap kali status user berubah, cek role-nya
    ever(firebaseUser, _setInitialScreen);
  }

  _setInitialScreen(User? user) async {
    await Future.delayed((Duration(seconds: 2))); // Simulasi loading
    if (user == null) {
      Get.offAllNamed('/login');
    } else {
      try {
        // Ambil data dari Firestore
        DocumentSnapshot doc = await firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          role.value = doc['role'];

          // --- LOGIKA FILTER ROLE ---
          if (role.value == 'pelanggan') {
            // Pelanggan masuk ke dashboard mereka
            Get.offAllNamed('/user-dashboard');
          } else if (role.value == 'admin') {
            // JIKA ADMIN MENCOBA LOGIN DI MOBILE:
            // Kita paksa logout karena aplikasi mobile khusus pelanggan
            await auth.signOut();
            Get.snackbar(
              "Akses Ditolak",
              "Akun Admin hanya bisa digunakan di Dashboard Web.",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            Get.offAllNamed('/login');
          }
        } else {
          // Jika data user tidak ada di Firestore (tapi ada di Auth)
          await auth.signOut();
          Get.snackbar("Error", "Data profil tidak ditemukan.");
        }
      } catch (e) {
        print("Error fetching user data: $e");
        Get.offAllNamed('/login');
      }
    }
  }

  void login(String email, String password) async {
    try {
      // 1. Proses Login
      await auth.signInWithEmailAndPassword(email: email, password: password);

      // 2. PANGGIL DI SINI (Setelah login berhasil)
      // Ini akan mengambil token dan menyimpannya ke Firestore
      await FCMService.saveTokenToDatabase();

      // 3. Navigasi ke halaman utama (biasanya pakai Get.offAll atau semacamnya)
      // Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar("Error Login", e.toString());
    }
  }

  void register(String email, String password, String nama) async {
    try {
      // 1. Buat user di Firebase Auth
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Simpan data tambahan ke Firestore
      await firestore.collection('users').doc(userCredential.user!.uid).set({
        'nama': nama,
        'email': email,
        'role': 'pelanggan', // Default untuk pendaftar baru
        'createdAt': DateTime.now().toIso8601String(),
      });

      Get.snackbar("Sukses", "Akun berhasil dibuat!");
    } catch (e) {
      Get.snackbar("Error Register", e.toString());
    }
  }

  void signUp(String email, String password, String nama) async {
    try {
      // 1. Daftarkan di Firebase Auth
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Simpan data tambahan ke Firestore
      await firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'nama': nama,
        'email': email,
        'role': 'pelanggan', // Default untuk pendaftar baru
        'createdAt': DateTime.now().toIso8601String(),
      });

      Get.snackbar("Berhasil", "Akun berhasil dibuat!");
    } catch (e) {
      Get.snackbar("Error Register", e.toString());
    }
  }

  void logout() async => await auth.signOut();
}
