import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class AdminDashboard extends StatelessWidget {
  final TextEditingController uidController = TextEditingController();
  final TextEditingController bulanController = TextEditingController();
  final TextEditingController jumlahController = TextEditingController();
  final AuthController authController = Get.find();

  // Fungsi untuk simpan tagihan ke Firestore
  void tambahTagihan() async {
    if (uidController.text.isEmpty ||
        bulanController.text.isEmpty ||
        jumlahController.text.isEmpty) {
      Get.snackbar("Error", "Semua kolom harus diisi!");
      return;
    }

    await FirebaseFirestore.instance.collection('tagihan').add({
      'uid': uidController.text,
      'bulan': bulanController.text,
      'jumlah': int.parse(jumlahController.text),
      'status': 'Belum Dibayar',
      'createdAt': FieldValue.serverTimestamp(),
    });

    Get.back(); // Tutup dialog
    Get.snackbar("Sukses", "Tagihan berhasil ditambahkan!");

    // Bersihkan field
    uidController.clear();
    bulanController.clear();
    jumlahController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Panel Admin RT/RW"),
        actions: [
          IconButton(
            onPressed: () => Get.find<AuthController>().logout(),
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: Icon(Icons.add),
        tooltip: "Tambah Tagihan",
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tagihan')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());
          var docs = snapshot.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: Icon(Icons.receipt_long),
                title: Text("User UID: ${data['uid']}"),
                subtitle: Text("${data['bulan']} - Rp ${data['jumlah']}"),
                trailing: Text(
                  data['status'],
                  style: TextStyle(color: Colors.red),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Tampilan Dialog Form
  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Tambah Tagihan Baru"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: uidController,
              decoration: InputDecoration(labelText: "Masukkan UID Warga"),
            ),
            TextField(
              controller: bulanController,
              decoration: InputDecoration(
                labelText: "Bulan (Contoh: Maret 2026)",
              ),
            ),
            TextField(
              controller: jumlahController,
              decoration: InputDecoration(labelText: "Jumlah (Rp)"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("Batal")),
          ElevatedButton(onPressed: tambahTagihan, child: Text("Simpan")),
        ],
      ),
    );
  }
}
