// CONTOH PENGGUNAAN SPEEDTEST DAN DOWNLOAD/GALLERY SAVER
// File ini menunjukkan cara mengintegrasikan kedua fitur ke dalam aplikasi Anda

// ==================== SPEEDTEST EXAMPLE ====================
// Di dalam widget/view Anda, gunakan seperti ini:

/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_http/widgets/speedtest_widget.dart';
import 'package:flutter_http/controllers/speedtest_controller.dart';

class SpeedTestPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Pastikan controller sudah di-inject di main.dart
    final controller = Get.find<SpeedTestController>();
    
    return Scaffold(
      appBar: AppBar(title: Text('Speed Test')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SpeedTestWidget(),
            // Widget lainnya...
          ],
        ),
      ),
    );
  }
}
*/

// ==================== DOWNLOAD & GALLERY EXAMPLE ====================
// Di dalam widget/view Anda untuk image:

/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_http/widgets/download_gallery_widget.dart';
import 'package:flutter_http/controllers/download_gallery_controller.dart';

class ImageDetailPage extends StatelessWidget {
  final String imageUrl = 'https://example.com/image.jpg';
  
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DownloadGalleryController>();
    
    return Scaffold(
      appBar: AppBar(title: Text('Image Detail')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            DownloadGalleryWidget(
              imageUrl: imageUrl,
              title: 'Download this beautiful image',
              onDownloadComplete: () {
                // Callback when download completes
                print('Image downloaded successfully!');
              },
            ),
          ],
        ),
      ),
    );
  }
}
*/

// ==================== ADVANCED USAGE ====================

// 1. DOWNLOAD MULTIPLE IMAGES:
/*
final controller = Get.find<DownloadGalleryController>();

List<String> imageUrls = [
  'https://example.com/image1.jpg',
  'https://example.com/image2.jpg',
  'https://example.com/image3.jpg',
];

await controller.downloadMultipleImages(imageUrls);
*/

// 2. DOWNLOAD FILE (non-image):
/*
final controller = Get.find<DownloadGalleryController>();

final filePath = await controller.downloadFile(
  'https://example.com/document.pdf',
  fileName: 'my_document.pdf',
);

if (filePath != null) {
  print('File saved at: $filePath');
}
*/

// 3. MONITOR SPEEDTEST PROGRESS:
/*
final controller = Get.find<SpeedTestController>();

// Obx untuk reactive updates
Obx(() {
  if (controller.isRunning.value) {
    return Text('Current status: ${controller.statusMessage.value}');
  }
  return Text('Download: ${controller.downloadSpeed.value} Mbps');
});
*/

// ==================== PERMISSIONS NEEDED ====================

// iOS Info.plist (ios/Runner/Info.plist):
/*
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to save images</string>
<key>NSPhotoLibraryAddOnlyUsageDescription</key>
<string>We need permission to save images to your photo library</string>
*/

// Android AndroidManifest.xml (android/app/src/main/AndroidManifest.xml):
/*
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
*/

// ==================== PACKAGE VERSIONS ====================
// Packages yang digunakan:
// - http: ^1.1.0 (untuk speedtest)
// - connectivity_plus: ^5.0.2 (untuk cek tipe koneksi)
// - dio: ^5.3.1 (untuk download dengan progress)
// - gal: ^2.2.0 (untuk save ke gallery)
// - permission_handler: ^11.3.0 (untuk manage permissions)
