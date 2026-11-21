// test/widgets/jalali_birth_date_card_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  testWidgets('تاریخ و سن را نشان می‌دهد', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        usePersianDigits: false,
        onEdit: () {},
      ),
    ));

    expect(find.text('تاریخ تولد'), findsOneWidget);
    expect(find.text('1370/05/12'), findsOneWidget);
    expect(find.text('33 سال و 2 ماه'), findsOneWidget);
    expect(find.text('ویرایش'), findsOneWidget);
  });

  testWidgets('حالت خالی', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        onEdit: () {},
      ),
    ));

    expect(find.text('انتخاب نشده'), findsOneWidget);
    expect(find.text('انتخاب'), findsOneWidget);
  });

  testWidgets('بدون onEdit دکمه‌ای نمایش داده نمی‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
      ),
    ));

    expect(find.text('ویرایش'), findsNothing);
    expect(find.text('انتخاب'), findsNothing);
  });

  testWidgets('showAge=false سن را نشان نمی‌دهد', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        showAge: false,
      ),
    ));

    expect(find.text('۱۳۷۰/۰۵/۱۲'), findsOneWidget);
    expect(find.textContaining('سال و'), findsNothing);
  });

  testWidgets('دکمهٔ ویرایش کال‌بک را صدا می‌زند', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        onEdit: () => taps++,
      ),
    ));

    await tester.tap(find.text('ویرایش'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('لمس کارت کال‌بک را صدا می‌زند', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        onEdit: () => taps++,
      ),
    ));

    await tester.tap(find.text('۱۳۷۰/۰۵/۱۲'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('قالب تاریخ سفارشی', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateCard(
        value: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        dateFormat: 'd MMMM yyyy',
      ),
    ));

    expect(find.text('۱۲ مرداد ۱۳۷۰'), findsOneWidget);
  });
}
