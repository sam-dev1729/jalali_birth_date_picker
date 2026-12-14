// example/lib/main.dart

import 'package:flutter/material.dart';
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'jalali_birth_date_picker demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      locale: const Locale('fa', 'IR'),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const DemoHome(),
    );
  }
}

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  final _formKey = GlobalKey<FormState>();

  JalaliDateResult? _birthDate;
  JalaliDateResult? _manualDate;
  Jalali? _monthPick;
  String? _submitted;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final b = _birthDate!;
    final g = b.gregorian;
    setState(() {
      _submitted =
          'شمسی: ${formatJalali(b.jalali, "yyyy/MM/dd", persianDigits: true)}\n'
          'میلادی: ${g.year}-'
          '${g.month.toString().padLeft(2, '0')}-'
          '${g.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _openSheet() async {
    final picked = await showJalaliBirthDateSheet(
      context: context,
      initialDate: _birthDate?.jalali,
      minAge: 18,
      maxAge: 100,
      useWheelPicker: true,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _openWheelDialog() async {
    final picked = await showJalaliDateWheelPicker(
      context: context,
      initialDate: _birthDate?.jalali,
      minAge: 18,
      maxAge: 100,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _openMonthYearDialog() async {
    final picked = await showJalaliMonthYearPicker(
      context: context,
      initialMonth: _monthPick ?? Jalali.now(),
    );
    if (picked != null) setState(() => _monthPick = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('jalali_birth_date_picker')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ۱) کارت خلاصه با سن و دکمهٔ ویرایش.
            JalaliBirthDateCard(
              value: _birthDate,
              onEdit: _openSheet,
            ),
            const SizedBox(height: 24),

            // ۲) فرم ثبت‌نام با فیلد استاندارد.
            const _SectionTitle('فرم ثبت‌نام'),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'نام و نام خانوادگی',
                    ),
                  ),
                  const SizedBox(height: 16),
                  JalaliBirthDateFormField(
                    minAge: 18,
                    maxAge: 100,
                    initialValue: _birthDate,
                    validator: (v) =>
                        v == null ? 'تاریخ تولد را انتخاب کنید' : null,
                    onChangedDate: (v) => setState(() => _birthDate = v),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('ثبت‌نام'),
                  ),
                ],
              ),
            ),
            if (_submitted != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _submitted!,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],

            const SizedBox(height: 24),
            const Divider(),

            // ۳) ورود دستی با ارقام فارسی.
            const _SectionTitle('ورود دستی'),
            JalaliBirthDateInput(
              minAge: 18,
              maxAge: 100,
              initialValue: _manualDate,
              validator: (v) => v == null ? 'تاریخ تولد را وارد کنید' : null,
              onChangedDate: (v) => setState(() => _manualDate = v),
            ),
            if (_manualDate != null) ...[
              const SizedBox(height: 8),
              JalaliAgeLabel(
                birthDate: _manualDate!.jalali,
                prefix: 'سن: ',
                icon: Icons.cake_outlined,
              ),
            ],

            const SizedBox(height: 24),
            const Divider(),

            // ۴) انتخابگر ستونی روز/ماه/سال.
            const _SectionTitle('انتخابگر ستونی'),
            JalaliDateWheelPicker(
              initialDate: _birthDate?.jalali,
              minAge: 18,
              maxAge: 100,
              height: 200,
              onChanged: (r) => setState(() => _birthDate = r),
            ),

            const SizedBox(height: 24),
            const _SectionTitle('دیالوگ‌ها'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _openSheet,
                  icon: const Icon(Icons.expand_more),
                  label: const Text('BottomSheet'),
                ),
                OutlinedButton.icon(
                  onPressed: _openWheelDialog,
                  icon: const Icon(Icons.view_week_outlined),
                  label: const Text('ستونی'),
                ),
                OutlinedButton.icon(
                  onPressed: _openMonthYearDialog,
                  icon: const Icon(Icons.calendar_view_month),
                  label: const Text('ماه و سال'),
                ),
              ],
            ),
            if (_monthPick != null) ...[
              const SizedBox(height: 8),
              Text(
                'ماه انتخاب‌شده: '
                '${formatJalali(_monthPick!, "MMMM yyyy", persianDigits: true)}',
              ),
            ],

            const SizedBox(height: 32),
            const Text(
              'بدون وابستگی خارجی — فقط Flutter.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
