// test/widgets/jalali_age_label_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('سن کامل را نمایش می‌دهد', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1370, 5, 12),
        today: Jalali(1393, 9, 12),
      ),
    ));

    expect(find.text('۲۳ سال و ۴ ماه'), findsOneWidget);
  });

  testWidgets('با روز', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1370, 5, 12),
        today: Jalali(1393, 9, 15),
        includeDays: true,
      ),
    ));

    expect(find.text('۲۳ سال و ۴ ماه و ۳ روز'), findsOneWidget);
  });

  testWidgets('ارقام لاتین', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1370, 5, 12),
        today: Jalali(1393, 9, 12),
        usePersianDigits: false,
      ),
    ));

    expect(find.text('23 سال و 4 ماه'), findsOneWidget);
  });

  testWidgets('پیشوند و آیکون', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1370, 5, 12),
        today: Jalali(1393, 9, 12),
        prefix: 'سن: ',
        icon: Icons.cake_outlined,
      ),
    ));

    expect(find.text('سن: ۲۳ سال و ۴ ماه'), findsOneWidget);
    expect(find.byIcon(Icons.cake_outlined), findsOneWidget);
  });

  testWidgets('تاریخ آینده → متن جایگزین', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1404, 1, 1),
        today: Jalali(1403, 8, 1),
        emptyText: '—',
      ),
    ));

    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('تولد امروز', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1403, 8, 1),
        today: Jalali(1403, 8, 1),
      ),
    ));

    expect(find.text('کمتر از یک روز'), findsOneWidget);
  });

  testWidgets('استایل سفارشی اعمال می‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliAgeLabel(
        birthDate: Jalali(1370, 5, 12),
        today: Jalali(1393, 9, 12),
        style: const TextStyle(fontSize: 20),
      ),
    ));

    final text = tester.widget<Text>(find.text('۲۳ سال و ۴ ماه'));
    expect(text.style?.fontSize, 20);
  });
}
