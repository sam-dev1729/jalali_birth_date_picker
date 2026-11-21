// lib/src/input/jalali_date_input_formatter.dart

import 'package:flutter/services.dart';

import '../core/formatter.dart';

/// ورودی دستی تاریخ شمسی را به قالب `yyyy/MM/dd` تبدیل می‌کند.
///
/// ویژگی‌ها:
/// - ارقام فارسی/عربی را به لاتین نرمال می‌کند و سپس (در صورت
///   `persianDigits: true`) دوباره فارسی نمایش می‌دهد.
/// - هر کاراکتر غیررقمی (حروف، فاصله، `/`، `-`، `.`) حذف می‌شود.
/// - حداکثر ۸ رقم می‌پذیرد و جداکننده را خودکار اضافه می‌کند:
///   `۱۳۷۰` → `۱۳۷۰`، `۱۳۷۰۰۵` → `۱۳۷۰/۰۵`، `۱۳۷۰۰۵۱۲` → `۱۳۷۰/۰۵/۱۲`.
/// - مکان مکان‌نما با شمردن ارقام سمت چپ آن حفظ می‌شود، تا ویرایش وسط
///   رشته پرش ناگهانی نداشته باشد.
class JalaliDateInputFormatter extends TextInputFormatter {
  JalaliDateInputFormatter({
    this.separator = '/',
    this.persianDigits = true,
  }) : assert(separator.isNotEmpty, 'separator cannot be empty');

  /// جداکنندهٔ بین بخش‌ها.
  final String separator;

  /// نمایش ارقام فارسی در فیلد.
  final bool persianDigits;

  /// حداکثر تعداد ارقام (yyyy + MM + dd).
  static const int maxDigits = 8;

  static const List<int> _groupSizes = [4, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = _digitsOf(newValue.text);
    final formatted = _format(digits);

    final rawOffset = newValue.selection.baseOffset;
    final offset = rawOffset < 0
        ? newValue.text.length
        : (rawOffset > newValue.text.length
            ? newValue.text.length
            : rawOffset);
    final digitsBefore = _digitsOf(newValue.text.substring(0, offset)).length;
    final cursor = _cursorAfterDigits(formatted, digitsBefore);

    final text = persianDigits ? toPersianDigits(formatted) : formatted;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
      composing: TextRange.empty,
    );
  }

  String _digitsOf(String input) {
    final buffer = StringBuffer();
    for (final ch in toLatinDigits(input).split('')) {
      final code = ch.codeUnitAt(0);
      if (code >= 48 && code <= 57) {
        if (buffer.length >= maxDigits) break;
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  String _format(String digits) {
    final parts = <String>[];
    var start = 0;
    for (final size in _groupSizes) {
      if (start >= digits.length) break;
      final end =
          start + size > digits.length ? digits.length : start + size;
      parts.add(digits.substring(start, end));
      start = end;
    }
    return parts.join(separator);
  }

  /// مکان‌نما را بعد از [count] رقم در رشتهٔ قالبت‌شده برمی‌گرداند.
  int _cursorAfterDigits(String formatted, int count) {
    if (count <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seen++;
        if (seen == count) return i + 1;
      }
    }
    return formatted.length;
  }
}
