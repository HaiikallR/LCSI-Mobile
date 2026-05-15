// lib/models/faq_model.dart

class FaqModel {
  final int id;
  final String pertanyaan;
  final String jawaban;
  final String kategori;
  final DateTime? createdAt;

  FaqModel({
    required this.id,
    required this.pertanyaan,
    required this.jawaban,
    required this.kategori,
    this.createdAt,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: json['id'] ?? 0,
      pertanyaan: json['pertanyaan'] ?? '',
      jawaban: json['jawaban'] ?? 'tidak ada jawaban',
      kategori: json['kategori'] ?? 'umum',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
