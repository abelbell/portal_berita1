class ApiConfig {
  static const String baseUrl = 'http://192.168.131.65:8000/api';
  static const String fileBaseUrl = 'http://192.168.131.65:8000/api/image';

  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String profile = '$baseUrl/profile';
  static const String berita = '$baseUrl/berita';

  static String beritaDetail(int id) => '$baseUrl/berita/$id';
  static String beritaKomentar(int id) => '$baseUrl/berita/$id/comments';
  static String beritaKategori(String kategori) =>
      '$baseUrl/berita/kategori/$kategori';
}