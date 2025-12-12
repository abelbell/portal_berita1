import '../config/api_config.dart';
import 'user_model.dart';
import 'komentar_model.dart';

class BeritaModel {
  final int id;
  final int userId;
  final String judul;
  final String konten;
  final String kategori;
  final String? gambar;
  final DateTime createdAt;

  final UserModel? user;
  final List<KomentarModel> komentars;

  BeritaModel({
    required this.id,
    required this.userId,
    required this.judul,
    required this.konten,
    required this.kategori,
    this.gambar,
    required this.createdAt,
    this.user,
    required this.komentars,
  });

  factory BeritaModel.fromJson(Map<String, dynamic> json) {
    return BeritaModel(
      id: json['id'],
      userId: json['user_id'],
      judul: json['judul'],
      konten: json['konten'],
      kategori: json['kategori'] ?? "",

      // --- PENTING: Perbaikan gambar di sini ---
      gambar: json['gambar'] != null
          ? "${ApiConfig.fileBaseUrl}/${json['gambar']}"
          : null,
      // ------------------------------------------

      createdAt: DateTime.parse(json['created_at']),

      // user aman, biar ga error Unknown
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,

      komentars: json['comments'] != null
          ? (json['comments'] as List)
          .map((k) => KomentarModel.fromJson(k))
          .toList()
          : [],
    );
  }
}
