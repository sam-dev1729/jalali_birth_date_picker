# Widget screenshots

The PNG files in [`screenshots/`](../../screenshots) are referenced by the
`screenshots:` section in `pubspec.yaml` and are shown on the package's pub.dev
page.

Regenerate them from the package root:

```bash
flutter test tool/screenshots/generate_screenshots_test.dart
```

The test renders the real widgets at 390×844 logical pixels with a 2× pixel
ratio, using the bundled [Vazirmatn](https://github.com/rastikerdar/vazirmatn)
fonts (SIL Open Font License, see [`fonts/OFL.txt`](fonts/OFL.txt)) and the
Material Icons font from the Flutter SDK cache.

This file lives outside `test/`, so it is not part of the normal test run.
