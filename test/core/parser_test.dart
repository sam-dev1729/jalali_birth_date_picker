// test/core/parser_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

void main() {
  group('extractInputDigits', () {
    test('ارقام لاتین با جداکننده', () {
      expect(extractInputDigits('1370/05/12'), '13700512');
      expect(extractInputDigits('1370-05-12'), '13700512');
      expect(extractInputDigits('1370 05 12'), '13700512');
    });

    test('ارقام فارسی', () {
      expect(extractInputDigits('۱۳۷۰/۰۵/۱۲'), '13700512');
    });

    test('ارقام عربی', () {
      expect(extractInputDigits('١٣٧٠/٠٥/١٢'), '13700512');
    });

    test('حروف حذف می‌شوند', () {
      expect(extractInputDigits('abc۱۲۳xyz'), '123');
      expect(extractInputDigits(''), '');
      expect(extractInputDigits('بدون رقم'), '');
    });
  });

  group('parseJalaliInput', () {
    test('قالب استاندارد', () {
      expect(parseJalaliInput('1370/05/12'), Jalali(1370, 5, 12));
    });

    test('ارقام فارسی', () {
      expect(parseJalaliInput('۱۳۷۰/۰۵/۱۲'), Jalali(1370, 5, 12));
    });

    test('ارقام عربی', () {
      expect(parseJalaliInput('١٣٧٠/٠٥/١٢'), Jalali(1370, 5, 12));
    });

    test('بدون جداکننده', () {
      expect(parseJalaliInput('13700512'), Jalali(1370, 5, 12));
    });

    test('جداکننده‌های متفاوت', () {
      expect(parseJalaliInput('1370-05-12'), Jalali(1370, 5, 12));
      expect(parseJalaliInput('1370.05.12'), Jalali(1370, 5, 12));
      expect(parseJalaliInput('1370 05 12'), Jalali(1370, 5, 12));
    });

    test('کاراکترهای اضافه نادیده گرفته می‌شوند', () {
      expect(parseJalaliInput('  1370/05/12  '), Jalali(1370, 5, 12));
      expect(parseJalaliInput('تاریخ: 1370/05/12'), Jalali(1370, 5, 12));
    });

    test('ناقص → null', () {
      expect(parseJalaliInput(''), isNull);
      expect(parseJalaliInput('1370'), isNull);
      expect(parseJalaliInput('1370/05'), isNull);
      expect(parseJalaliInput('1370/0'), isNull);
    });

    test('بیش از ۸ رقم → null', () {
      expect(parseJalaliInput('137005121'), isNull);
    });

    test('ماه نامعتبر → null', () {
      expect(parseJalaliInput('1370/00/12'), isNull);
      expect(parseJalaliInput('1370/13/12'), isNull);
    });

    test('روز نامعتبر → null', () {
      expect(parseJalaliInput('1370/01/32'), isNull);
      expect(parseJalaliInput('1370/07/31'), isNull);
      expect(parseJalaliInput('1370/12/00'), isNull);
    });

    test('اسفند ۳۰ در سال غیرکبیسه → null', () {
      expect(parseJalaliInput('1402/12/30'), isNull);
      expect(parseJalaliInput('1403/12/30'), Jalali(1403, 12, 30));
    });

    test('سال خارج از بازه → null (بدون استثنا)', () {
      expect(parseJalaliInput('9999/01/01'), isNull);
    });
  });
}
