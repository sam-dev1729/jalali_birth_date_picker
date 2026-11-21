// lib/src/core/parser.dart

import '../models/jalali.dart';
import 'formatter.dart';

/// استخراج فقط ارقام ورودی کاربر (به‌صورت لاتین و بدون جداکننده).
///
/// ورودی می‌تواند ارقام فارسی (`۱۳۷۰`)، عربی (`١٣٧٠`) یا لاتین داشته باشد و
/// جداکننده‌ها (`/`، `-`، فاصله، `.`) در خروجی حذف می‌شوند.
///
/// این تابع برای تفکیک «ورودی ناقص» از «تاریخ نامعتبر» استفاده می‌شود:
/// کمتر از ۸ رقم یعنی ناقص، ۸ رقم یعنی باید اعتبارسنجی تاریخ انجام شود.
String extractInputDigits(String input) {
  return toLatinDigits(input).replaceAll(RegExp('[^0-9]'), '');
}

/// پارس ورودی دستی تاریخ شمسی.
///
/// قالب پذیرفته‌شده: `yyyyMMdd` با هر جداکننده یا بدون جداکننده.
/// مثال: `۱۳۷۰/۰۵/۱۲`، `1370-05-12`، `۱۳۷۰۰۵۱۲` همه به
/// `Jalali(1370, 5, 12)` تبدیل می‌شوند.
///
/// اگر تعداد ارقام ۸ نباشد یا ترکیب سال/ماه/روز معتبر نباشد (مثل
/// `1402/12/30` در سال غیرکبیسه) `null` برمی‌گرداند و استثنا پرتاب نمی‌کند.
Jalali? parseJalaliInput(String input) {
  final digits = extractInputDigits(input);
  if (digits.length != 8) return null;

  final year = int.parse(digits.substring(0, 4));
  final month = int.parse(digits.substring(4, 6));
  final day = int.parse(digits.substring(6, 8));

  try {
    return Jalali(year, month, day);
  } on RangeError {
    return null;
  }
}
