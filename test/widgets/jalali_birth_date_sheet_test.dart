// test/widgets/jalali_birth_date_sheet_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _host(Future<JalaliDateResult?> Function(BuildContext ctx) open,
    {ValueSetter<JalaliDateResult?>? onResult}) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (ctx) => Center(
          child: ElevatedButton(
            onPressed: () async {
              final result = await open(ctx);
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('شیت گرید: انتخاب روز و تایید', (tester) async {
    JalaliDateResult? result;
    await tester.pumpWidget(_host(
      (ctx) => showJalaliBirthDateSheet(
        context: ctx,
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        usePersianDigits: false,
      ),
      onResult: (r) => result = r,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('تاریخ تولد'), findsOneWidget);
    // گرید روی «۲۵ سال قبل» باز می‌شود.
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.jalali, Jalali(1378, 8, 15));
  });

  testWidgets('شیت wheel: مقدار اولیه را برمی‌گرداند', (tester) async {
    JalaliDateResult? result;
    await tester.pumpWidget(_host(
      (ctx) => showJalaliBirthDateSheet(
        context: ctx,
        initialDate: Jalali(1370, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        useWheelPicker: true,
        usePersianDigits: false,
      ),
      onResult: (r) => result = r,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(ListWheelScrollView), findsNWidgets(3));
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(result?.jalali, Jalali(1370, 5, 12));
  });

  testWidgets('شیت wheel بدون مقدار اولیه، پیش‌فرض را برمی‌گرداند', (tester) async {
    JalaliDateResult? result;
    await tester.pumpWidget(_host(
      (ctx) => showJalaliBirthDateSheet(
        context: ctx,
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        useWheelPicker: true,
        usePersianDigits: false,
      ),
      onResult: (r) => result = r,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(result?.jalali, Jalali(1378, 8, 1));
  });

  testWidgets('انصراف → null', (tester) async {
    JalaliDateResult? result = JalaliDateResult.fromJalali(Jalali(1370, 1, 1));
    await tester.pumpWidget(_host(
      (ctx) => showJalaliBirthDateSheet(
        context: ctx,
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        usePersianDigits: false,
      ),
      onResult: (r) => result = r,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });

  testWidgets('عنوان سفارشی', (tester) async {
    await tester.pumpWidget(_host(
      (ctx) => showJalaliBirthDateSheet(
        context: ctx,
        today: Jalali(1403, 8, 1),
        minAge: 0,
        maxAge: 100,
        title: 'تاریخ تولد خود را انتخاب کنید',
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('تاریخ تولد خود را انتخاب کنید'), findsOneWidget);
  });
}
