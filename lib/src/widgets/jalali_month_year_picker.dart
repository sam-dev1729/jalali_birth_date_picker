// lib/src/widgets/jalali_month_year_picker.dart

import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatter.dart';
import '../models/jalali.dart';
import '../theme/jalali_date_picker_theme.dart';

/// انتخابگر ماه و سال شمسی (بدون روز).
///
/// برای پرش سریع در تقویم طراحی شده است: در فرم ثبت‌نام، کاربر باید بتواند
/// چند دهه به عقب برود، ولی ناوبری ماه‌به‌ماه با فلش‌ها غیرعملی است.
///
/// مقدار خروجی [onChanged] همیشه روز اول ماه انتخاب‌شده است
/// (`Jalali(year, month, 1)`).
class JalaliMonthYearPicker extends StatefulWidget {
  const JalaliMonthYearPicker({
    super.key,
    required this.onChanged,
    this.selectedMonth,
    this.firstYear,
    this.lastYear,
    this.usePersianDigits = true,
    this.theme,
    this.today,
    this.cellHeight = 44,
  });

  /// با انتخاب هر ماه فراخوانی می‌شود.
  final ValueChanged<Jalali> onChanged;

  /// ماه/سال انتخاب‌شدهٔ اولیه (پیش‌فرض: [today]).
  final Jalali? selectedMonth;

  /// اولین سال قابل انتخاب (پیش‌فرض: ۱۰۰ سال قبل از [today]).
  final int? firstYear;

  /// آخرین سال قابل انتخاب (پیش‌فرض: سال [today]).
  final int? lastYear;

  final bool usePersianDigits;
  final JalaliDatePickerTheme? theme;
  final Jalali? today;

  /// ارتفاع هر خانهٔ ماه.
  final double cellHeight;

  @override
  State<JalaliMonthYearPicker> createState() => _JalaliMonthYearPickerState();
}

class _JalaliMonthYearPickerState extends State<JalaliMonthYearPicker> {
  late int _year;
  late int _month;
  late int _firstYear;
  late int _lastYear;

  Jalali get _today => widget.today ?? Jalali.now();

  @override
  void initState() {
    super.initState();
    _firstYear = widget.firstYear ?? _today.year - 100;
    _lastYear = widget.lastYear ?? _today.year;
    if (_firstYear > _lastYear) {
      final tmp = _firstYear;
      _firstYear = _lastYear;
      _lastYear = tmp;
    }

    final initial = widget.selectedMonth ?? _today;
    _year = initial.year < _firstYear
        ? _firstYear
        : (initial.year > _lastYear ? _lastYear : initial.year);
    _month = initial.month;
  }

  void _changeYear(int delta) {
    final next = _year + delta;
    if (next < _firstYear || next > _lastYear) return;
    setState(() => _year = next);
  }

  void _selectMonth(int month) {
    setState(() => _month = month);
    widget.onChanged(Jalali(_year, month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final t = JalaliDatePickerTheme.of(context).merge(widget.theme);
    final yearText = widget.usePersianDigits
        ? toPersianDigits(_year.toString())
        : _year.toString();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_right, color: t.navigationIconColor),
                onPressed: _year > _firstYear ? () => _changeYear(-1) : null,
                tooltip: 'سال قبل',
              ),
              Text(yearText, style: t.monthYearTextStyle),
              IconButton(
                icon: Icon(Icons.chevron_left, color: t.navigationIconColor),
                onPressed: _year < _lastYear ? () => _changeYear(1) : null,
                tooltip: 'سال بعد',
              ),
            ],
          ),
          for (var row = 0; row < 4; row++)
            Row(
              children: [
                for (var col = 0; col < 3; col++)
                  _buildMonthCell(row * 3 + col + 1, t),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMonthCell(int month, JalaliDatePickerTheme t) {
    final isSelected = month == _month;
    final isCurrentMonth = _year == _today.year && month == _today.month;
    final primary = t.selectedDayColor ?? Theme.of(context).colorScheme.primary;
    final onPrimary =
        t.selectedDayTextColor ?? Theme.of(context).colorScheme.onPrimary;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: isSelected ? primary : Colors.transparent,
          borderRadius: t.borderRadius,
          child: InkWell(
            borderRadius: t.borderRadius,
            onTap: () => _selectMonth(month),
            child: Container(
              height: widget.cellHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: isCurrentMonth && !isSelected
                    ? Border.all(color: t.todayBorderColor ?? primary)
                    : null,
                borderRadius: t.borderRadius,
              ),
              child: Text(
                jalaliMonthNames[month - 1],
                style: (isSelected
                        ? (t.selectedDayTextStyle ??
                            (t.dayTextStyle ?? const TextStyle()))
                        : (t.dayTextStyle ?? const TextStyle()))
                    .copyWith(
                  color: isSelected ? onPrimary : null,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// نمایش [JalaliMonthYearPicker] در دیالوگ.
///
/// خروجی: روز اول ماه انتخاب‌شده، یا `null` در صورت انصراف.
Future<Jalali?> showJalaliMonthYearPicker({
  required BuildContext context,
  Jalali? initialMonth,
  int? firstYear,
  int? lastYear,
  bool usePersianDigits = true,
  JalaliDatePickerTheme? theme,
  Jalali? today,
}) {
  Jalali? result;
  return showDialog<Jalali>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JalaliMonthYearPicker(
                selectedMonth: initialMonth,
                firstYear: firstYear,
                lastYear: lastYear,
                usePersianDigits: usePersianDigits,
                theme: theme,
                today: today,
                onChanged: (month) => setState(() => result = month),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('انصراف'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed:
                        result == null ? null : () => Navigator.of(ctx).pop(result),
                    child: const Text('تایید'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
