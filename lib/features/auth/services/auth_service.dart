import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user.dart';
import 'auth_api_service.dart';

/// Auth service - manages authentication without state management
/// Replaces AuthCubit functionality using a singleton pattern
class AuthService {
  static AuthService? _instance;
  final AuthApiService _authApiService;
  final TokenStorage _tokenStorage;
  User? _currentUser;
  bool _isAuthenticated = false;
  
  AuthService._internal()
      : _authApiService = AuthApiService(),
        _tokenStorage = TokenStorage();
  
  /// Get singleton instance
  static AuthService get instance {
    _instance ??= AuthService._internal();
    return _instance!;
  }
  
  /// Get current user
  User? get currentUser => _currentUser;
  
  /// Check if user is authenticated
  bool get isAuthenticated => _isAuthenticated;
  
  /// Initialize auth state with stored token and user data
  Future<void> initialize() async {
    final token = await _tokenStorage.getToken();
    final user = await _tokenStorage.getUser();
    
    if (token != null && token.isNotEmpty && user != null) {
      // Restore authentication state
      _updateDioToken(token);
      _currentUser = user;
      _isAuthenticated = true;
    } else {
      // Clear any partial data
      if (token != null) await _tokenStorage.deleteToken();
      _currentUser = null;
      _isAuthenticated = false;
    }
  }
  
  /// Register a new user
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final authResponse = await _authApiService.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    
    // Save token and user data
    await _tokenStorage.saveToken(authResponse.token);
    await _tokenStorage.saveUser(authResponse.user);
    
    // Update Dio client with token
    _updateDioToken(authResponse.token);
    
    _currentUser = authResponse.user;
    _isAuthenticated = true;
  }
  
  /// Login with email and password
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final authResponse = await _authApiService.login(
      email: email,
      password: password,
    );
    
    // Save token and user data
    await _tokenStorage.saveToken(authResponse.token);
    await _tokenStorage.saveUser(authResponse.user);
    
    // Update Dio client with token
    _updateDioToken(authResponse.token);
    
    _currentUser = authResponse.user;
    _isAuthenticated = true;
  }
  
  /// Logout current user
  Future<void> logout() async {
    try {
      await _authApiService.logout();
    } catch (e) {
      // Even if logout fails on server, clear local token
    } finally {
      // Clear token from storage
      await _tokenStorage.deleteToken();
      
      // Remove token from Dio client
      _updateDioToken(null);
      
      _currentUser = null;
      _isAuthenticated = false;
    }
  }
  
  /// Update Dio client with authentication token
  void _updateDioToken(String? token) {
    final dio = DioClient.instance.dio;
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }
}

