import 'package:equatable/equatable.dart';

/// Post model representing a blog post
/// Parsed from API response JSON
class Post extends Equatable {
  final int id;
  final String title;
  final String description;
  final String? image;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const Post({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    required this.createdAt,
    required this.updatedAt,
  });
  
  /// Create Post from JSON
  /// Handles ISO date string parsing
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      image: json['image'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  
  /// Convert Post to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
  
  /// Format date as YYYY-MM-DD
  String get formattedDate {
    final year = createdAt.year.toString();
    final month = createdAt.month.toString().padLeft(2, '0');
    final day = createdAt.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
  
  @override
  List<Object?> get props => [id, title, description, image, createdAt, updatedAt];
}

/// Paginated response model for posts
/// Contains posts list and pagination metadata
class PostsResponse {
  final List<Post> posts;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  
  PostsResponse({
    required this.posts,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });
  
  /// Create PostsResponse from JSON
  factory PostsResponse.fromJson(Map<String, dynamic> json) {
    return PostsResponse(
      posts: (json['data'] as List)
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int,
      lastPage: json['last_page'] as int,
      perPage: json['per_page'] as int,
      total: json['total'] as int,
    );
  }
  
  /// Check if there are more pages available
  bool get hasMore => currentPage < lastPage;
}

