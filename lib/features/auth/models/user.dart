import 'package:equatable/equatable.dart';

/// User model representing an authenticated user
class User extends Equatable {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });
  
  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
    );
  }
  
  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
    };
  }
  
  /// Get full name
  String get fullName => '$firstName $lastName';
  
  @override
  List<Object?> get props => [id, firstName, lastName, email];
}

