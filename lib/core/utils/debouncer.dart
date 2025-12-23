import 'dart:async';
import 'package:flutter/foundation.dart';

/// Debouncer utility class
/// Delays execution of a function until after a specified delay
/// Useful for search input to avoid making too many API calls
class Debouncer {
  final Duration delay;
  VoidCallback? _callback;
  Timer? _timer;
  
  Debouncer({this.delay = const Duration(milliseconds: 500)});
  
  /// Call the debounced function
  /// If called again before delay expires, cancels previous call
  void call(VoidCallback callback) {
    _callback = callback;
    _timer?.cancel();
    _timer = Timer(delay, () {
      _callback?.call();
      _callback = null;
    });
  }
  
  /// Cancel any pending debounced call
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _callback = null;
  }
  
  /// Dispose resources
  void dispose() {
    cancel();
  }
}

