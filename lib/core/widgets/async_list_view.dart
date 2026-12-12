import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'error_view.dart';
import 'loading_view.dart';

class AsyncListView extends StatelessWidget {
  const AsyncListView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isEmpty,
    required this.onRetry,
    required this.empty,
    required this.data,
  });

  final bool isLoading;
  final ApiException? error;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget empty;
  final Widget data;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    if (!isEmpty) return data;
    if (isLoading) return _scrollable(const LoadingView());
    if (error != null) {
      return _scrollable(ErrorView(error: error, onRetry: onRetry));
    }
    return _scrollable(empty);
  }

  Widget _scrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: constraints.maxHeight, child: child)],
      ),
    );
  }
}
