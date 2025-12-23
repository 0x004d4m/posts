import 'user.dart';

/// Authentication response model
/// Contains user data and authentication token
class AuthResponse {
  final User user;
  final String token;
  
  const AuthResponse({
    required this.user,
    required this.token,
  });
  
  /// Create AuthResponse from JSON
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
    );
  }
  
  /// Convert AuthResponse to JSON
  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token,
    };
  }
}

