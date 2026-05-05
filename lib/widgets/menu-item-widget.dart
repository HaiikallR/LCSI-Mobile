import 'package:flutter/material.dart';

class MenuItemWidget extends StatelessWidget {
  // 1. Definisikan Parameter yang ingin dikustomisasi
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap; // Untuk fungsi klik

  // 2. Buat Constructor
  const MenuItemWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // 1. Kurangi margin bawah dari 20 ke 10 atau 12
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          15,
        ), // Radius lebih kecil agar proporsional
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              0.1,
            ), // Shadow lebih tipis agar tidak 'berat'
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            // 2. Kurangi padding dalam dari 15 ke 10
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // 3. Perkecil ukuran Icon Container
                Container(
                  padding: const EdgeInsets.all(8), // Dari 12 ke 8
                  decoration: BoxDecoration(
                    color: const Color(0xFF007BFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ), // Dari 28 ke 20
                ),
                const SizedBox(width: 12),
                // Bagian Teks
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize:
                        MainAxisSize.min, // Memaksa kolom seukuran teks saja
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize:
                              14, // Dari 18 ke 14 (Sangat menghemat ruang)
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11, // Dari 12 ke 11
                          color: Colors.grey,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                // Tambahkan icon panah kecil (opsional) agar terlihat lebih seperti menu
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
