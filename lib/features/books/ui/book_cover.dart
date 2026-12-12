import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.width = 48});

  final Uri? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) return _placeholder(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.network(
        url.toString(),
        width: width,
        height: width * 1.5,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
            frame == null ? _placeholder(context) : child,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: width * 1.5,
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Icon(
        Icons.menu_book_rounded,
        size: width * 0.5,
        color: colors.onSecondaryContainer,
      ),
    );
  }
}
