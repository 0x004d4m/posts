/// Custom exception class for API errors
/// Maps HTTP errors to user-friendly messages
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  
  ApiException(this.message, [this.statusCode]);
  
  /// Create ApiException from Dio error
  factory ApiException.fromDioError(dynamic error) {
    if (error.response != null) {
      // Server responded with error status
      final statusCode = error.response.statusCode;
      final data = error.response.data;
      
      // Handle validation errors (422)
      if (statusCode == 422 && data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          // Get first error message
          final firstErrorKey = errors.keys.first;
          final firstErrorMessages = errors[firstErrorKey];
          if (firstErrorMessages is List && firstErrorMessages.isNotEmpty) {
            return ApiException(firstErrorMessages.first.toString(), statusCode);
          }
        }
      }
      
      // Handle other error formats
      String message = 'Server error occurred';
      if (data is Map) {
        message = data['message']?.toString() ?? 
                  data['error']?.toString() ?? 
                  message;
      } else if (data is String) {
        message = data;
      }
      
      return ApiException(message, statusCode);
    } else if (error.request != null) {
      // Request was made but no response received
      return ApiException('No internet connection or server unreachable');
    } else {
      // Something else happened
      return ApiException('An unexpected error occurred');
    }
  }
  
  @override
  String toString() => message;
}

