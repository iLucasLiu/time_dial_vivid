# Time Dial Vivid

[简体中文](README.zh-CN.md) · [Run the example](example/README.md) · [Preview the website](site/README.md) · [Validation](doc/validation.md)

Interactive circular Flutter dials for editing a duration, showing countdown progress, and selecting a range that can cross midnight. Requires Flutter 3.41+ and Dart 3.11+.

## Install

Place this repository next to your app for local development, then add the dependency and run `flutter pub get`.

```yaml
dependencies:
  time_dial_vivid:
    path: ../time_dial_vivid
```

## Edit a duration

Store seconds in your app and pass the new value back after each change. This example edits a 25-minute duration on a one-hour dial with the default one-second step.

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

// Store seconds = 25 * 60 in State.
CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} min ${seconds % 60} sec'),
  onChanged: (next) => setState(() => seconds = next),
)
```

## Show countdown progress

Pass a remaining fraction from 0 to 1 as `progress` on the same widget, for example `remainingSeconds / originalSeconds`. Supply the center readout from your app. Pass `progress: null` to edit again.

While running, optionally supply `runningProgress` to sample the fraction each frame. On pause, keep the current `progress` and omit the callback. The app manages the countdown itself.

## Select a time range

A full turn is 24 hours by default, with one-minute steps. End times earlier than start times cross midnight. Use `onRangeChanged` to update both endpoints and enable dragging the whole highlighted range.

```dart
// Store start = 22 * 3600, end = 6 * 3600 + 30 * 60,
// and fullRange = false in State.
CircularTimeDial.range(
  startSeconds: start,
  endSeconds: end,
  fullRange: fullRange,
  onFullRangeChanged: (value) => setState(() => fullRange = value),
  onRangeChanged: (range) => setState(() {
    start = range.startSeconds;
    end = range.endSeconds;
  }),
  center: const Text('Time range'),
)
```

Each endpoint must satisfy `0 <= value < revolutionSeconds`. When they coincide, `fullRange` distinguishes a full turn from an empty range.

## Common options

| Option | Use |
| --- | --- |
| `stepSeconds` | Must divide the full turn. Use 60 for minute steps. |
| `enableFineAdjustment` | Enables less sensitive dragging on long press when a full turn exceeds 60 seconds. |
| `style`, `marks`, `maxDiameter` | Customize colors, tick labels, and maximum size. |
| `zeroControl`, `handleWrapper` | Supply a scale control or wrap the visible handle. |
| Handle labels, `semanticValue` | Supply localized accessibility labels and values. |
| `onFeedback` | Override Android/iOS haptics or pass a no-op to disable them. |

[Android focus dial screenshot](doc/screenshots/android-focus.webp) · [Implementation](doc/implementation.md) · [Development and publishing](doc/publishing.md)

Licensed under [MIT](LICENSE). The example font retains its [OFL license](example/assets/fonts/OFL-NotoSansSC.txt).
