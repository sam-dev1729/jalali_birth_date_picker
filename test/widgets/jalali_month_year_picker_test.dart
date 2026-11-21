// test/widgets/jalali_month_year_picker_test.dart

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
  testWidgets('سال و دوازده ماه رندر می‌شوند', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliMonthYearPicker(
        selectedMonth: Jalali(1403, 5, 1),
        firstYear: 1390,
        lastYear: 1410,
        usePersianDigits: false,
        today: Jalali(1403, 8, 1),
        onChanged: (_) {},
      ),
    ));

    expect(find.text('1403'), findsOneWidget);
    for (final name in ['فروردین', 'خرداد', 'شهریور', 'اسفند']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
  });

  testWidgets('انتخاب ماه مقدار می‌دهد', (tester) async {
    Jalali? picked;
    await tester.pumpWidget(_wrap(
      JalaliMonthYearPicker(
        selectedMonth: Jalali(1403, 5, 1),
        firstYear: 1390,
        lastYear: 1410,
        usePersianDigits: false,
        today: Jalali(1403, 8, 1),
        onChanged: (month) => picked = month,
      ),
    ));

    await tester.tap(find.text('دی'));
    await tester.pumpAndSettle();

    expect(picked, Jalali(1403, 10, 1));
  });

  testWidgets('تغییر سال، ماه انتخاب‌شده را با سال جدید می‌دهد', (tester) async {
    Jalali? picked;
    await tester.pumpWidget(_wrap(
      JalaliMonthYearPicker(
        selectedMonth: Jalali(1403, 5, 1),
        firstYear: 1390,
        lastYear: 1410,
        usePersianDigits: false,
        today: Jalali(1403, 8, 1),
        onChanged: (month) => picked = month,
      ),
    ));

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('1404'), findsOneWidget);

    await tester.tap(find.text('فروردین'));
    await tester.pumpAndSettle();

    expect(picked, Jalali(1404, 1, 1));
  });

  testWidgets('در مرز سال‌ها دکمه غیرفعال است', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliMonthYearPicker(
        selectedMonth: Jalali(1390, 1, 1),
        firstYear: 1390,
        lastYear: 1410,
        usePersianDigits: false,
        today: Jalali(1403, 8, 1),
        onChanged: (_) {},
      ),
    ));

    final prev = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(prev.onPressed, isNull);
  });

  testWidgets('ماه جاری با حاشیه مشخص می‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliMonthYearPicker(
        selectedMonth: Jalali(1403, 5, 1),
        firstYear: 1390,
        lastYear: 1410,
        usePersianDigits: false,
        today: Jalali(1403, 8, 1),
        onChanged: (_) {},
      ),
    ));

    // آبان ماه جاری است و انتخاب نشده؛ باید Container با border داشته باشد.
    final container = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('آبان'),
            matching: find.byType(Container),
          )
          .first,
    );
    expect((container.decoration as BoxDecoration?)?.border, isNotNull);
  });

  testWidgets('دیالوگ ماه/سال مقدار را برمی‌گرداند', (tester) async {
    Jalali? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                picked = await showJalaliMonthYearPicker(
                  context: ctx,
                  initialMonth: Jalali(1403, 1, 1),
                  firstYear: 1400,
                  lastYear: 1410,
                  usePersianDigits: false,
                  today: Jalali(1403, 8, 1),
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
    expect(find.text('1403'), findsOneWidget);

    await tester.tap(find.text('خرداد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(picked, Jalali(1403, 3, 1));
  });

  testWidgets('انصراف → null', (tester) async {
    Jalali? picked = Jalali(1400, 1, 1);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                picked = await showJalaliMonthYearPicker(
                  context: ctx,
                  initialMonth: Jalali(1403, 1, 1),
                  firstYear: 1400,
                  lastYear: 1410,
                  usePersianDigits: false,
                  today: Jalali(1403, 8, 1),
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
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();

    expect(picked, isNull);
  });
}
