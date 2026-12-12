import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/diary_controller.dart';

class DiaryBadgeIcon extends StatelessWidget {
  const DiaryBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    // select instead of watch: this badge rebuilds only when the number of
    // entries changes, not on every loading, filter or error change (R18).
    final count = context.select<DiaryController, int>((c) => c.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.auto_stories_outlined),
    );
  }
}
