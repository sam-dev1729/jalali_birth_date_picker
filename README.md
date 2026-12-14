# jalali_birth_date_picker

[![CI](https://github.com/sam-dev1729/jalali_birth_date_picker/actions/workflows/ci.yml/badge.svg)](https://github.com/sam-dev1729/jalali_birth_date_picker/actions/workflows/ci.yml)

A dependency-free Jalali (Persian) birth date picker for Flutter registration forms. Built for the case that most Persian date pickers ignore: **collecting a birth date with age validation**.

- 🎂 **Age validation built-in** — pass `minAge: 18` and `maxAge: 100`; disabled dates are handled for you.
- 🔁 **Dual output** — every selection yields both a `Jalali` (for display) and a `DateTime` (for your backend).
- 📝 **Real `FormField`** — works with `Form`, `validator`, and `TextFormField`-style layouts.
- 🖐️ **Manual entry** — type the date with Persian/Arabic digits; separators are added automatically.
- 🎡 **Wheel picker** — a day/month/year column picker for fast jumps across decades.
- 🗓️ **Month/year jump** — tap the header of the calendar to skip to any year.
- 🧾 **Age helpers & widgets** — `computeAge`, `formatAge`, `JalaliAgeLabel`, and a summary card.
- 📱 **Dialog *and* bottom sheet** helpers.
- 🌐 **RTL-first** — layout, weekday order, and Persian digits are correct by default.
- 📦 **Zero dependencies** — no `intl`, no `shamsi_date`, no native code.
- 🧪 **Tested** — 220+ unit and widget tests, including a full round-trip over Jalali years 1300–1450.

![Jalali birth date picker](https://raw.githubusercontent.com/sam-dev1729/jalali_birth_date_picker/main/screenshots/01_calendar_picker.png)

---

## Install

```yaml
dependencies:
  jalali_birth_date_picker: ^0.2.2
```

## Quick start

```dart
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

Form(
  key: _formKey,
  child: Column(
    children: [
      JalaliBirthDateFormField(
        minAge: 18,
        maxAge: 100,
        validator: (v) => v == null ? 'تاریخ تولد را انتخاب کنید' : null,
        onChangedDate: (result) {
          // result.jalali    → Jalali(1370, 5, 12)
          // result.gregorian → DateTime(1991, 8, 3)
        },
      ),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            // Submit result.gregorian to your backend.
          }
        },
        child: const Text('ثبت‌نام'),
      ),
    ],
  ),
)
```

The field opens `showJalaliBirthDatePicker` in a dialog. For an inline layout, use the widget directly:

```dart
JalaliBirthDatePicker(
  minAge: 18,
  maxAge: 100,
  onChanged: (result) => print(result.gregorian),
)
```

## Widgets at a glance

| Widget / function | Use it for |
| --- | --- |
| `JalaliBirthDateFormField` | Drop-in field in a `Form`, opens the calendar dialog. |
| `JalaliBirthDatePicker` | Calendar grid rendered inline (tap the header to jump months/years). |
| `JalaliDateWheelPicker` | Day / month / year columns — fast for decades of scrolling. |
| `JalaliBirthDateInput` | Manual typing with Persian/Arabic digit normalization. |
| `JalaliMonthYearPicker` | Standalone month + year selector. |
| `JalaliBirthDateCard` | Read-only summary with date, age, and an edit action. |
| `JalaliAgeLabel` | “۲۳ سال و ۴ ماه” for any `Jalali` birth date. |
| `showJalaliBirthDatePicker` | Calendar in a dialog. |
| `showJalaliDateWheelPicker` | Wheel picker in a dialog. |
| `showJalaliMonthYearPicker` | Month/year picker in a dialog. |
| `showJalaliBirthDateSheet` | Calendar or wheel picker in a bottom sheet. |

## Why this package?

Most Persian date pickers on pub.dev are general-purpose. This one is narrow:

| Feature | This package | General pickers |
| --- | --- | --- |
| Age validation (`minAge` / `maxAge`) | ✅ Built in | ❌ You compute dates |
| Dual Jalali + Gregorian output | ✅ One object | ⚠️ Usually one or the other |
| Works as `FormField` with `validator` | ✅ Yes | ❌ Often custom widget |
| Age in years/months/days | ✅ Built in | ❌ You compute it |
| Zero dependencies | ✅ Yes | ❌ Depends on `intl` / `shamsi_date` |

## API

### `JalaliBirthDateFormField`

The primary widget for registration forms.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `minAge` | `int` | `18` | Minimum accepted age. |
| `maxAge` | `int` | `100` | Maximum accepted age. |
| `label` | `String` | `'تاریخ تولد'` | Field label. |
| `hint` | `String` | `'انتخاب تاریخ تولد'` | Placeholder. |
| `usePersianDigits` | `bool` | `true` | Show ۰۱۲۳ vs 0123. |
| `dateFormat` | `String` | `'yyyy/MM/dd'` | Display format (see `formatJalali`). |
| `theme` | `JalaliDatePickerTheme?` | `null` | Color/text overrides. |
| `decoration` | `InputDecoration?` | `null` | Full `InputDecoration` override. |
| `validator` | `FormFieldValidator?` | `null` | Standard `Form` validator. |
| `onChangedDate` | `ValueChanged<JalaliDateResult>?` | `null` | Notified on selection. |
| `today` | `Jalali?` | `Jalali.now()` | Override “today” for testing. |

### `JalaliBirthDatePicker`

Inline picker (no dialog). Same age validation, plus:

| Parameter | Type | Description |
| --- | --- | --- |
| `onChanged` | `ValueChanged<JalaliDateResult>` | Required. |
| `initialDate` | `Jalali?` | Pre-selected date. |
| `enableMonthYearPicker` | `bool` (default `true`) | Tapping the month/year title opens `JalaliMonthYearPicker`. |

### `JalaliDateWheelPicker`

Three columns — day, month, year — restricted to the age range.

```dart
JalaliDateWheelPicker(
  minAge: 18,
  maxAge: 100,
  initialDate: Jalali(1370, 5, 12),
  onChanged: (result) => print(result.jalali),
)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `onChanged` | `ValueChanged<JalaliDateResult>` | — | Required. Fires on every wheel change. |
| `initialDate` | `Jalali?` | `today - 25y` | Selected date (clamped into range). |
| `minAge` / `maxAge` | `int` | `18` / `100` | Year range and clamping bounds. |
| `itemExtent` | `double` | `40` | Row height of each column. |
| `height` | `double` | `200` | Widget height. |
| `emitInitialValue` | `bool` | `false` | Also emit the current value after the first frame. |
| `usePersianDigits` | `bool` | `true` | Persian digits in labels. |
| `theme` | `JalaliDatePickerTheme?` | `null` | Theme overrides. |
| `today` | `Jalali?` | `Jalali.now()` | Reference date. |

Out-of-range combinations are clamped to the nearest allowed date (e.g. picking 31 in a 30-day month becomes 30, and the columns snap together).

### `JalaliBirthDateInput`

Manual entry as a real `FormField<JalaliDateResult>`:

```dart
JalaliBirthDateInput(
  minAge: 18,
  maxAge: 100,
  validator: (v) => v == null ? 'تاریخ تولد الزامی است' : null,
  onChangedDate: (v) => setState(() => _birthDate = v),
)
```

- Accepts `۱۳۷۰/۰۵/۱۲`, `١٣٧٠/٠٥/١٢`, `1370-05-12`, and `13700512`.
- Adds separators automatically (`۱۳۷۰۰۵۱۲` → `۱۳۷۰/۰۵/۱۲`).
- Shows Persian messages for incomplete input, impossible dates (`۱۴۰۲/۱۲/۳۰`), and age-range violations.
- The calendar icon opens the grid picker and fills the field.

| Parameter | Default | Description |
| --- | --- | --- |
| `separator` | `'/'` | Separator inserted between parts. |
| `usePersianDigits` | `true` | Display Persian digits. |
| `showCalendarIcon` | `true` | Show the calendar action. |
| `incompleteMessage` | `'تاریخ تولد را کامل وارد کنید'` | Shown for fewer than 8 digits. |
| `invalidDateMessage` | `'تاریخ واردشده معتبر نیست'` | Shown for an impossible date. |
| `ageRangeMessage` | Persian default | `String Function(int minAge, int maxAge)?`. |

The low-level formatter is exported too:

```dart
TextField(
  inputFormatters: [
    JalaliDateInputFormatter(separator: '/', persianDigits: true),
  ],
)
```

And parsing helpers:

```dart
parseJalaliInput('۱۳۷۰/۰۵/۱۲');   // Jalali(1370, 5, 12)
parseJalaliInput('۱۴۰۲/۱۲/۳۰');   // null — not a leap year
extractInputDigits('۱۳۷۰/۰۵/۱۲'); // '13700512'
```

### Age helpers

```dart
final age = computeAge(Jalali(1370, 5, 12), today: Jalali(1403, 8, 1));
// JalaliAge(years: 33, months: 2, days: 19, totalDays: 12134)

formatAge(age);                       // '۳۳ سال و ۲ ماه'
formatAge(age, includeDays: true);    // '۳۳ سال و ۲ ماه و ۱۹ روز'
formatAge(age, persianDigits: false); // '33 سال و 2 ماه'

daysBetween(Jalali(1403, 1, 1), Jalali(1403, 1, 31)); // 30
```

The age is the completed calendar age: `totalDays` always equals `daysBetween(birth, today)`.

`JalaliAgeLabel` renders it:

```dart
JalaliAgeLabel(
  birthDate: result.jalali,
  prefix: 'سن: ',
  icon: Icons.cake_outlined,
)
```

### `JalaliBirthDateCard`

```dart
JalaliBirthDateCard(
  value: _birthDate,
  onEdit: () async {
    final picked = await showJalaliBirthDatePicker(context: context);
    if (picked != null) setState(() => _birthDate = picked);
  },
)
```

Shows the title, formatted date, age, and an edit button (or the `emptyText` and an “انتخاب” button when `value` is `null`). `showAge`, `dateFormat`, `usePersianDigits`, and `today` work as expected.

### `JalaliMonthYearPicker`

Standalone month + year selector, used by the calendar header. `showJalaliMonthYearPicker` wraps it in a dialog and returns the first day of the chosen month.

### Bottom sheet

```dart
final picked = await showJalaliBirthDateSheet(
  context: context,
  minAge: 18,
  maxAge: 100,
  useWheelPicker: true, // false → calendar grid
);
```

### `JalaliDateResult`

```dart
class JalaliDateResult {
  final Jalali jalali;      // For display
  final DateTime gregorian; // For backend
}
```

### `JalaliDatePickerTheme`

Lightweight override object. All color/text fields are nullable; unspecified ones fall back to Material 3 defaults:

```dart
JalaliBirthDatePicker(
  theme: const JalaliDatePickerTheme(
    selectedDayColor: Colors.deepPurple,
    weekendDayColor: Colors.red,
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
  onChanged: (r) {},
)
```

## Direct use of the date model

The package also exposes its pure-Dart core, useful outside widgets:

```dart
import 'package:jalali_birth_date_picker/jalali_birth_date_picker.dart';

final birth = Jalali(1370, 5, 12);
print(formatJalali(birth, 'd MMMM yyyy', persianDigits: true));
// ۱۲ مرداد ۱۳۷۰

final back = Jalali.fromDateTime(DateTime(1991, 8, 3));
print(back == birth); // true

print(birth.addYears(18));  // 1388/5/12
print(birth.addMonths(1));  // 1370/6/12
print(birth.addDays(10));   // 1370/5/22
```

## Supported range

The underlying converter supports Jalali years **-61 to 3177**. Outside this range, `RangeError` is thrown. For registration forms (18–100 years), this is far more than enough.

## Example

A full registration form lives in [`example/`](example/lib/main.dart). Run:

```bash
cd example
flutter run
```
