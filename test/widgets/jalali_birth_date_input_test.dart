// test/widgets/jalali_birth_date_input_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('ورودی معتبر مقدار FormField را پر می‌کند', (tester) async {
    final formKey = GlobalKey<FormState>();
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    JalaliDateResult? changed;

    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
          onChangedDate: (v) => changed = v,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '13700512');
    await tester.pumpAndSettle();

    expect(find.text('1370/05/12'), findsOneWidget);
    expect(
      fieldKey.currentState!.value,
      JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
    );
    expect(changed?.jalali, Jalali(1370, 5, 12));
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('ارقام فارسی نرمال و فارسی نمایش داده می‌شوند', (tester) async {
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '۱۳۷۰۰۵۱۲');
    await tester.pumpAndSettle();

    expect(find.text('۱۳۷۰/۰۵/۱۲'), findsOneWidget);
    expect(fieldKey.currentState!.value?.jalali, Jalali(1370, 5, 12));
  });

  testWidgets('جداکنندهٔ دلخواه', (tester) async {
    await tester.pumpWidget(_wrap(
      Form(
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          separator: '-',
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '13700512');
    await tester.pumpAndSettle();

    expect(find.text('1370-05-12'), findsOneWidget);
  });

  testWidgets('مقدار اولیه نمایش داده می‌شود', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateInput(
        initialValue: JalaliDateResult.fromJalali(Jalali(1370, 5, 12)),
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
      ),
    ));

    expect(find.text('1370/05/12'), findsOneWidget);
  });

  testWidgets('ورودی ناقص تا زمان validate خطا نشان نمی‌دهد', (tester) async {
    final formKey = GlobalKey<FormState>();
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '1370');
    await tester.pumpAndSettle();

    expect(find.text('تاریخ تولد را کامل وارد کنید'), findsNothing);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();

    expect(find.text('تاریخ تولد را کامل وارد کنید'), findsOneWidget);
    expect(fieldKey.currentState!.hasError, isTrue);
  });

  testWidgets('تاریخ نامعتبر خطا می‌دهد', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 0,
          maxAge: 200,
          usePersianDigits: false,
        ),
      ),
    ));

    // ۱۴۰۲ کبیسه نیست → اسفند ۲۹ روز دارد.
    await tester.enterText(find.byType(TextField), '14021230');
    await tester.pumpAndSettle();

    expect(find.text('تاریخ واردشده معتبر نیست'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('سن کمتر از حد مجاز خطا می‌دهد', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '14000101');
    await tester.pumpAndSettle();

    expect(find.text('سن باید بین ۱۸ و ۱۰۰ سال باشد'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('سن بیشتر از حد مجاز خطا می‌دهد', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '12800101');
    await tester.pumpAndSettle();

    expect(find.text('سن باید بین 18 و 100 سال باشد'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('تاریخ آینده خطای بازهٔ سنی می‌دهد', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateInput(
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        usePersianDigits: false,
      ),
    ));

    await tester.enterText(find.byType(TextField), '14040101');
    await tester.pumpAndSettle();

    expect(find.text('سن باید بین 18 و 100 سال باشد'), findsOneWidget);
  });

  testWidgets('مرز دقیق بازهٔ سنی مجاز است', (tester) async {
    final formKey = GlobalKey<FormState>();
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '13850801');
    await tester.pumpAndSettle();
    expect(fieldKey.currentState!.value?.jalali, Jalali(1385, 8, 1));
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('یک روز جدیدتر از مرز مجاز نیست', (tester) async {
    final formKey = GlobalKey<FormState>();
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '13850802');
    await tester.pumpAndSettle();

    expect(fieldKey.currentState!.value, isNull);
    expect(formKey.currentState!.validate(), isFalse);
  });

  testWidgets('اصلاح ورودی نامعتبر، خطا را پاک می‌کند', (tester) async {
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1404, 1, 10),
          minAge: 0,
          maxAge: 200,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '14021230');
    await tester.pumpAndSettle();
    expect(find.text('تاریخ واردشده معتبر نیست'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '14031230');
    await tester.pumpAndSettle();

    expect(find.text('تاریخ واردشده معتبر نیست'), findsNothing);
    expect(fieldKey.currentState!.value?.jalali, Jalali(1403, 12, 30));
  });

  testWidgets('validator کاربر اعمال می‌شود', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(_wrap(
      Form(
        key: formKey,
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 18,
          maxAge: 100,
          usePersianDigits: false,
          validator: (v) => v == null ? 'تاریخ تولد الزامی است' : null,
        ),
      ),
    ));

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('تاریخ تولد الزامی است'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '13700512');
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('دکمهٔ تقویم مقدار را از دیالوگ پر می‌کند', (tester) async {
    final fieldKey = GlobalKey<FormFieldState<JalaliDateResult>>();
    await tester.pumpWidget(_wrap(
      Form(
        child: JalaliBirthDateInput(
          key: fieldKey,
          today: Jalali(1403, 8, 1),
          minAge: 0,
          maxAge: 100,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();

    // گرید روی «۲۵ سال قبل» باز می‌شود: ۱۳۷۸/۰۸
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تایید'));
    await tester.pumpAndSettle();

    expect(find.text('1378/08/15'), findsOneWidget);
    expect(fieldKey.currentState!.value?.jalali, Jalali(1378, 8, 15));
  });

  testWidgets('autovalidateMode=onUserInteraction خطا را نشان می‌دهد', (tester) async {
    await tester.pumpWidget(_wrap(
      Form(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: JalaliBirthDateInput(
          today: Jalali(1403, 8, 1),
          minAge: 0,
          maxAge: 200,
          usePersianDigits: false,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '14021230');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('تاریخ واردشده معتبر نیست'), findsOneWidget);
  });

  testWidgets('قابل غیرفعال‌سازی است', (tester) async {
    await tester.pumpWidget(_wrap(
      JalaliBirthDateInput(
        today: Jalali(1403, 8, 1),
        minAge: 18,
        maxAge: 100,
        enabled: false,
      ),
    ));

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.enabled, isFalse);

    final iconButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.calendar_today),
    );
    expect(iconButton.onPressed, isNull);
  });
}
