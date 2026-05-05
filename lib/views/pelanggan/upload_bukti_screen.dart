import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:lottie/lottie.dart';

// Pastikan path import ini sesuai dengan folder proyekmu
import 'package:flutter_http/widgets/pending_payment_widget.dart';
import 'package:flutter_http/widgets/success_payment_widget.dart';
import 'package:flutter_http/views/pelanggan/pembayaran_sukses_screen.dart';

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
  String? _namaPelangganTerdeteksi;

  // URL Google Apps Script kamu untuk upload ke Drive
  final String _scriptUrl =
      "https://script.google.com/macros/s/AKfycbwsAfQHdXaRE_AtdXhgprml4vm6PWm3hneRbU38i5IGle_DU88mTno6CirkVu6nuiiK/exec";

  // Fungsi untuk mengambil gambar dari galeri
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() => _webImage = bytes);
      } else {
        setState(() => _image = File(pickedFile.path));
      }
    }
  }

  // Fungsi untuk memproses upload dan update Firestore
  Future<void> _processPayment() async {
    // Validasi pemilihan gambar
    if ((kIsWeb && _webImage == null) || (!kIsWeb && _image == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan pilih file bukti transfer!")),
      );
      return;
    }

    try {
      // Tampilkan Loading Dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 15),
              Text("Sedang mengunggah bukti..."),
            ],
          ),
        ),
      );

      // --- KODE DEBUGGING & PENYIAPAN DATA ---
      String userId = widget.data['idUser']?.toString() ?? "UnknownID";

      // Folder di Drive akan menggunakan Nama Pelanggan (jika terdeteksi) atau ID User
      String folderName = _namaPelangganTerdeteksi ?? userId;

      // Nama file unik agar tidak menimpa file lama
      String fileName =
          'bukti_${userId}_${widget.docId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      print("=== DEBUG: MEMULAI UPLOAD ===");
      print("ID User: $userId");
      print("Folder Tujuan: $folderName");
      print("Nama File: $fileName");

      Uint8List imageBytes = kIsWeb ? _webImage! : await _image!.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      // 1. Kirim ke Google Apps Script
      final response = await http.post(
        Uri.parse(_scriptUrl),
        headers: {"Accept": "application/json"},
        body: jsonEncode({
          "base64": base64Image,
          "type": "image/jpeg",
          "name": fileName,
          "folderName": folderName,
        }),
      );

      print("Status Code Server: ${response.statusCode}");

      // 2. Tangani Redirect (302) Google Script jika terjadi
      if (response.statusCode == 302) {
        String? newUrl = response.headers['location'];
        if (newUrl != null) {
          final newResponse = await http.get(Uri.parse(newUrl));
          await _parseFinalResponse(newResponse.body);
        } else {
          throw "Gagal mendapatkan lokasi pengalihan server.";
        }
      } else if (response.statusCode == 200) {
        await _parseFinalResponse(response.body);
      } else {
        throw "Server Error: ${response.statusCode}";
      }
    } catch (e) {
      print("DEBUG ERROR: $e");
      if (!mounted) return;
      Navigator.pop(context); // Tutup loading
      _showErrorDialog("Terjadi kesalahan: $e");
    }
  }

  Future<void> _parseFinalResponse(String body) async {
    print("DEBUG RESPONSE BODY: $body");

    if (body.contains("<!DOCTYPE html>")) {
      throw "Server mengembalikan HTML. Pastikan Deploy Google Script diset ke 'Anyone'.";
    }

    final Map<String, dynamic> responseData = jsonDecode(body);

    if (responseData['status'] == 'success') {
      String rawUrl =
          responseData['url']; // Link default dari script biasanya link download

      // LOGIKA PERBAIKAN LINK: Mengubah link download menjadi link VIEW
      // Agar di Admin Web terbuka sebagai gambar, bukan didownload
      String finalUrl = rawUrl;
      final regExp = RegExp(r'id=([a-zA-Z0-9_-]+)');
      final match = regExp.firstMatch(rawUrl);

      if (match != null) {
        String fileId = match.group(1)!;
        finalUrl = "https://drive.google.com/file/d/$fileId/view?usp=sharing";
        print("DEBUG: Link diubah ke Mode View: $finalUrl");
      }

      // 3. Update Firestore
      await FirebaseFirestore.instance
          .collection('tagihan')
          .doc(widget.docId)
          .update({
            'status': 'Menunggu Admin',
            'bukti_url': finalUrl,
            'tanggal_bayar': FieldValue.serverTimestamp(),
          });

      print("DEBUG: Firestore Berhasil Diupdate.");

      if (!mounted) return;
      Navigator.pop(context); // Tutup loading dialog

      // Pindah ke halaman sukses
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const PembayaranSuksesScreen()),
      );
    } else {
      throw responseData['message'] ?? "Gagal diproses oleh Google Script.";
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Gagal Unggah"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil status terbaru dari widget.data
    String status = widget.data['status'] ?? 'Belum Bayar';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(status),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3F37C9)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // 1. KONDISI: SEDANG DIVERIFIKASI
                  if (status == 'Menunggu Admin')
                    PendingPaymentWidget(tagihan: widget.data)
                  // 2. KONDISI: SUDAH LUNAS
                  else if (status == 'Sudah Dibayar' || status == 'Lunas')
                    SuccessPaymentWidget(tagihan: widget.data)
                  // 3. KONDISI DEFAULT: FORM UPLOAD (BELUM BAYAR)
                  else
                    _buildUploadForm(),
                ],
              ),
            ),
    );
  }

  // --- HELPER WIDGETS ---

  String _getAppBarTitle(String status) {
    if (status == 'Menunggu Admin') return "Verifikasi Pembayaran";
    if (status == 'Sudah Dibayar' || status == 'Lunas')
      return "Pembayaran Selesai";
    return "Konfirmasi Pembayaran";
  }

  Widget _buildUploadForm() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3F37C9), Color(0xFF4CC9F0)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text(
                "Upload Bukti Transfer",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.white24,
                  child: _getImageWidget(),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text("Pilih Foto dari Galeri"),
                style: ElevatedButton.styleFrom(
                  foregroundColor: const Color(0xFF3F37C9),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // Detail Tagihan
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Ringkasan Tagihan",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(height: 15),
        _buildDetailRow(
          "Nama Pelanggan",
          "${widget.data['nama'] ?? "Unknown"}",
        ),
        _buildDetailRow(
          "Paket Yang Dipilih",
          "${widget.data['paket'] ?? "Unknown"}",
        ),
        _buildDetailRow(
          "Bulan",
          "${widget.data['bulan']} ${widget.data['tahun']}",
        ),
        _buildDetailRow("Total Nominal", "Rp ${widget.data['jumlah']}"),

        const SizedBox(height: 40),

        // Tombol Submit
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isImageSelected()
                  ? const Color(0xFF3F37C9)
                  : Colors.grey[400],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 0,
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

  bool _isImageSelected() => kIsWeb ? _webImage != null : _image != null;

  Widget _getImageWidget() {
    if (kIsWeb && _webImage != null)
      return Image.memory(_webImage!, fit: BoxFit.contain);
    if (!kIsWeb && _image != null)
      return Image.file(_image!, fit: BoxFit.contain);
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
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
