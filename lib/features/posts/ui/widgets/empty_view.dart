import 'package:flutter/material.dart';

/// Empty state widget
/// Shown when no posts are found
class EmptyView extends StatelessWidget {
  final String? searchQuery;
  
  const EmptyView({super.key, this.searchQuery});
  
  @override
  Widget build(BuildContext context) {
    final message = searchQuery != null
        ? 'No posts found for "$searchQuery"'
        : 'No posts available';
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

