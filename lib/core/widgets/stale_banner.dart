import 'package:flutter/material.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt});

  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Offline: showing results saved ${_age(savedAt)}.',
        style: TextStyle(color: colors.onTertiaryContainer),
      ),
    );
  }

  String _age(DateTime? savedAt) {
    if (savedAt == null) return 'earlier';
    final age = DateTime.now().difference(savedAt);
    if (age.inMinutes < 1) return 'just now';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    if (age.inDays < 1) return '${age.inHours} h ago';
    return '${age.inDays} d ago';
  }
}
