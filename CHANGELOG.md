# Changelog

## 0.2.0 — Widgets, manual input, and age helpers

### Added
- `JalaliDateWheelPicker` — year/month/day wheel picker with age-range clamping, plus `showJalaliDateWheelPicker`.
- `JalaliBirthDateInput` — real `FormField` for manual entry with Persian/Arabic digit normalization, automatic separators, impossible-date detection, and age-range errors.
- `JalaliDateInputFormatter` — `TextInputFormatter` for `yyyy/MM/dd` input with cursor preservation.
- `parseJalaliInput` and `extractInputDigits` — tolerant parsing helpers.
- `JalaliMonthYearPicker` and `showJalaliMonthYearPicker` — month/year selector.
- `JalaliAge`, `computeAge`, `formatAge`, `daysBetween` — completed calendar age in years/months/days.
- `JalaliAgeLabel` — widget showing an age string.
- `JalaliBirthDateCard` — summary card with date, age, and edit action.
- `showJalaliBirthDateSheet` — bottom-sheet variant of the picker (calendar grid or wheel).
- `Jalali.addMonths` — month arithmetic with day clamping.
- Widget and unit tests for every new API (221 tests total).

### Changed
- `JalaliBirthDatePicker` / `showJalaliBirthDatePicker`: the month/year title is now tappable and opens `JalaliMonthYearPicker` (disable with `enableMonthYearPicker: false`).
- `JalaliBirthDatePicker` accepts an initial date outside the age range without throwing; out-of-range dates stay disabled in the grid.

### Fixed
- Wheel picker no longer throws `RangeError` when switching to a shorter month or a non-leap year while an invalid day (31 / Esfand 30) is selected.

## 0.1.0 — Initial release

### Added
- `JalaliBirthDateFormField` — `FormField` with age validation for registration forms.
- `JalaliBirthDatePicker` — inline picker widget.
- `showJalaliBirthDatePicker` — dialog helper.
- `Jalali` — dependency-free immutable date model with `addYears`, `addDays`, `compareTo`, `persianWeekday`, `toDateTime`, `fromDateTime`.
- `JalaliDateResult` — dual Jalali/Gregorian selection output.
- `formatJalali` — token-based formatter with Persian digit support.
- `JalaliDatePickerTheme` — lightweight theme override.
- RTL layout with Saturday-first week ordering.
- 100+ unit and widget tests, including full round-trip over Jalali years 1300–1450.

### Notes
- Zero runtime dependencies.
- The Jalali↔Gregorian converter is a faithful Dart port of [jalaali-js](https://github.com/jalaali/jalaali-js).
