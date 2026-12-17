
class ApiConfig {
  // API untuk fitur Comments
  static const String commentsBaseUrl =
      'https://dummyjson.com';

  // API untuk fitur Products, Auth, dan Profile
  static const String molaBaseUrl =
      'https://mola.forloop.my.id/api';

  // API Key diambil dari environment saat aplikasi dijalankan.
  static const String molaApiKey =
      String.fromEnvironment('MOLA_API_KEY');
}
