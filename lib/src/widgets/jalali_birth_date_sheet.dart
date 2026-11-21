// lib/src/widgets/jalali_birth_date_sheet.dart

import 'package:flutter/material.dart';

import '../models/jalali.dart';
import '../models/jalali_date_result.dart';
import '../theme/jalali_date_picker_theme.dart';
import 'jalali_birth_date_picker.dart';
import 'jalali_date_wheel_picker.dart';

/// نمایش انتخابگر تاریخ تولد در BottomSheet (به‌جای دیالوگ).
///
/// روی موبایل طبیعی‌تر از دیالوگ است و با `useWheelPicker: true` می‌تواند
/// انتخابگر ستونی را هم نشان دهد.
///
/// خروجی: تاریخ انتخاب‌شده، یا `null` در صورت بستن/انصراف.
Future<JalaliDateResult?> showJalaliBirthDateSheet({
  required BuildContext context,
  Jalali? initialDate,
  int minAge = 18,
  int maxAge = 100,
  bool usePersianDigits = true,
  JalaliDatePickerTheme? theme,
  Jalali? today,
  bool useWheelPicker = false,
  String title = 'تاریخ تولد',
  String confirmLabel = 'تایید',
  String cancelLabel = 'انصراف',
  double wheelItemExtent = 40,
  double wheelHeight = 200,
}) {
  assert(minAge >= 0);
  assert(maxAge >= minAge, 'maxAge must be >= minAge');

  JalaliDateResult? result =
      initialDate == null ? null : JalaliDateResult.fromJalali(initialDate);

  return showModalBottomSheet<JalaliDateResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: cancelLabel,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (useWheelPicker)
                  JalaliDateWheelPicker(
                    initialDate: initialDate,
                    minAge: minAge,
                    maxAge: maxAge,
                    usePersianDigits: usePersianDigits,
                    theme: theme,
                    today: today,
                    itemExtent: wheelItemExtent,
                    height: wheelHeight,
                    emitInitialValue: true,
                    onChanged: (r) => setState(() => result = r),
                  )
                else
                  JalaliBirthDatePicker(
                    initialDate: initialDate,
                    minAge: minAge,
                    maxAge: maxAge,
                    usePersianDigits: usePersianDigits,
                    theme: theme,
                    today: today,
                    onChanged: (r) => setState(() => result = r),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(cancelLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: result == null
                            ? null
                            : () => Navigator.of(ctx).pop(result),
                        child: Text(confirmLabel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
