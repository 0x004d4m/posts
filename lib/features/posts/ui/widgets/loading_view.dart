import 'package:flutter/material.dart';

/// Loading indicator widget
/// Shows a centered circular progress indicator
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

