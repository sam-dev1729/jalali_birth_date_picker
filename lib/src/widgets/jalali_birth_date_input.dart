// lib/src/widgets/jalali_birth_date_input.dart

import 'package:flutter/material.dart';

import '../core/formatter.dart';
import '../core/parser.dart';
import '../input/jalali_date_input_formatter.dart';
import '../models/jalali.dart';
import '../models/jalali_date_result.dart';
import '../theme/jalali_date_picker_theme.dart';
import 'jalali_birth_date_picker.dart';

/// فیلد ورود دستی تاریخ تولد شمسی (به‌جای انتخاب از تقویم).
///
/// یک `FormField` واقعی است: با `Form` و `validator` کار می‌کند و مقدار
/// معتبر را به‌صورت [JalaliDateResult] نگه می‌دارد.
///
/// ویژگی‌ها:
/// - ارقام فارسی/عربی را می‌پذیرد و نرمال می‌کند (`۱۳۷۰`، `١٣٧٠`، `1370`).
/// - جداکننده را خودکار اضافه می‌کند (`۱۳۷۰۰۵۱۲` → `۱۳۷۰/۰۵/۱۲`).
/// - تاریخ نامعتبر (مثل `۱۴۰۲/۱۲/۳۰` در سال غیرکبیسه) و تاریخ خارج از
///   بازهٔ سنی را با پیام خطای فارسی نشان می‌دهد.
/// - دکمهٔ تقویم کنار فیلد، انتخابگر گریدی را باز می‌کند و مقدار را پر می‌کند.
///
/// مثال:
/// ```dart
/// JalaliBirthDateInput(
///   minAge: 18,
///   maxAge: 100,
///   validator: (v) => v == null ? 'تاریخ تولد را وارد کنید' : null,
///   onChangedDate: (v) => print(v?.gregorian),
/// )
/// ```
class JalaliBirthDateInput extends FormField<JalaliDateResult> {
  // builder هم باید به super داده شود، پس super-parameter ممکن نیست.
  // ignore: use_super_parameters
  JalaliBirthDateInput({
    super.key,
    JalaliDateResult? initialValue,
    FormFieldValidator<JalaliDateResult>? validator,
    AutovalidateMode autovalidateMode = AutovalidateMode.disabled,
    bool enabled = true,
    this.minAge = 18,
    this.maxAge = 100,
    this.label = 'تاریخ تولد',
    this.hint = 'مثال: ۱۳۷۰/۰۵/۱۲',
    this.usePersianDigits = true,
    this.separator = '/',
    this.theme,
    this.decoration,
    this.today,
    this.onChangedDate,
    this.showCalendarIcon = true,
    this.incompleteMessage = 'تاریخ تولد را کامل وارد کنید',
    this.invalidDateMessage = 'تاریخ واردشده معتبر نیست',
    this.ageRangeMessage,
  })  : assert(minAge >= 0),
        assert(maxAge >= minAge, 'maxAge must be >= minAge'),
        assert(separator.isNotEmpty, 'separator cannot be empty'),
        super(
          initialValue: initialValue,
          validator: validator,
          autovalidateMode: autovalidateMode,
          enabled: enabled,
          builder: (state) =>
              (state as _JalaliBirthDateInputState).buildField(),
        );

  final int minAge;
  final int maxAge;
  final String label;
  final String hint;
  final bool usePersianDigits;
  final String separator;
  final JalaliDatePickerTheme? theme;
  final InputDecoration? decoration;
  final Jalali? today;
  final ValueChanged<JalaliDateResult?>? onChangedDate;
  final bool showCalendarIcon;

  /// پیام وقتی تعداد ارقام کمتر از ۸ است.
  final String incompleteMessage;

  /// پیام وقتی تاریخ معتبر نیست (ماه ۱۳، اسفند ۳۰ در سال غیرکبیسه و ...).
  final String invalidDateMessage;

  /// سازندهٔ پیام خروج از بازهٔ سنی؛ پیش‌فرض پیام فارسی استاندارد است.
  final String Function(int minAge, int maxAge)? ageRangeMessage;

  @override
  FormFieldState<JalaliDateResult> createState() =>
      _JalaliBirthDateInputState();
}

class _JalaliBirthDateInputState extends FormFieldState<JalaliDateResult> {
  late final TextEditingController _controller;
  String? _localError;
  bool _validated = false;

  JalaliBirthDateInput get _w => widget as JalaliBirthDateInput;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _displayText(value?.jalali));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  bool get hasError => _localError != null || super.hasError;

  @override
  bool validate() {
    // نمایش خطای محلی بعد از اولین اعتبارسنجی؛ super.validate خودش rebuild
    // را انجام می‌دهد، پس اینجا setState لازم نیست.
    _validated = true;
    return super.validate();
  }

  @override
  void reset() {
    super.reset();
    setState(() {
      _localError = null;
      _validated = false;
    });
    final text = _displayText(value?.jalali);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  String _displayText(Jalali? date) {
    if (date == null) return '';
    final s = _w.separator;
    return formatJalali(
      date,
      'yyyy${s}MM${s}dd',
      persianDigits: _w.usePersianDigits,
    );
  }

  String _number(int value) =>
      _w.usePersianDigits ? toPersianDigits('$value') : '$value';

  String _ageErrorMessage() {
    final custom = _w.ageRangeMessage;
    if (custom != null) return custom(_w.minAge, _w.maxAge);
    return 'سن باید بین ${_number(_w.minAge)} و ${_number(_w.maxAge)} سال باشد';
  }

  void _onTextChanged(String text) {
    final digits = extractInputDigits(text);
    final parsed = parseJalaliInput(text);

    String? error;
    JalaliDateResult? result;

    if (digits.isEmpty) {
      // خالی؛ فقط validator کاربر تصمیم می‌گیرد.
    } else if (digits.length < 8) {
      error = _w.incompleteMessage;
    } else if (parsed == null) {
      error = _w.invalidDateMessage;
    } else {
      final today = _w.today ?? Jalali.now();
      final oldest = today.addYears(-_w.maxAge);
      final newest = today.addYears(-_w.minAge);
      if (parsed.isBefore(oldest) || parsed.isAfter(newest)) {
        error = _ageErrorMessage();
      } else {
        result = JalaliDateResult.fromJalali(parsed);
      }
    }

    setState(() => _localError = error);
    if (result != value) {
      didChange(result);
      _w.onChangedDate?.call(result);
    }
  }

  Future<void> _openPicker() async {
    final picked = await showJalaliBirthDatePicker(
      context: context,
      initialDate: value?.jalali,
      minAge: _w.minAge,
      maxAge: _w.maxAge,
      usePersianDigits: _w.usePersianDigits,
      theme: _w.theme,
      today: _w.today,
    );
    if (picked == null || !mounted) return;

    final text = _displayText(picked.jalali);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _localError = null);
    didChange(picked);
    _w.onChangedDate?.call(picked);
  }

  /// بدنهٔ فیلد؛ توسط [FormField.builder] صدا زده می‌شود تا ثبت در `Form`
  /// و پوشش `Semantics` توسط پیاده‌سازی پایه انجام شود.
  Widget buildField() {
    final autoValidating =
        _w.autovalidateMode == AutovalidateMode.always ||
            _w.autovalidateMode == AutovalidateMode.onUserInteraction;
    final complete = extractInputDigits(_controller.text).length >= 8;
    final showLocalError =
        _localError != null && (_validated || autoValidating || complete);

    final decoration =
        (_w.decoration ?? InputDecoration(labelText: _w.label)).copyWith(
      hintText: _w.hint,
      errorText: showLocalError ? _localError : errorText,
      suffixIcon: _w.showCalendarIcon
          ? IconButton(
              icon: const Icon(Icons.calendar_today, size: 20),
              tooltip: 'انتخاب از تقویم',
              onPressed: _w.enabled ? _openPicker : null,
            )
          : null,
    );

    return TextField(
      controller: _controller,
      enabled: _w.enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        JalaliDateInputFormatter(
          separator: _w.separator,
          persianDigits: _w.usePersianDigits,
        ),
      ],
      decoration: decoration,
      onChanged: _onTextChanged,
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}
