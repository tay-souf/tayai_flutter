class ApiConstants {
  // Live Server Backend
  static const String baseUrl = 'https://tayai.pline.site';

  // Localhost (Android Emulator)
  // static const String baseUrl = 'http://127.0.0.1:8000';
  
  // Localhost (Windows App)
  // static const String baseUrl = 'http://127.0.0.1:8000';

  /// The base API URL endpoint
  static const String apiUrl = '$baseUrl/api';

  /// Helper to get full API URL for a specific endpoint
  static String getEndpoint(String path) {
    if (path.startsWith('/')) {
      return '$apiUrl$path';
    }
    return '$apiUrl/$path';
  }
}
