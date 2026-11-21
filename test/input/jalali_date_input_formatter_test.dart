// test/input/jalali_date_input_formatter_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

TextEditingValue _value(String text, [int? cursor]) {
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length),
  );
}

TextEditingValue _apply(
  String text, {
  int? cursor,
  JalaliDateInputFormatter? formatter,
}) {
  final f = formatter ?? JalaliDateInputFormatter(persianDigits: false);
  return f.formatEditUpdate(const TextEditingValue(), _value(text, cursor));
}

void main() {
  group('قالب‌بندی تدریجی', () {
    test('خالی', () {
      expect(_apply('').text, '');
      expect(_apply('').selection.baseOffset, 0);
    });

    test('فقط سال', () {
      expect(_apply('1').text, '1');
      expect(_apply('13').text, '13');
      expect(_apply('137').text, '137');
      expect(_apply('1370').text, '1370');
    });

    test('سال + بخشی از ماه', () {
      expect(_apply('13700').text, '1370/0');
      expect(_apply('137005').text, '1370/05');
    });

    test('سال و ماه + بخشی از روز', () {
      expect(_apply('1370051').text, '1370/05/1');
      expect(_apply('13700512').text, '1370/05/12');
    });

    test('بیش از ۸ رقم نادیده گرفته می‌شود', () {
      expect(_apply('137005121234').text, '1370/05/12');
    });
  });

  group('نرمال‌سازی ارقام و کاراکترها', () {
    test('ارقام فارسی با نمایش فارسی', () {
      final f = JalaliDateInputFormatter();
      expect(_apply('۱۳۷۰۰۵۱۲', formatter: f).text, '۱۳۷۰/۰۵/۱۲');
    });

    test('ارقام عربی با نمایش لاتین', () {
      expect(_apply('١٣٧٠٠٥١٢').text, '1370/05/12');
    });

    test('حروف و علائم حذف می‌شوند', () {
      expect(_apply('a1b3c7d0').text, '1370');
      expect(_apply('1370-05-12').text, '1370/05/12');
      expect(_apply('تاریخ 1370/05/12').text, '1370/05/12');
    });
  });

  group('مکان‌نما', () {
    test('انتهای ورودی بعد از آخرین رقم', () {
      expect(_apply('137005', cursor: 6).selection.baseOffset, 7);
    });

    test('وسط سال حفظ می‌شود', () {
      final result = _apply('1370/05/12', cursor: 3);
      expect(result.text, '1370/05/12');
      expect(result.selection.baseOffset, 3);
    });

    test('بعد از حذف آخرین رقم', () {
      final result = _apply('1370/05/1');
      expect(result.selection.baseOffset, result.text.length);
    });

    test('ورودی نامعتبر (offset منفی) → انتهای متن', () {
      final result = _apply('1370', cursor: -1);
      expect(result.selection.baseOffset, 4);
    });
  });

  group('تنظیمات', () {
    test('جداکنندهٔ دلخواه', () {
      final f = JalaliDateInputFormatter(separator: '-', persianDigits: false);
      expect(_apply('13700512', formatter: f).text, '1370-05-12');
    });

    test('composing پاک می‌شود', () {
      const value = TextEditingValue(
        text: '1370',
        selection: TextSelection.collapsed(offset: 4),
        composing: TextRange(start: 0, end: 4),
      );
      final formatter = JalaliDateInputFormatter(persianDigits: false);
      final result =
          formatter.formatEditUpdate(const TextEditingValue(), value);
      expect(result.composing, TextRange.empty);
    });
  });
}
