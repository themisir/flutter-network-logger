## 2.0.0

- **Breaking:** migrated the UI to [`material_ui`](https://pub.dev/packages/material_ui), the Material library that replaces the deprecated `package:flutter/material.dart`. Requires Dart 3.13 and Flutter 3.47 or newer.
- Fixed `No MaterialLocalizations found` when opening `NetworkLoggerScreen` in apps built on `material_ui` [#20](https://github.com/themisir/flutter-network-logger/issues/20)
- Logger screens keep working in apps still built on `package:flutter/material.dart` or on a plain `WidgetsApp`: default Material localizations and a `ScaffoldMessenger` are supplied only when the app does not provide them
- Added widget tests for the button, overlay, logs screen and log details screen

## 1.0.4

- Minor nits
- Updated `dio` version constraints

## 1.0.3

- Added responses to errored Dio requests [#11](https://github.com/themisir/flutter-network-logger/pull/11)

## 1.0.2

- Updated overlay to make button draggable
- Updated `NetworkLoggerButton` to support custom event lists

## 1.0.1

- Fixed dio interceptor [#5](https://github.com/themisir/flutter-network-logger/issues/5)
- Added option to hide `NetworkLoggerButton` on non-debug builds
- Minor changes

## 1.0.0

- Migrated to null-safety

## 0.0.5

- Updated Dio interceptor and log entry interface
- Added documentation comments

## 0.0.4

- Selectable fields and copy body to clipboard

## 0.0.3

- Improved README

## 0.0.1

- Initial release
