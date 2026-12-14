// test/widgets/jalali_date_wheel_picker_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 360, height: 240, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('سه ستون روز، ماه و سال رندر می‌شوند', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: (_) {},
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(ListWheelScrollView), findsNWidgets(3));
    expect(find.text('1400'), findsOneWidget);
    expect(find.text('مرداد'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('ترتیب ستون‌ها از راست به چپ روز، ماه، سال است', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: (_) {},
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    final dayX = tester.getCenter(find.text('12')).dx;
    final monthX = tester.getCenter(find.text('مرداد')).dx;
    final yearX = tester.getCenter(find.text('1400')).dx;
    expect(dayX, greaterThan(monthX));
    expect(monthX, greaterThan(yearX));
  });

  testWidgets('ارقام فارسی در ستون‌ها', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: (_) {},
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('۱۴۰۰'), findsOneWidget);
    expect(find.text('۱۲'), findsOneWidget);
    expect(find.text('مرداد'), findsOneWidget);
  });

  testWidgets('مقدار اولیه بعد از فریم اول emit نمی‌شود', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();
    expect(results, isEmpty);
  });

  testWidgets('emitInitialValue مقدار اولیه را می‌فرستد', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
        emitInitialValue: true,
      ),
    ));
    await tester.pumpAndSettle();

    expect(results, isNotEmpty);
    expect(results.first.jalali, Jalali(1400, 5, 12));
    expect(results.first.gregorian, Jalali(1400, 5, 12).toDateTime());
  });

  testWidgets('اسکرول سال، سال را عوض می‌کند', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        initialDate: Jalali(1400, 5, 12),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(ListWheelScrollView).at(2),
      const Offset(0, -40),
    );
    await tester.pumpAndSettle();

    expect(results, isNotEmpty);
    expect(results.last.jalali, Jalali(1401, 5, 12));
  });

  testWidgets('اسکرول ماه، روزِ نامعتبر را clamp می‌کند', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        initialDate: Jalali(1403, 6, 31),
        today: Jalali(1403, 8, 1),
        minAge: 0,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    // شهریور (۳۱ روز) → مهر (۳۰ روز)
    await tester.drag(
      find.byType(ListWheelScrollView).at(1),
      const Offset(0, -40),
    );
    await tester.pumpAndSettle();

    expect(results, isNotEmpty);
    expect(results.last.jalali, Jalali(1403, 7, 30));
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('سال از سقف بازهٔ سنی بیرون نمی‌زند', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        today: Jalali(1403, 8, 1),
        minAge: 18,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(ListWheelScrollView).at(2),
      const Offset(0, -4000),
    );
    await tester.pumpAndSettle();

    expect(results, isNotEmpty);
    expect(results.last.jalali, Jalali(1385, 8, 1));
  });

  testWidgets('سال از کف بازهٔ سنی بیرون نمی‌زند', (tester) async {
    final results = <JalaliDateResult>[];
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: results.add,
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(ListWheelScrollView).at(2),
      const Offset(0, 4000),
    );
    await tester.pumpAndSettle();

    expect(results, isNotEmpty);
    expect(results.last.jalali, Jalali(1303, 8, 1));
  });

  testWidgets('تاریخ اولیهٔ خارج از بازه clamp می‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliDateWheelPicker(
        onChanged: (_) {},
        initialDate: Jalali(1400, 1, 1),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        usePersianDigits: false,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('1385'), findsOneWidget);
    expect(find.text('مرداد'), findsOneWidget);
  });

  testWidgets('دیالوگ wheel مقدار انتخاب‌شده را برمی‌گرداند', (tester) async {
    JalaliDateResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                result = await showJalaliDateWheelPicker(
                  context: ctx,
                  initialDate: Jalali(1400, 5, 12),
                  today: Jalali(1403, 8, 1),
                  minAge: 0,
                  usePersianDigits: false,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('1400'), findsOneWidget);
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.jalali, Jalali(1400, 5, 12));
  });
}
