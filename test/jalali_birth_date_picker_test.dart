// test/jalali_birth_date_picker_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(child: child),
    ),
  );
}

void main() {
  testWidgets('هدر ماه/سال و گرید رندر می‌شوند', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1370, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
        onChanged: (_) {},
      ),
    ));

    expect(find.text('مرداد 1370'), findsOneWidget);
    for (var day = 1; day <= 31; day++) {
      expect(find.text('$day'), findsWidgets, reason: 'day $day');
    }
  });

  testWidgets('هدر به‌صورت پیش‌فرض با ارقام فارسی است', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1370, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        onChanged: (_) {},
      ),
    ));

    expect(find.text('مرداد ۱۳۷۰'), findsOneWidget);
  });

  testWidgets('کلیک روی روز مقدار می‌دهد', (tester) async {
    JalaliDateResult? picked;
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1370, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
        onChanged: (r) => picked = r,
      ),
    ));

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();

    expect(picked?.jalali, Jalali(1370, 5, 15));
  });

  testWidgets('روز خارج از بازهٔ سنی غیرفعال است', (tester) async {
    JalaliDateResult? picked;
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1385, 8, 1),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
        onChanged: (r) => picked = r,
      ),
    ));

    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(picked, isNull);

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(picked?.jalali, Jalali(1385, 8, 1));
  });

  testWidgets('فلش‌ها ماه را عوض می‌کنند', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1403, 5, 15),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        usePersianDigits: false,
        onChanged: (_) {},
      ),
    ));

    expect(find.text('مرداد 1403'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('شهریور 1403'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('مرداد 1403'), findsOneWidget);
  });

  testWidgets('لمس هدر انتخابگر ماه/سال را باز می‌کند', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1403, 5, 15),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        usePersianDigits: false,
        onChanged: (_) {},
      ),
    ));

    await tester.tap(find.text('مرداد 1403'));
    await tester.pumpAndSettle();

    expect(find.text('تایید'), findsOneWidget);
    await tester.tap(find.text('دی'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(find.text('دی 1403'), findsOneWidget);
  });

  testWidgets('با enableMonthYearPicker=false هدر کلیک نمی‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDatePicker(
        initialDate: Jalali(1403, 5, 15),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        usePersianDigits: false,
        enableMonthYearPicker: false,
        onChanged: (_) {},
      ),
    ));

    await tester.tap(find.text('مرداد 1403'));
    await tester.pumpAndSettle();

    expect(find.text('تایید'), findsNothing);
    expect(find.text('فروردین'), findsNothing);
  });
}
