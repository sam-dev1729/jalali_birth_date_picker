// lib/src/widgets/jalali_birth_date_card.dart

import 'package:flutter/material.dart';

import '../core/formatter.dart';
import '../models/jalali.dart';
import '../models/jalali_date_result.dart';
import 'jalali_age_label.dart';

/// کارت خلاصهٔ تاریخ تولد: تاریخ، سن و دکمهٔ ویرایش.
///
/// برای صفحهٔ پروفایل یا بازبینی اطلاعات قبل از ثبت مناسب است. اگر
/// [value] هنوز انتخاب نشده باشد، [emptyText] و دکمهٔ «انتخاب» نشان داده
/// می‌شود.
///
/// مثال:
/// ```dart
/// JalaliBirthDateCard(
///   value: _birthDate,
///   onEdit: () async {
///     final picked = await showJalaliBirthDatePicker(context: context);
///     if (picked != null) setState(() => _birthDate = picked);
///   },
/// )
/// ```
class JalaliBirthDateCard extends StatelessWidget {
  const JalaliBirthDateCard({
    super.key,
    this.value,
    this.title = 'تاریخ تولد',
    this.emptyText = 'انتخاب نشده',
    this.dateFormat = 'yyyy/MM/dd',
    this.usePersianDigits = true,
    this.showAge = true,
    this.today,
    this.onEdit,
    this.editLabel = 'ویرایش',
    this.emptyLabel = 'انتخاب',
    this.elevation = 1,
    this.margin = EdgeInsets.zero,
    this.backgroundColor,
  });

  final JalaliDateResult? value;
  final String title;
  final String emptyText;
  final String dateFormat;
  final bool usePersianDigits;
  final bool showAge;
  final Jalali? today;

  /// با لمس کارت یا دکمهٔ ویرایش فراخوانی می‌شود.
  final VoidCallback? onEdit;

  /// متن دکمه وقتی تاریخ وجود دارد.
  final String editLabel;

  /// متن دکمه وقتی تاریخ وجود ندارد.
  final String emptyLabel;

  final double elevation;
  final EdgeInsetsGeometry margin;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasValue = value != null;

    final dateText = hasValue
        ? formatJalali(
            value!.jalali,
            dateFormat,
            persianDigits: usePersianDigits,
          )
        : emptyText;

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateText,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
                if (hasValue && showAge) ...[
                  const SizedBox(height: 4),
                  JalaliAgeLabel(
                    birthDate: value!.jalali,
                    today: today,
                    usePersianDigits: usePersianDigits,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (onEdit != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(hasValue ? editLabel : emptyLabel),
              ),
            ),
        ],
      ),
    );

    return Card(
      elevation: elevation,
      margin: margin,
      color: backgroundColor,
      child: onEdit == null
          ? body
          : InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(12),
              child: body,
            ),
    );
  }
}
