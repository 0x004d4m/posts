/// Application configuration
/// Contains base URL and default settings for the app
class AppConfig {
  static const String baseUrl = 'https://flutter.adamsabbah.com';
  
  // Default pagination settings
  static const int defaultPerPage = 10;
  
  // API endpoints
  static const String postsEndpoint = '/api/posts';
  static const String registerEndpoint = '/api/register';
  static const String loginEndpoint = '/api/login';
  static const String logoutEndpoint = '/api/logout';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

