// lib/src/widgets/jalali_date_wheel_picker.dart

import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/converter.dart';
import '../core/formatter.dart';
import '../models/jalali.dart';
import '../models/jalali_date_result.dart';
import '../theme/jalali_date_picker_theme.dart';

/// انتخابگر ستونی (wheel) تاریخ تولد شمسی.
///
/// سه ستون «سال | ماه | روز» از راست به چپ. برای انتخاب تاریخ تولد مناسب‌تر
/// از گرید است، چون پرش چند دهه‌ای فقط با یک اسکرول انجام می‌شود.
///
/// رفتار:
/// - سال‌ها فقط در بازهٔ سنی [minAge]..[maxAge] نمایش داده می‌شوند.
/// - اگر ترکیب انتخاب‌شده از بازهٔ مجاز بیرون بزند، به نزدیک‌ترین تاریخ مجاز
///   clamp می‌شود و ستون‌ها هم همگام می‌شوند (مثلاً انتخاب ۳۱ در ماه ۳۰ روزه
///   به ۳۰ تبدیل می‌شود).
/// - خروجی یک [JalaliDateResult] است که هم تاریخ شمسی و هم میلادی را دارد.
class JalaliDateWheelPicker extends StatefulWidget {
  const JalaliDateWheelPicker({
    super.key,
    required this.onChanged,
    this.initialDate,
    this.minAge = 18,
    this.maxAge = 100,
    this.usePersianDigits = true,
    this.theme,
    this.today,
    this.itemExtent = 40,
    this.height = 200,
    this.emitInitialValue = false,
  })  : assert(minAge >= 0),
        assert(maxAge >= minAge, 'maxAge must be >= minAge'),
        assert(itemExtent > 0),
        assert(height >= itemExtent);

  /// با هر تغییر مقدار (اسکرول) فراخوانی می‌شود.
  final ValueChanged<JalaliDateResult> onChanged;

  /// تاریخ اولیه. اگر null باشد، حدود ۲۵ سال قبل انتخاب می‌شود.
  final Jalali? initialDate;

  final int minAge;
  final int maxAge;
  final bool usePersianDigits;
  final JalaliDatePickerTheme? theme;
  final Jalali? today;

  /// ارتفاع هر ردیف ستون.
  final double itemExtent;

  /// ارتفاع کل ویجت.
  final double height;

  /// اگر true باشد، بعد از اولین فریم مقدار انتخاب‌شدهٔ فعلی را هم emit
  /// می‌کند؛ برای دیالوگ‌هایی که دکمهٔ «تایید» باید از ابتدا فعال باشد.
  final bool emitInitialValue;

  @override
  State<JalaliDateWheelPicker> createState() => _JalaliDateWheelPickerState();
}

class _JalaliDateWheelPickerState extends State<JalaliDateWheelPicker> {
  late Jalali _selected;
  late int _firstYear;
  late int _lastYear;
  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;

  Jalali get _today => widget.today ?? Jalali.now();
  Jalali get _firstSelectable => _today.addYears(-widget.maxAge);
  Jalali get _lastSelectable => _today.addYears(-widget.minAge);

  @override
  void initState() {
    super.initState();
    _firstYear = _firstSelectable.year;
    _lastYear = _lastSelectable.year;
    _selected = _normalize(widget.initialDate ?? _today.addYears(-25));

    _dayController = FixedExtentScrollController(initialItem: _selected.day - 1);
    _monthController =
        FixedExtentScrollController(initialItem: _selected.month - 1);
    _yearController =
        FixedExtentScrollController(initialItem: _selected.year - _firstYear);

    if (widget.emitInitialValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onChanged(JalaliDateResult.fromJalali(_selected));
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant JalaliDateWheelPicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    final boundsChanged = oldWidget.today != widget.today ||
        oldWidget.minAge != widget.minAge ||
        oldWidget.maxAge != widget.maxAge;
    if (boundsChanged) {
      _firstYear = _firstSelectable.year;
      _lastYear = _lastSelectable.year;
    }

    if (boundsChanged ||
        (widget.initialDate != null &&
            widget.initialDate != oldWidget.initialDate)) {
      _selected = _normalize(widget.initialDate ?? _selected);
      _syncWheels();
    }
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  /// روز را با طول ماه، و کل تاریخ را با بازهٔ سنی هماهنگ می‌کند.
  Jalali _normalize(Jalali date) {
    final maxDay = jalaliMonthLength(date.year, date.month);
    var result = Jalali(
      date.year,
      date.month,
      date.day > maxDay ? maxDay : date.day,
    );
    if (result.isBefore(_firstSelectable)) result = _firstSelectable;
    if (result.isAfter(_lastSelectable)) result = _lastSelectable;
    return result;
  }

  /// ساخت تاریخ از اجزای خام. روز قبل از ساخت با طول ماه clamp می‌شود تا
  /// ترکیب‌هایی مثل «۳۱ تیر» باعث [RangeError] نشوند.
  void _applyParts(int year, int month, int day) {
    final maxDay = jalaliMonthLength(year, month);
    _apply(Jalali(year, month, day > maxDay ? maxDay : day));
  }

  void _apply(Jalali candidate) {
    final next = _normalize(candidate);
    if (next == _selected) return;
    setState(() => _selected = next);
    _syncWheels();
    widget.onChanged(JalaliDateResult.fromJalali(next));
  }

  /// بعد از rebuild، ستون‌ها را روی مقدار جاری تنظیم می‌کند. این کار در
  /// post-frame انجام می‌شود تا وسط چرخهٔ layout/scrool دست نزنیم.
  void _syncWheels() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpTo(_dayController, _selected.day - 1);
      _jumpTo(_monthController, _selected.month - 1);
      _jumpTo(_yearController, _selected.year - _firstYear);
    });
  }

  void _jumpTo(FixedExtentScrollController controller, int index) {
    if (!controller.hasClients) return;
    if (controller.selectedItem != index) controller.jumpToItem(index);
  }

  @override
  Widget build(BuildContext context) {
    final t = JalaliDatePickerTheme.of(context).merge(widget.theme);
    final daysInMonth = _selected.monthLength;
    final yearCount = _lastYear - _firstYear + 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            _selectionBand(t),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: _wheel(
                    controller: _yearController,
                    itemCount: yearCount,
                    selectedIndex: _selected.year - _firstYear,
                    label: (i) => _digits('${_firstYear + i}'),
                    onIndexChanged: (i) => _applyParts(
                      _firstYear + i,
                      _selected.month,
                      _selected.day,
                    ),
                    theme: t,
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: _wheel(
                    controller: _monthController,
                    itemCount: 12,
                    selectedIndex: _selected.month - 1,
                    label: (i) => jalaliMonthNames[i],
                    onIndexChanged: (i) => _applyParts(
                      _selected.year,
                      i + 1,
                      _selected.day,
                    ),
                    theme: t,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: _wheel(
                    controller: _dayController,
                    itemCount: daysInMonth,
                    selectedIndex: _selected.day - 1,
                    label: (i) => _digits('${i + 1}'),
                    onIndexChanged: (i) => _applyParts(
                      _selected.year,
                      _selected.month,
                      i + 1,
                    ),
                    theme: t,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _digits(String value) =>
      widget.usePersianDigits ? toPersianDigits(value) : value;

  Widget _selectionBand(JalaliDatePickerTheme t) {
    final color = (t.selectedDayColor ??
            Theme.of(context).colorScheme.primary)
        .withValues(alpha: 0.10);
    return Positioned(
      left: 8,
      right: 8,
      top: (widget.height - widget.itemExtent) / 2,
      height: widget.itemExtent,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: t.borderRadius,
          ),
        ),
      ),
    );
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedIndex,
    required String Function(int index) label,
    required ValueChanged<int> onIndexChanged,
    required JalaliDatePickerTheme theme,
  }) {
    final selectedStyle = (theme.monthYearTextStyle ?? const TextStyle())
        .copyWith(fontWeight: FontWeight.bold);
    final idleStyle = theme.dayTextStyle ?? const TextStyle();

    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: widget.itemExtent,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 1.6,
      squeeze: 1.0,
      useMagnifier: true,
      magnification: 1.15,
      onSelectedItemChanged: onIndexChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (context, index) {
          return Center(
            child: Text(
              label(index),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: index == selectedIndex ? selectedStyle : idleStyle,
            ),
          );
        },
      ),
    );
  }
}

/// نمایش [JalaliDateWheelPicker] در یک دیالوگ با دکمه‌های «انصراف» و «تایید».
Future<JalaliDateResult?> showJalaliDateWheelPicker({
  required BuildContext context,
  Jalali? initialDate,
  int minAge = 18,
  int maxAge = 100,
  bool usePersianDigits = true,
  JalaliDatePickerTheme? theme,
  Jalali? today,
  double itemExtent = 40,
  double height = 200,
  String title = 'تاریخ تولد',
  String confirmLabel = 'تایید',
  String cancelLabel = 'انصراف',
}) {
  JalaliDateResult? result =
      initialDate == null ? null : JalaliDateResult.fromJalali(initialDate);

  return showDialog<JalaliDateResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 8),
              JalaliDateWheelPicker(
                initialDate: initialDate,
                minAge: minAge,
                maxAge: maxAge,
                usePersianDigits: usePersianDigits,
                theme: theme,
                today: today,
                itemExtent: itemExtent,
                height: height,
                emitInitialValue: true,
                onChanged: (r) => setState(() => result = r),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(cancelLabel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: result == null
                        ? null
                        : () => Navigator.of(ctx).pop(result),
                    child: Text(confirmLabel),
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
