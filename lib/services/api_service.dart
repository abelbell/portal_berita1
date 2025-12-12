import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/berita_model.dart';
import '../models/komentar_model.dart';
import 'auth_service.dart';

class ApiService {
  final AuthService _authService = AuthService();

  /// Header default JSON
  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();

    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  /// =========================================================
  /// 🔹 AMBIL LIST BERITA
  /// =========================================================
  Future<List<BeritaModel>> getBerita() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.berita));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        return data.map((b) {
          return BeritaModel.fromJson(b);
        }).toList();
      }

      return [];
    } catch (e) {
      print('Error getBerita: $e');
      return [];
    }
  }

  /// =========================================================
  /// 🔹 AMBIL DETAIL BERITA
  /// =========================================================
  Future<BeritaModel?> getBeritaDetail(int id) async {
    try {
      final response =
          await http.get(Uri.parse(ApiConfig.beritaDetail(id)));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['gambar'] != null) {
          data['gambar'] = "${data['gambar']}";
        }

        return BeritaModel.fromJson(data);
      }

      return null;
    } catch (e) {
      print('Error getBeritaDetail: $e');
      return null;
    }
  }

  /// =========================================================
  /// 🔹 CREATE BERITA (Tambah berita)
  /// =========================================================
  Future<Map<String, dynamic>> createBerita({
    required String judul,
    required String isi,
    File? gambarFile, // Menerima File untuk non-Web
    Uint8List? gambarBytes, // Menerima Byte untuk Web
  }) async {
    try {
      final token = await _authService.getToken();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.berita),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.fields['judul'] = judul;
      request.fields['isi'] = isi;

      // Logika Lintas Platform untuk Gambar
      if (gambarFile != null) {
        // 1. NON-WEB (Mobile/Desktop): Menggunakan File Path
        request.files.add(
          await http.MultipartFile.fromPath(
            'gambar',
            gambarFile.path,
          ),
        );
      } else if (gambarBytes != null) {
        // 2. WEB: Menggunakan Data Byte (Uint8List)
        request.files.add(
          http.MultipartFile.fromBytes(
            'gambar',
            gambarBytes,
            filename: 'upload_image.jpg', // Berikan nama file default
            // Optional: Sesuaikan Content-Type jika Anda tahu tipe gambarnya
            // contentType: MediaType('image', 'jpeg'), 
          ),
        );
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        final data = jsonDecode(respStr);
        return {
          'success': true,
          'berita': BeritaModel.fromJson(data),
        };
      }

      return {
        'success': false,
        'message': 'Gagal membuat berita: $respStr'
      };
    } catch (e) {
      print('Error createBerita: $e');
      return {
        'success': false,
        'message': 'Error createBerita: $e'
      };
    }
  }

  /// =========================================================
  /// 🔹 AMBIL KOMENTAR
  /// =========================================================
  Future<List<KomentarModel>> getKomentar(int beritaId) async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse(ApiConfig.beritaKomentar(beritaId)),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        return data.map((k) => KomentarModel.fromJson(k)).toList();
      }

      return [];
    } catch (e) {
      print('Error getKomentar: $e');
      return [];
    }
  }

  /// =========================================================
  /// 🔹 TAMBAH KOMENTAR
  /// =========================================================
  Future<Map<String, dynamic>> addKomentar(
      int beritaId, String isiKomentar) async {
    try {
      final headers = await _getHeaders();

      final body = jsonEncode({
        'isi_komentar': isiKomentar,
      });

      final response = await http.post(
        Uri.parse(ApiConfig.beritaKomentar(beritaId)),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);

        return {
          'success': true,
          'komentar': KomentarModel.fromJson(data),
        };
      }
      print('Failed to add komentar: ${response.body}');
      return {
        'success': false,
        'message': 'Gagal menambah komentar',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}
