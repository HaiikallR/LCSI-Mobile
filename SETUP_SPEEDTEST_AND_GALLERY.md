# Speedtest & Download/Gallery Saver Integration Guide

Panduan lengkap untuk mengintegrasikan fitur Speedtest dan Download/Gallery Saver ke aplikasi Flutter Anda.

## 📦 Packages yang Ditambahkan

```yaml
# Speedtest & Connectivity
http: ^1.1.0
connectivity_plus: ^5.0.2

# Download & Image Gallery Saver
gal: ^2.2.0
dio: ^5.3.1
```

## 🚀 Fitur yang Disediakan

### 1. Speedtest Service
- **Download Speed Test**: Mengukur kecepatan download dalam Mbps
- **Upload Speed Test**: Mengukur kecepatan upload dalam Mbps
- **Latency (Ping)**: Mengukur latensi koneksi dalam ms
- **Connection Type Detection**: Mendeteksi tipe koneksi (WiFi, Mobile, Ethernet, dll)
- **Progress Callback**: Monitoring progress test secara real-time

### 2. Download & Gallery Saver
- **Single Image Download**: Download dan simpan 1 gambar ke gallery
- **Batch Download**: Download multiple images sekaligus
- **File Download**: Download file apapun (PDF, document, dll)
- **Progress Tracking**: Monitoring progress download
- **Permission Handling**: Otomatis manage permission akses storage

## 📋 File-File yang Ditambahkan

### Services
- `lib/services/speedtest_service.dart` - Speedtest logic
- `lib/services/download_gallery_service.dart` - Download & gallery logic

### Controllers
- `lib/controllers/speedtest_controller.dart` - GetX controller untuk speedtest
- `lib/controllers/download_gallery_controller.dart` - GetX controller untuk download

### Widgets
- `lib/widgets/speedtest_widget.dart` - UI widget untuk speedtest
- `lib/widgets/download_gallery_widget.dart` - UI widget untuk download

### Documentation
- `lib/USAGE_EXAMPLE.dart` - Contoh penggunaan lengkap
- `SETUP.md` - File ini (setup guide)

## ⚙️ Setup Instructions

### 1. Update pubspec.yaml
Semua dependencies sudah ditambahkan. Jalankan:
```bash
flutter pub get
```

### 2. iOS Configuration

Edit `ios/Runner/Info.plist`:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to save images</string>
<key>NSPhotoLibraryAddOnlyUsageDescription</key>
<string>We need permission to save images to your photo library</string>
</key>
```

### 3. Android Configuration

Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
```

Jika menargetkan Android 13+, edit `android/app/build.gradle.kts`:
```kotlin
android {
    compileSdk 34 // atau lebih tinggi
    defaultConfig {
        targetSdk 34 // atau lebih tinggi
    }
}
```

### 4. Controllers sudah diinject
Controllers sudah diinject di `main.dart`:
```dart
Get.put(SpeedTestController());
Get.put(DownloadGalleryController());
```

## 💻 Cara Menggunakan

### A. Speedtest

#### Cara Simple (Gunakan Widget)
```dart
import 'package:flutter_http/widgets/speedtest_widget.dart';

class MyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SpeedTestWidget(),
    );
  }
}
```

#### Cara Manual (Gunakan Controller)
```dart
final controller = Get.find<SpeedTestController>();

// Jalankan speed test
controller.runSpeedTest();

// Akses hasil
Obx(() => Text('Download: ${controller.downloadSpeed.value} Mbps'));
Obx(() => Text('Upload: ${controller.uploadSpeed.value} Mbps'));
Obx(() => Text('Ping: ${controller.latency.value} ms'));
Obx(() => Text('Status: ${controller.statusMessage.value}'));
```

### B. Download & Save to Gallery

#### Cara Simple (Gunakan Widget)
```dart
import 'package:flutter_http/widgets/download_gallery_widget.dart';

class ImagePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DownloadGalleryWidget(
        imageUrl: 'https://example.com/image.jpg',
        title: 'Beautiful Photo',
        onDownloadComplete: () {
          print('Image saved!');
        },
      ),
    );
  }
}
```

#### Cara Manual (Download Single Image)
```dart
final controller = Get.find<DownloadGalleryController>();

await controller.downloadAndSaveImage(
  'https://example.com/image.jpg',
);

// Monitor progress
Obx(() => Text('${(controller.downloadProgress.value * 100).toStringAsFixed(0)}%'));
Obx(() => Text(controller.statusMessage.value));
```

#### Cara Manual (Download Multiple Images)
```dart
final controller = Get.find<DownloadGalleryController>();

List<String> urls = [
  'https://example.com/img1.jpg',
  'https://example.com/img2.jpg',
  'https://example.com/img3.jpg',
];

await controller.downloadMultipleImages(urls);
```

#### Cara Manual (Download File)
```dart
final controller = Get.find<DownloadGalleryController>();

final filePath = await controller.downloadFile(
  'https://example.com/document.pdf',
  fileName: 'my_document.pdf',
);

if (filePath != null) {
  print('File tersimpan: $filePath');
}
```

## 🎯 Integrasi ke Views yang Sudah Ada

### Contoh: Menambahkan ke Admin View

Edit `lib/views/admin/admin_page.dart`:
```dart
import 'package:flutter_http/widgets/speedtest_widget.dart';

class AdminPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Dashboard')),
      body: ListView(
        children: [
          // Widget existing...
          SpeedTestWidget(), // Tambahkan ini
        ],
      ),
    );
  }
}
```

### Contoh: Menambahkan ke Pelanggan View untuk Download Invoice

Edit `lib/views/pelanggan/invoice_page.dart`:
```dart
import 'package:flutter_http/controllers/download_gallery_controller.dart';

class InvoicePage extends StatelessWidget {
  final String invoiceImageUrl;
  
  @override
  Widget build(BuildContext context) {
    final downloadController = Get.find<DownloadGalleryController>();
    
    return Scaffold(
      appBar: AppBar(title: Text('Invoice')),
      body: Column(
        children: [
          Image.network(invoiceImageUrl),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => downloadController.downloadAndSaveImage(
              invoiceImageUrl,
            ),
            icon: Icon(Icons.download),
            label: Text('Download Invoice'),
          ),
        ],
      ),
    );
  }
}
```

## 🔍 Troubleshooting

### Masalah: "Permission denied"
**Solusi**: 
- Pastikan permissions sudah ditambahkan di AndroidManifest.xml dan Info.plist
- Request runtime permissions dengan permission_handler

### Masalah: "Package not found"
**Solusi**: 
```bash
flutter pub get
flutter clean
flutter pub get
```

### Masalah: Speedtest hasilnya 0
**Solusi**: 
- Pastikan device terkoneksi internet
- Cek connection type dengan `connectivity_plus`
- Gunakan test device yang berbeda

### Masalah: Download gagal
**Solusi**: 
- Pastikan URL image valid dan accessible
- Check storage permission runtime
- Pastikan device punya storage space

## 📚 Referensi Packages

- [http](https://pub.dev/packages/http) - HTTP client
- [connectivity_plus](https://pub.dev/packages/connectivity_plus) - Network connectivity
- [dio](https://pub.dev/packages/dio) - HTTP client dengan progress
- [gal](https://pub.dev/packages/gal) - Gallery saver (replacement image_gallery_saver)
- [permission_handler](https://pub.dev/packages/permission_handler) - Permission management
- [get](https://pub.dev/packages/get) - State management & GetX

## ✅ Checklist Setup

- [ ] ✅ `pubspec.yaml` updated (already done)
- [ ] ✅ Controllers injected in `main.dart` (already done)
- [ ] iOS Info.plist dikonfigurasi
- [ ] Android AndroidManifest.xml dikonfigurasi
- [ ] `flutter pub get` dijalankan
- [ ] App siap untuk build

## 🎉 Selesai!

Fitur speedtest dan download gallery saver sudah siap digunakan dalam aplikasi Anda!

Untuk pertanyaan atau troubleshooting, referensikan ke `USAGE_EXAMPLE.dart` atau dokumentasi package resmi.
