import 'package:flutter_http/views/admin/dashboard_admin_screen.dart';
import 'package:flutter_http/views/auth/login_screen.dart';
import 'package:flutter_http/views/auth/register_screen.dart';
import 'package:flutter_http/views/pelanggan/dashboard_user_screen.dart';
import 'package:get/get.dart';
import 'package:flutter_http/views/auth/splash_screen.dart';

// Bagian 1: Menyimpan nama rute sebagai konstanta (biar tidak salah ketik)
class AppRoutes {
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const ADMIN = '/admin-dashboard';
  static const USER = '/user-dashboard';
  static const SPLASH = '/splash';
}

// Bagian 2: Daftar pemetaan rute ke halaman
class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.SPLASH, page: () => SplashScreen()),
    GetPage(name: AppRoutes.LOGIN, page: () => LoginPage()),
    GetPage(name: AppRoutes.REGISTER, page: () => RegisterPage()),
    GetPage(name: AppRoutes.ADMIN, page: () => AdminDashboard()),
    GetPage(name: AppRoutes.USER, page: () => UserDashboard()),
  ];
}
