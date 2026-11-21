// test/core/age_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

void main() {
  group('daysBetween', () {
    test('تاریخ یکسان → صفر', () {
      expect(daysBetween(Jalali(1403, 1, 1), Jalali(1403, 1, 1)), 0);
    });

    test('فاصلهٔ درون ماه', () {
      expect(daysBetween(Jalali(1403, 1, 1), Jalali(1403, 1, 31)), 30);
      expect(daysBetween(Jalali(1403, 1, 1), Jalali(1403, 1, 2)), 1);
    });

    test('عبور از مرز سال', () {
      expect(daysBetween(Jalali(1403, 12, 30), Jalali(1404, 1, 1)), 1);
      expect(daysBetween(Jalali(1403, 1, 1), Jalali(1404, 1, 1)), 366);
      expect(daysBetween(Jalali(1402, 1, 1), Jalali(1403, 1, 1)), 365);
    });

    test('جهت منفی', () {
      expect(daysBetween(Jalali(1403, 1, 31), Jalali(1403, 1, 1)), -30);
    });

    test('مستقل از ساعت سیستم (روز کامل)', () {
      final a = Jalali(1403, 6, 15);
      final b = Jalali(1403, 6, 20);
      expect(daysBetween(a, b), 5);
    });
  });

  group('JalaliAge.between', () {
    test('سالروز دقیق', () {
      final age = JalaliAge.between(
        Jalali(1370, 5, 12),
        Jalali(1403, 5, 12),
      );
      expect(age.years, 33);
      expect(age.months, 0);
      expect(age.days, 0);
    });

    test('یک روز قبل از سالروز', () {
      final age = JalaliAge.between(
        Jalali(1370, 5, 12),
        Jalali(1403, 5, 11),
      );
      expect(age.years, 32);
      expect(age.months, 11);
      expect(age.days, 30);
    });

    test('یک روز بعد از سالروز', () {
      final age = JalaliAge.between(
        Jalali(1370, 5, 12),
        Jalali(1403, 5, 13),
      );
      expect(age.years, 33);
      expect(age.months, 0);
      expect(age.days, 1);
    });

    test('سال و ماه و روز', () {
      final age = JalaliAge.between(
        Jalali(1370, 5, 12),
        Jalali(1403, 8, 1),
      );
      expect(age.years, 33);
      expect(age.months, 2);
      expect(age.days, 19);
    });

    test('روز مبنا در ماه کوتاه‌تر clamp می‌شود', () {
      // ۱۴۰۳/۰۶/۳۱ + یک ماه = ۱۴۰۳/۰۷/۳۰ (ماه ۷ سی روز دارد)
      final age = JalaliAge.between(
        Jalali(1403, 6, 31),
        Jalali(1403, 8, 1),
      );
      expect(age.years, 0);
      expect(age.months, 1);
      expect(age.days, 1);
      expect(age.totalDays, 31);
    });

    test('تولد امروز', () {
      final age = JalaliAge.between(
        Jalali(1403, 8, 1),
        Jalali(1403, 8, 1),
      );
      expect(age.isNewborn, isTrue);
      expect(age.totalDays, 0);
    });

    test('تاریخ تولد بعد از امروز → ArgumentError', () {
      expect(
        () => JalaliAge.between(Jalali(1403, 8, 2), Jalali(1403, 8, 1)),
        throwsArgumentError,
      );
    });

    test('totalDays با daysBetween یکی است (روی ۳۰۰ روز متوالی)', () {
      var day = Jalali(1403, 1, 1);
      final birth = Jalali(1402, 3, 20);
      for (var i = 0; i < 300; i++) {
        final age = JalaliAge.between(birth, day);
        expect(age.totalDays, daysBetween(birth, day), reason: '$day');

        final anchor = birth.addYears(age.years).addMonths(age.months);
        expect(
          daysBetween(anchor, day),
          age.days,
          reason: 'anchor=$anchor day=$day',
        );
        expect(age.years, greaterThanOrEqualTo(0));
        expect(age.months, inInclusiveRange(0, 11));

        day = day.addDays(1);
      }
    });
  });

  group('computeAge', () {
    test('با today مشخص', () {
      final age = computeAge(Jalali(1400, 1, 1), today: Jalali(1403, 1, 1));
      expect(age.years, 3);
      expect(age.months, 0);
      expect(age.days, 0);
    });
  });

  group('formatAge', () {
    const sample = JalaliAge(
      years: 23,
      months: 4,
      days: 12,
      totalDays: 8551,
    );

    test('پیش‌فرض: سال و ماه', () {
      expect(formatAge(sample), '۲۳ سال و ۴ ماه');
    });

    test('با روز', () {
      expect(formatAge(sample, includeDays: true), '۲۳ سال و ۴ ماه و ۱۲ روز');
    });

    test('با ارقام لاتین', () {
      expect(
        formatAge(sample, persianDigits: false),
        '23 سال و 4 ماه',
      );
    });

    test('فقط سال (ماه و روز صفر)', () {
      const age = JalaliAge(years: 5, months: 0, days: 3, totalDays: 1830);
      expect(formatAge(age), '۵ سال');
      expect(formatAge(age, includeDays: true), '۵ سال و ۳ روز');
    });

    test('فقط ماه', () {
      const age = JalaliAge(years: 0, months: 3, days: 0, totalDays: 90);
      expect(formatAge(age), '۳ ماه');
    });

    test('کمتر از یک ماه', () {
      const age = JalaliAge(years: 0, months: 0, days: 12, totalDays: 12);
      expect(formatAge(age), 'کمتر از یک ماه');
      expect(formatAge(age, includeDays: true), '۱۲ روز');
    });

    test('تولد امروز', () {
      const age = JalaliAge(years: 0, months: 0, days: 0, totalDays: 0);
      expect(formatAge(age), 'کمتر از یک روز');
      expect(formatAge(age, includeDays: true), 'کمتر از یک روز');
    });

    test('جداکنندهٔ دلخواه', () {
      expect(formatAge(sample, separator: '، '), '۲۳ سال، ۴ ماه');
    });
  });

  group('برابری', () {
    test('دو سن یکسان', () {
      const a = JalaliAge(years: 1, months: 2, days: 3, totalDays: 400);
      const b = JalaliAge(years: 1, months: 2, days: 3, totalDays: 400);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('toString', () {
      const age = JalaliAge(years: 1, months: 2, days: 3, totalDays: 400);
      expect(age.toString(), contains('years: 1'));
    });
  });
}
