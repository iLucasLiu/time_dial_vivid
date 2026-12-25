# Time Dial Vivid

[Live demo](https://ilucasliu.github.io/time_dial_vivid/?lang=en) · [pub.dev](https://pub.dev/packages/time_dial_vivid) · [中文](README.zh-CN.md)

A Flutter circular time dial for editing a duration, showing countdown progress,
and selecting a range that can cross midnight. It uses only the Flutter SDK and
requires Flutter 3.41+ and Dart 3.11+.

![Android demo: drag to set a duration, then start and pause the countdown](https://raw.githubusercontent.com/iLucasLiu/time_dial_vivid/main/doc/screenshots/demo.gif)

[Duration dial](doc/screenshots/android-countdown.webp) · [Focus dial](doc/screenshots/android-focus.webp) · [Paused countdown](doc/screenshots/android-paused.webp)

## Get started

Add the preview release to your app's `pubspec.yaml` and run `flutter pub get`:

```yaml
dependencies:
  time_dial_vivid:
    git:
      url: https://github.com/iLucasLiu/time_dial_vivid.git
      ref: v0.1.0-dev.3
```

For local development, use `path: ../time_dial_vivid` in place of the Git dependency.

### Edit a duration

Import the package and display the dial in a bounded area. Your widget owns
`seconds` and passes back changes from `onChanged`:

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} min ${seconds % 60} sec'),
  onChanged: (next) => setState(() => seconds = next),
)
```

For a countdown, pass the remaining fraction as `progress` (from 0 to 1).
Your app runs the timer and provides the center readout. Pass `progress: null`
to edit again. Optionally use `runningProgress` while the timer runs to update
the arc each frame. On pause, preserve `progress` and omit the callback.

### Select a time range

Pass both endpoints in seconds. A turn is 24 hours by default with one-minute
steps. An end earlier than the start crosses midnight. Use `onRangeChanged`
to update both endpoints and enable dragging the whole highlighted range:

```dart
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

Each endpoint must be at least 0 and less than `revolutionSeconds`.
If the endpoints coincide, `fullRange` distinguishes a full turn from an empty range.

## Options

| Option | Purpose |
| --- | --- |
| `stepSeconds` | Adjustment step. It must divide the full turn. Use 60 for one-minute steps. |
| `enableFineAdjustment` | A long press reduces drag sensitivity when a full turn exceeds 60 seconds. |
| `style`, `marks`, `maxDiameter` | Colors, tick labels, and maximum size. |
| `zeroControl`, `handleWrapper` | Scale selector and wrapper for the visible handle. |
| Handle labels, `semanticValue` | Localized accessibility labels and values. |
| `onFeedback` | Override Android/iOS haptics or pass a no-op to disable them. |

## Validation and performance

- Analysis, four package tests, three example tests, and Web Release builds passed on [Flutter 3.41.0 and stable](https://github.com/iLucasLiu/time_dial_vivid/actions/runs/51268132185).
- `runningProgress` can update the arc independently of the app's page build.
  See [validation coverage](doc/validation.md) for browser and device checks.

See the [documentation index](doc/README.md), [runnable example](example/README.md),
and [development and publishing guide](doc/publishing.md).

Licensed under [MIT](LICENSE). The example font retains its [OFL license](example/assets/fonts/OFL-NotoSansSC.txt).
