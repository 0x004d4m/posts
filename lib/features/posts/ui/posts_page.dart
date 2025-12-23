import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/posts_api_service.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/debouncer.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/ui/login_page.dart';
import 'widgets/post_card.dart';
import 'widgets/loading_view.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_view.dart';

/// Enum to represent different states of the posts page
enum PostsPageState {
  initial,
  loading,
  success,
  error,
  empty,
}

/// Main posts page
/// Displays search bar, posts list, and load more button
/// Uses StatefulWidget with setState instead of state management
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  final PostsApiService _apiService = PostsApiService();
  
  // State variables
  PostsPageState _state = PostsPageState.initial;
  List<Post> _posts = [];
  bool _hasMore = false;
  bool _isLoadingMore = false;
  String? _currentSearchQuery;
  String? _errorMessage;
  int _currentPage = 1;
  
  @override
  void initState() {
    super.initState();
    // Load initial posts
    _load();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }
  
  /// Load initial posts (page 1)
  /// Resets pagination and search
  Future<void> _load() async {
    setState(() {
      _state = PostsPageState.loading;
      _currentPage = 1;
      _currentSearchQuery = null;
    });
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
      );
      
      setState(() {
        if (response.posts.isEmpty) {
          _state = PostsPageState.empty;
          _posts = [];
        } else {
          _state = PostsPageState.success;
          _posts = response.posts;
          _hasMore = response.hasMore;
        }
      });
    } catch (e) {
      setState(() {
        _state = PostsPageState.error;
        _errorMessage = e.toString();
      });
    }
  }
  
  /// Search posts with query
  /// Resets to page 1 and replaces current list
  Future<void> _search(String query) async {
    // If query is empty, just load normally
    if (query.trim().isEmpty) {
      await _load();
      return;
    }
    
    setState(() {
      _state = PostsPageState.loading;
      _currentPage = 1;
      _currentSearchQuery = query.trim();
    });
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      setState(() {
        if (response.posts.isEmpty) {
          _state = PostsPageState.empty;
          _posts = [];
        } else {
          _state = PostsPageState.success;
          _posts = response.posts;
          _hasMore = response.hasMore;
        }
      });
    } catch (e) {
      setState(() {
        _state = PostsPageState.error;
        _errorMessage = e.toString();
      });
    }
  }
  
  /// Load more posts (next page)
  /// Appends to existing list
  /// Does nothing if already loading or no more pages
  Future<void> _loadMore() async {
    // Don't load if already loading more or no more pages or not in success state
    if (_isLoadingMore || !_hasMore || _state != PostsPageState.success) {
      return;
    }
    
    setState(() {
      _isLoadingMore = true;
    });
    
    try {
      _currentPage++;
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      // Append new posts to existing list
      setState(() {
        _posts = [..._posts, ...response.posts];
        _hasMore = response.hasMore;
        _isLoadingMore = false;
      });
    } catch (e) {
      // On error, revert to previous state (keep existing posts)
      // Show error via snackbar in UI instead of blocking
      setState(() {
        _isLoadingMore = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load more posts: ${e.toString()}'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _loadMore(),
            ),
          ),
        );
      }
    }
  }
  
  /// Retry loading after error
  /// Reloads current page with current search query
  Future<void> _retry() async {
    if (_currentSearchQuery != null) {
      await _search(_currentSearchQuery!);
    } else {
      await _load();
    }
  }
  
  void _onSearchChanged(String query) {
    // Debounce search to avoid too many API calls
    _debouncer.call(() {
      _search(query);
    });
  }
  
  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    
    if (shouldLogout == true && mounted) {
      await AuthService.instance.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _load();
                            },
                          )
                        : const SizedBox.shrink();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          // Posts list
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBody() {
    switch (_state) {
      case PostsPageState.loading:
        return const LoadingView();
      
      case PostsPageState.error:
        return ErrorView(
          message: _errorMessage ?? 'An error occurred',
          onRetry: _retry,
        );
      
      case PostsPageState.empty:
        return EmptyView(searchQuery: _currentSearchQuery);
      
      case PostsPageState.success:
        if (_posts.isEmpty) {
          return EmptyView(searchQuery: _currentSearchQuery);
        }
        
        return Column(
          children: [
            // Posts list
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (_currentSearchQuery != null) {
                    await _search(_currentSearchQuery!);
                  } else {
                    await _load();
                  }
                },
                child: ListView.builder(
                  itemCount: _posts.length,
                  itemBuilder: (context, index) {
                    return PostCard(post: _posts[index]);
                  },
                ),
              ),
            ),
            // Load more button
            if (_hasMore)
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoadingMore ? null : _loadMore,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoadingMore
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Load More'),
                  ),
                ),
              ),
          ],
        );
      
      case PostsPageState.initial:
      default:
        return const LoadingView();
    }
  }
}

