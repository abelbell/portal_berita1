// File: komentar_model.dart
import 'user_model.dart';

class KomentarModel {
  final int id;
  final int userId;
  final int beritaId;
  final String isiKomentar;
  final DateTime createdAt;
  final UserModel? user;

  KomentarModel({
    required this.id,
    required this.userId,
    required this.beritaId,
    required this.isiKomentar,
    required this.createdAt,
    this.user,
  });

  factory KomentarModel.fromJson(Map json) {
    // 🔥 FIX: Menambahkan penanganan null untuk semua properti non-nullable.
    // Untuk int, menggunakan ?? 0 sebagai fallback.
    // Untuk string, menggunakan ?? '' sebagai fallback.
    // Untuk DateTime.parse, memastikan input string tidak null, jika null, menggunakan DateTime.now() sebagai fallback.

    final createdAtString = json['created_at'] as String?;

    return KomentarModel(
      // FIX 1 (Integer): Menggunakan as int? ?? 0
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      beritaId: json['berita_id'] as int? ?? 0,
      
      // FIX 2 (String): Menggunakan as String? ?? ''
      isiKomentar: json['isi_komentar'] as String? ?? '',
      
      // FIX 3 (DateTime): Memeriksa null sebelum memanggil DateTime.parse
      createdAt: createdAtString != null
          ? DateTime.parse(createdAtString)
          : DateTime.now(),
          
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}