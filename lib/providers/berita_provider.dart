// File: berita_provider.dart
import 'dart:io'; // Import File
import 'dart:typed_data'; // Import Uint8List
import 'package:flutter/material.dart';
import '../models/berita_model.dart';
import '../models/komentar_model.dart';
import '../services/api_service.dart';

class BeritaProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<BeritaModel> _beritaList = [];
  List<BeritaModel> get beritaList => _beritaList;

  BeritaModel? _selectedBerita;
  BeritaModel? get selectedBerita => _selectedBerita;

  List<KomentarModel> _komentarList = [];
  List<KomentarModel> get komentarList => _komentarList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingCreateBerita = false;
  bool get isLoadingCreateBerita => _isLoadingCreateBerita;

  // ==========================
  // GET BERITA
  // ==========================
  Future<void> fetchBerita() async {
    _isLoading = true;
    notifyListeners();

    try {
      _beritaList = await _apiService.getBerita();
    } catch (e) {
      print("Error fetchBerita: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================
  // CREATE BERITA - FIXED SIGNATURE DAN RETURN TYPE
  // ==========================
  Future<Map<String, dynamic>> createBerita({
    required String judul,
    required String isi,
    // Menerima File untuk non-Web, dan Uint8List untuk Web
    File? gambarFile, 
    Uint8List? gambarBytes,
  }) async {
    _isLoadingCreateBerita = true;
    notifyListeners();

    try {
      final result = await _apiService.createBerita(
        judul: judul,
        isi: isi,
        gambarFile: gambarFile,
        gambarBytes: gambarBytes,
      );

      if (result['success'] == true) {
        await fetchBerita(); 
      }

      return result; 
    } catch (e) {
      print("Error createBerita in Provider: $e");
      return {
        'success': false,
        'message': 'Error createBerita di provider: $e',
      };
    } finally {
      _isLoadingCreateBerita = false;
      notifyListeners();
    }
  }

  // ==========================
  // GET BERITA DETAIL
  // ==========================
  Future<void> fetchBeritaDetail(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedBerita = await _apiService.getBeritaDetail(id);
    } catch (e) {
      print("Error fetchBeritaDetail: $e");
      _selectedBerita = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================
  // GET KOMENTAR
  // ==========================
  Future<void> fetchKomentar(int beritaId) async {
    try {
      _komentarList = await _apiService.getKomentar(beritaId);
      notifyListeners();
    } catch (e) {
      print("Error fetchKomentar: $e");
      _komentarList = [];
      notifyListeners();
    }
  }

  // ==========================
  // ADD KOMENTAR
  // ==========================
  Future<Map<String, dynamic>> addKomentar(int beritaId, String text) async {
    try {
      final result = await _apiService.addKomentar(beritaId, text);
      if (result['success'] == true) {
        await fetchKomentar(beritaId); // refresh komentar
      }
      return result;
    } catch (e) {
      print("Error addKomentar: $e");
      return {
        'success': false,
        'message': 'Error addKomentar: $e',
      };
    }
  }
}