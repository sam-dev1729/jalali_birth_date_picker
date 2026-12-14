// Generates the widget screenshots that are shown on the package's pub.dev
// page. Run from the package root:
//
//   flutter test tool/screenshots/generate_screenshots_test.dart
//
// The PNG files are written to `screenshots/`.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

const Color _teal = Color(0xFF00796B);
const Color _bg = Color(0xFFF3F8F6);
const Color _ink = Color(0xFF11201C);
const Color _muted = Color(0xFF6C7D78);
const Color _line = Color(0xFFE2ECE9);
const Color _accentSoft = Color(0xFFE1F2EE);
const Color _error = Color(0xFFD84315);

final Jalali _today = Jalali(1405, 9, 23);
final Jalali _birthDate = Jalali(1370, 5, 12);

const JalaliDatePickerTheme _pickerTheme = JalaliDatePickerTheme(
  backgroundColor: Colors.white,
  selectedDayColor: _teal,
  selectedDayTextColor: Colors.white,
  todayBorderColor: _teal,
  weekendDayColor: _error,
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

// ---------------------------------------------------------------------------
// Fonts
// ---------------------------------------------------------------------------

Future<ByteData> _fileBytes(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes);
}

String? _materialIconsPath() {
  final candidates = <String>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    candidates.add(
      '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
  }
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 10; i++) {
    candidates.add(
      '${dir.path}/bin/cache/artifacts/material_fonts/'
      'materialicons-regular.otf',
    );
    candidates.add(
      '${dir.path}/artifacts/material_fonts/materialicons-regular.otf',
    );
    dir = dir.parent;
  }
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }
  return null;
}

Future<void> _loadFonts() async {
  final vazir = FontLoader('Vazirmatn');
  for (final name in [
    'Vazirmatn-Regular.ttf',
    'Vazirmatn-Medium.ttf',
    'Vazirmatn-Bold.ttf',
  ]) {
    vazir.addFont(_fileBytes('tool/screenshots/fonts/$name'));
  }
  await vazir.load();

  final iconsPath = _materialIconsPath();
  if (iconsPath == null) {
    throw StateError('MaterialIcons font not found in the Flutter SDK cache.');
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(_fileBytes(iconsPath));
  await icons.load();
}

// ---------------------------------------------------------------------------
// Shared look
// ---------------------------------------------------------------------------

ThemeData _theme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _teal),
    scaffoldBackgroundColor: _bg,
    fontFamily: 'Vazirmatn',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Vazirmatn',
      bodyColor: _ink,
      displayColor: _ink,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: _line),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(
        fontFamily: 'Vazirmatn',
        color: _muted,
        fontSize: 14,
      ),
      hintStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        color: _muted.withValues(alpha: 0.7),
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _teal, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _error, width: 1.5),
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Vazirmatn',
        color: _error,
        fontSize: 12.5,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _teal,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: Color(0xFFB9D9D2)),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _teal,
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(72, 44),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}

BoxDecoration _cardDecoration({double radius = 24}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _line),
    boxShadow: [
      BoxShadow(
        color: _teal.withValues(alpha: 0.06),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

const TextStyle _bodyStyle = TextStyle(
  fontFamily: 'Vazirmatn',
  fontSize: 13,
  height: 1.7,
  color: _muted,
);

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _accentSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: _teal, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    color: _muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePreviewCard extends StatelessWidget {
  const _DatePreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(radius: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _accentSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.cake_outlined,
              color: _teal,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تاریخ انتخاب‌شده',
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 11.5,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatJalali(
                    _birthDate,
                    'yyyy/MM/dd',
                    persianDigits: true,
                  ),
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                JalaliAgeLabel(
                  birthDate: _birthDate,
                  today: _today,
                  prefix: 'سن: ',
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Screens
// ---------------------------------------------------------------------------

/// 01 — inline calendar picker (also the pub.dev thumbnail).
class _CalendarScreen extends StatelessWidget {
  const _CalendarScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.event_available_rounded,
              title: 'تاریخ تولد',
              subtitle: 'تاریخ تولد را از تقویم انتخاب کنید',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: _cardDecoration(),
                      child: JalaliBirthDatePicker(
                        initialDate: _birthDate,
                        today: _today,
                        minAge: 18,
                        maxAge: 100,
                        theme: _pickerTheme,
                        onChanged: (_) {},
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _accentSoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cake_outlined,
                            color: _teal,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatJalali(
                                    _birthDate,
                                    'yyyy/MM/dd',
                                    persianDigits: true,
                                  ),
                                  style: const TextStyle(
                                    fontFamily: 'Vazirmatn',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                JalaliAgeLabel(
                                  birthDate: _birthDate,
                                  today: _today,
                                  prefix: 'سن: ',
                                  style: const TextStyle(
                                    fontFamily: 'Vazirmatn',
                                    fontSize: 12,
                                    color: _muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: _teal,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: _muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'روزهای خارج از بازه سنی ۱۸ تا ۱۰۰ سال غیرفعال‌اند.',
                            style: _bodyStyle.copyWith(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {},
                  child: const Text('تایید و ادامه'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 02 — wheel picker in a dialog.
class _WheelDialogScreen extends StatelessWidget {
  const _WheelDialogScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.view_week_rounded,
              title: 'انتخاب سریع تاریخ تولد',
              subtitle: 'روز، ماه و سال را با یک اسکرول انتخاب کنید',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DatePreviewCard(),
                    const Spacer(),
                    Builder(
                      builder: (ctx) => FilledButton.icon(
                        onPressed: () => showJalaliDateWheelPicker(
                          context: ctx,
                          initialDate: _birthDate,
                          today: _today,
                          minAge: 18,
                          maxAge: 100,
                          theme: _pickerTheme,
                        ),
                        icon: const Icon(Icons.view_week_rounded),
                        label: const Text('باز کردن انتخابگر ستونی'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 03 — manual date entry with Persian digits and an age label.
class _ManualInputScreen extends StatelessWidget {
  const _ManualInputScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.edit_calendar_rounded,
              title: 'ورود دستی تاریخ تولد',
              subtitle: 'با ارقام فارسی، عربی یا لاتین',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Form(
                      child: JalaliBirthDateInput(
                        initialValue: JalaliDateResult.fromJalali(_birthDate),
                        today: _today,
                        minAge: 18,
                        maxAge: 100,
                        validator: (v) =>
                            v == null ? 'تاریخ تولد را وارد کنید' : null,
                        onChangedDate: (_) {},
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _accentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cake_outlined,
                            size: 18,
                            color: _teal,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: JalaliAgeLabel(
                              birthDate: _birthDate,
                              today: _today,
                              prefix: 'سن: ',
                              includeDays: true,
                              style: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: _ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_fix_high_rounded,
                            color: _teal,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'با تایپ ۱۳۷۰۰۵۱۲، جداکننده‌ها خودکار اضافه '
                              'می‌شوند و تاریخ به ۱۳۷۰/۰۵/۱۲ تبدیل می‌شود.',
                              style: _bodyStyle.copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {},
                      child: const Text('ثبت‌نام'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 04 — the FormField showing its validation message.
class _RegistrationFormScreen extends StatefulWidget {
  const _RegistrationFormScreen();

  @override
  State<_RegistrationFormScreen> createState() =>
      _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<_RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.person_add_alt_1_rounded,
              title: 'فرم ثبت‌نام',
              subtitle: 'اعتبارسنجی تاریخ تولد با Form و validator',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: _cardDecoration(radius: 22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const TextField(
                          decoration: InputDecoration(
                            labelText: 'نام و نام خانوادگی',
                            hintText: 'مثلاً سارا محمدی',
                          ),
                        ),
                        const SizedBox(height: 18),
                        JalaliBirthDateFormField(
                          today: _today,
                          minAge: 18,
                          maxAge: 100,
                          validator: (v) => v == null
                              ? 'تاریخ تولد را انتخاب کنید'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        const TextField(
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'شماره موبایل',
                            hintText: '۰۹۱۲۳۴۵۶۷۸۹',
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => _formKey.currentState!.validate(),
                          child: const Text('ثبت‌نام'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 05 — birth date summary card on a profile screen.
class _CardScreen extends StatelessWidget {
  const _CardScreen();

  @override
  Widget build(BuildContext context) {
    final result = JalaliDateResult.fromJalali(_birthDate);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(
                icon: Icons.badge_outlined,
                title: 'پروفایل من',
                subtitle: 'خلاصه تاریخ تولد و سن',
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(radius: 20),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _accentSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: _teal,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سارا محمدی',
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'کاربر ثبت‌نام‌شده',
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              JalaliBirthDateCard(
                value: result,
                today: _today,
                elevation: 0,
                onEdit: () {},
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.sync_alt_rounded,
                        color: _teal,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'خروجی میلادی برای بک‌اند',
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              color: _muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isoDate(result.gregorian),
                            style: const TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 06 — month / year picker in a dialog.
class _MonthYearDialogScreen extends StatelessWidget {
  const _MonthYearDialogScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.calendar_view_month_rounded,
              title: 'پرش سریع به ماه و سال',
              subtitle: 'با یک لمس، چند دهه جابه‌جا شوید',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DatePreviewCard(),
                    const Spacer(),
                    Builder(
                      builder: (ctx) => FilledButton.icon(
                        onPressed: () => showJalaliMonthYearPicker(
                          context: ctx,
                          initialMonth: Jalali(1370, 5, 1),
                          firstYear: 1305,
                          lastYear: 1405,
                          today: _today,
                          theme: _pickerTheme,
                        ),
                        icon: const Icon(Icons.calendar_view_month_rounded),
                        label: const Text('انتخاب ماه و سال'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 07 — calendar in a modal bottom sheet.
class _SheetScreen extends StatelessWidget {
  const _SheetScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Header(
              icon: Icons.vertical_align_bottom_rounded,
              title: 'انتخاب تاریخ تولد',
              subtitle: 'نمایش تقویم در Bottom Sheet',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DatePreviewCard(),
                    const Spacer(),
                    Builder(
                      builder: (ctx) => FilledButton.icon(
                        onPressed: () => showJalaliBirthDateSheet(
                          context: ctx,
                          initialDate: _birthDate,
                          today: _today,
                          minAge: 18,
                          maxAge: 100,
                          theme: _pickerTheme,
                        ),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: const Text('باز کردن Bottom Sheet'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

Widget _app({required Widget home, required GlobalKey rootKey}) {
  return RepaintBoundary(
    key: rootKey,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    ),
  );
}

const Size _phoneSize = Size(390, 844);

Future<void> _capture(
  WidgetTester tester, {
  required Widget home,
  required String outputPath,
  Future<void> Function(WidgetTester tester)? afterPump,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = _phoneSize * 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final rootKey = GlobalKey();
  await tester.pumpWidget(_app(home: home, rootKey: rootKey));
  await tester.pumpAndSettle();

  if (afterPump != null) {
    await afterPump(tester);
  }

  final boundary =
      rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final imageFuture = boundary.toImage(pixelRatio: 2.0);
  final bytes = await tester.runAsync(() async {
    final image = await imageFuture;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  });
  if (bytes == null) {
    throw StateError('Could not encode $outputPath');
  }
  File(outputPath).writeAsBytesSync(bytes, flush: true);
  expect(File(outputPath).lengthSync(), greaterThan(0));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('01 calendar picker', (tester) async {
    await _capture(
      tester,
      home: const _CalendarScreen(),
      outputPath: 'screenshots/01_calendar_picker.png',
    );
  });

  testWidgets('02 wheel picker dialog', (tester) async {
    await _capture(
      tester,
      home: const _WheelDialogScreen(),
      outputPath: 'screenshots/02_wheel_picker.png',
      afterPump: (tester) async {
        await tester.tap(find.text('باز کردن انتخابگر ستونی'));
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('03 manual input', (tester) async {
    await _capture(
      tester,
      home: const _ManualInputScreen(),
      outputPath: 'screenshots/03_manual_input.png',
    );
  });

  testWidgets('04 form validation', (tester) async {
    await _capture(
      tester,
      home: const _RegistrationFormScreen(),
      outputPath: 'screenshots/04_form_validation.png',
      afterPump: (tester) async {
        await tester.tap(find.widgetWithText(FilledButton, 'ثبت‌نام'));
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('05 birth date card', (tester) async {
    await _capture(
      tester,
      home: const _CardScreen(),
      outputPath: 'screenshots/05_birth_date_card.png',
    );
  });

  testWidgets('06 month year picker dialog', (tester) async {
    await _capture(
      tester,
      home: const _MonthYearDialogScreen(),
      outputPath: 'screenshots/06_month_year_picker.png',
      afterPump: (tester) async {
        await tester.tap(find.text('انتخاب ماه و سال'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('مرداد'));
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('07 bottom sheet calendar', (tester) async {
    await _capture(
      tester,
      home: const _SheetScreen(),
      outputPath: 'screenshots/07_bottom_sheet.png',
      afterPump: (tester) async {
        await tester.tap(find.text('باز کردن Bottom Sheet'));
        await tester.pumpAndSettle();
      },
    );
  });
}
