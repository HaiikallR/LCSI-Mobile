import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:lottie/lottie.dart';
import 'package:get/get.dart';

// ── TAMBAHKAN import ──────────────────────────────
import '../../controllers/pembayaran_controller.dart';
import 'pembayaran_sukses_screen.dart'; // Pastikan path ini sesuai dengan struktur foldermu

class UploadBuktiScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const UploadBuktiScreen({super.key, required this.docId, required this.data});

  @override
  State<UploadBuktiScreen> createState() => _UploadBuktiScreenState();
}

class _UploadBuktiScreenState extends State<UploadBuktiScreen> {
  File? _image;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // ✅ Hapus semua yang berhubungan Firebase & Google Apps Script:
  // - _scriptUrl dihapus
  // - _namaPelangganTerdeteksi dihapus

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        if (kIsWeb) {
          final Uint8List webImageBytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = webImageBytes;
          });
        } else {
          setState(() {
            _image = File(pickedFile.path);
          });
        }
      }
    } catch (e) {
      _showErrorDialog("Gagal mengambil gambar: $e");
    }
  }

  // ✅ Ganti _processPayment — hanya bagian upload & update ke Laravel API
  Future<void> _processPayment() async {
    if (!_isImageSelected()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan pilih file bukti transfer!")),
      );
      return;
    }

    // Tampilkan loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF3F37C9)),
            SizedBox(height: 15),
            Text("Sedang mengunggah bukti..."),
          ],
        ),
      ),
    );

    try {
      final pembayaranC = Get.find<PembayaranController>();

      // ✅ Upload ke Laravel (Menggantikan Google Apps Script + Firestore lama)
      // Mengambil ID integer dari parameter widget.data['id']
      final berhasil = await pembayaranC.uploadBukti(
        idTagihan: widget.data['id'] as int,
        file: kIsWeb ? null : _image, // Handle jika mobile
        webFile: kIsWeb ? _webImage : null, // Handle jika web testing
        metodeBayar: 'Transfer Bank',
        keterangan: null,
      );

      if (!mounted) return;
      Navigator.pop(context); // Tutup loading dialog

      if (berhasil) {
        // ✅ Pindah ke halaman sukses jika response API bernilai true
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const PembayaranSuksesScreen(),
          ),
        );
      } else {
        _showErrorDialog('Gagal mengunggah bukti. Silakan coba lagi.');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Pastikan dialog tertutup saat catch error
      _showErrorDialog('Terjadi kesalahan: $e');
    }
  }

  // ── Method Firebase & Parse Response Lama DIHAPUS ──
  // - _parseFinalResponse() TELAH DIHAPUS

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text("Konfirmasi Gagal"),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Color(0xFF3F37C9))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3F37C9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Kirim Bukti Transfer",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: MediaQuery.of(context).size.height * 0.3,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white30, width: 2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: _getImageWidget(),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(30),
                      child: _buildUploadForm(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  bool _isImageSelected() => kIsWeb ? _webImage != null : _image != null;

  Widget _getImageWidget() {
    if (kIsWeb && _webImage != null) {
      return Image.memory(_webImage!, fit: BoxFit.contain);
    }
    if (!kIsWeb && _image != null) {
      return Image.file(_image!, fit: BoxFit.contain);
    }
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_upload_outlined, color: Colors.white, size: 50),
        SizedBox(height: 10),
        Text(
          "Belum ada foto terpilih",
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Detail Tagihan",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        _buildDetailRow("Bulan Tagihan", widget.data['bulan'] ?? '-'),
        _buildDetailRow("Tahun", widget.data['tahun'] ?? '-'),
        _buildDetailRow("Jumlah Uang", "Rp ${widget.data['jumlah'] ?? '0'}"),
        const Divider(height: 30),
        const Text(
          "Pilih Metode Unggah",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text("Kamera"),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.image_outlined),
                label: const Text("Galeri"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 35),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F37C9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 2,
            ),
            onPressed: _isImageSelected() ? _processPayment : null,
            child: const Text(
              "KIRIM KONFIRMASI",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
