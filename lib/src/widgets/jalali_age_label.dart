// lib/src/widgets/jalali_age_label.dart

import 'package:flutter/material.dart';

import '../core/age.dart';
import '../models/jalali.dart';

/// نمایش سن به‌صورت متن (پیش‌فرض: «۲۳ سال و ۴ ماه»).
///
/// سن هر بار از [birthDate] و [today] محاسبه می‌شود؛ پس اگر روز عوض شود،
/// فقط با یک rebuild مقدار جدید نمایش داده می‌شود.
///
/// اگر [birthDate] بعد از [today] باشد (تاریخ آینده)، به‌جای سن، [emptyText]
/// نمایش داده می‌شود تا ویجت هرگز [ArgumentError] ندهد.
class JalaliAgeLabel extends StatelessWidget {
  const JalaliAgeLabel({
    super.key,
    required this.birthDate,
    this.today,
    this.usePersianDigits = true,
    this.includeDays = false,
    this.prefix,
    this.emptyText = '',
    this.icon,
    this.style,
    this.separator,
  });

  final Jalali birthDate;
  final Jalali? today;
  final bool usePersianDigits;
  final bool includeDays;

  /// متن پیش از سن، مثل `'سن: '`.
  final String? prefix;

  /// متن جایگزین وقتی تاریخ تولد در آینده است.
  final String emptyText;

  final IconData? icon;
  final TextStyle? style;
  final String? separator;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? Theme.of(context).textTheme.bodySmall;
    final reference = today ?? Jalali.now();

    final String text;
    if (birthDate.isAfter(reference)) {
      text = emptyText;
    } else {
      final age = computeAge(birthDate, today: reference);
      text = formatAge(
        age,
        persianDigits: usePersianDigits,
        includeDays: includeDays,
        separator: separator ?? ' و ',
      );
    }

    if (text.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: effectiveStyle?.color),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            '${prefix ?? ''}$text',
            style: effectiveStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
