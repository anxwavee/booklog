import 'package:flutter/material.dart';

import '../models/diary_entry.dart';

class StarRatingField extends FormField<double?> {
  StarRatingField({
    super.key,
    super.initialValue,
    super.validator,
    required ValueChanged<double?> onChanged,
  }) : super(
         builder: (field) {
           void pick(double? value) {
             field.didChange(value);
             onChanged(value);
           }

           final theme = Theme.of(field.context);
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text('Rating', style: theme.textTheme.bodySmall),
               Wrap(
                 crossAxisAlignment: WrapCrossAlignment.center,
                 children: [
                   for (var star = 1; star <= 5; star++)
                     IconButton(
                       tooltip: '$star stars',
                       onPressed: () => pick(nextRating(field.value, star)),
                       icon: Icon(
                         iconFor(field.value, star),
                         color: Colors.amber,
                       ),
                     ),
                   if (field.value case final value?) ...[
                     Text(
                       DiaryEntry.formatRating(value),
                       style: theme.textTheme.titleMedium,
                     ),
                     TextButton(
                       onPressed: () => pick(null),
                       child: const Text('Clear'),
                     ),
                   ],
                 ],
               ),
               Text(
                 field.errorText ?? 'Tap a star; tap it again for a half star.',
                 style: theme.textTheme.bodySmall?.copyWith(
                   color: field.hasError ? theme.colorScheme.error : null,
                 ),
               ),
             ],
           );
         },
       );

  static double nextRating(double? current, int star) {
    if (current == star) return star - 0.5;
    return star.toDouble();
  }

  static IconData iconFor(double? rating, int star) {
    final value = rating ?? 0;
    if (value >= star) return Icons.star;
    if (value >= star - 0.5) return Icons.star_half;
    return Icons.star_border;
  }
}
