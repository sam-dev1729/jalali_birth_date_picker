// lib/src/core/age.dart

import '../models/jalali.dart';
import 'formatter.dart';

/// فاصلهٔ دو تاریخ شمسی بر حسب روز.
///
/// اگر [to] بعد از [from] باشد مقدار مثبت، اگر قبل باشد منفی و برای دو
/// تاریخ یکسان صفر است. محاسبه روی تقویم میلادی (UTC) انجام می‌شود تا
/// تغییر ساعت تابستانی (DST) روی نتیجه اثر نگذارد.
///
/// مثال:
/// ```dart
/// daysBetween(Jalali(1403, 1, 1), Jalali(1403, 1, 31)); // 30
/// ```
int daysBetween(Jalali from, Jalali to) {
  final a = from.toDateTime();
  final b = to.toDateTime();
  return DateTime.utc(b.year, b.month, b.day)
      .difference(DateTime.utc(a.year, a.month, a.day))
      .inDays;
}

/// سن کامل (سال، ماه، روز) بر اساس تقویم شمسی.
///
/// قرارداد: سن «کامل‌شده» است؛ یعنی مجموع [years] و [months] و [days]
/// هیچ‌وقت از [totalDays] بیشتر نمی‌شود و همیشه
/// `daysBetween(تاریخ تولد, امروز) == totalDays`.
///
/// چون ماه‌های شمسی طول متفاوت دارند، روزِ مبنا در صورت لزوم clamp
/// می‌شود (مثلاً تولد `1403/06/31`، یک ماه بعد `1403/07/30` است).
class JalaliAge {
  const JalaliAge({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
  });

  /// سن بین [from] (تاریخ تولد) و [to] (امروز).
  ///
  /// اگر [from] بعد از [to] باشد [ArgumentError] پرتاب می‌شود.
  factory JalaliAge.between(Jalali from, Jalali to) {
    if (from.isAfter(to)) {
      throw ArgumentError.value(
        from,
        'from',
        'تاریخ شروع نمی‌تواند بعد از تاریخ پایان باشد',
      );
    }

    var years = to.year - from.year;
    var anchor = from.addYears(years);
    if (anchor.isAfter(to)) {
      years -= 1;
      anchor = from.addYears(years);
    }

    var months = 0;
    while (months < 11 && !anchor.addMonths(months + 1).isAfter(to)) {
      months++;
    }
    final withMonths = anchor.addMonths(months);

    return JalaliAge(
      years: years,
      months: months,
      days: daysBetween(withMonths, to),
      totalDays: daysBetween(from, to),
    );
  }

  final int years;
  final int months;
  final int days;

  /// تعداد کل روزهای عمر (معادل [daysBetween] تولد و امروز).
  final int totalDays;

  /// آیا سن کمتر از یک روز است (تولد امروز)؟
  bool get isNewborn => years == 0 && months == 0 && days == 0;

  /// آیا سن کمتر از یک سال است؟
  bool get isUnderOneYear => years == 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JalaliAge &&
          other.years == years &&
          other.months == months &&
          other.days == days &&
          other.totalDays == totalDays;

  @override
  int get hashCode => Object.hash(years, months, days, totalDays);

  @override
  String toString() =>
      'JalaliAge(years: $years, months: $months, days: $days, totalDays: $totalDays)';
}

/// سن [birth] در تاریخ [today] (پیش‌فرض: امروز).
///
/// معادل `JalaliAge.between(birth, today ?? Jalali.now())`.
JalaliAge computeAge(Jalali birth, {Jalali? today}) {
  return JalaliAge.between(birth, today ?? Jalali.now());
}

/// قالب خوانا برای [JalaliAge].
///
/// مثال‌ها (با ارقام فارسی):
/// - `formatAge(JalaliAge(years: 23, months: 4, days: 12, totalDays: 8551))`
///   → `۲۳ سال و ۴ ماه`
/// - با `includeDays: true` → `۲۳ سال و ۴ ماه و ۱۲ روز`
/// - سن کمتر از یک ماه → `کمتر از یک ماه`
/// - تولد امروز → `کمتر از یک روز`
String formatAge(
  JalaliAge age, {
  bool persianDigits = true,
  bool includeDays = false,
  String separator = ' و ',
}) {
  final parts = <String>[];

  if (age.years > 0) parts.add('${age.years} سال');
  if (age.months > 0) parts.add('${age.months} ماه');
  if (includeDays && age.days > 0) parts.add('${age.days} روز');

  final text = parts.isEmpty
      ? (age.isNewborn ? 'کمتر از یک روز' : 'کمتر از یک ماه')
      : parts.join(separator);

  return persianDigits ? toPersianDigits(text) : text;
}
