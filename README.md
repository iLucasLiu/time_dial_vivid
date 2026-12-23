# Time Dial Vivid

[简体中文](README.zh-CN.md) · [Component documentation](doc/README.md) · [Run the example](example/README.md) · [Website preview](site/README.md)

Interactive circular dials for setting a duration, showing countdown progress, and selecting a time range that can cross midnight.

![Flutter Web example with a 25 minute duration dial](doc/screenshots/duration.webp)

## Get started

Use Flutter 3.41+ and Dart 3.11+. Place this repository next to your app while developing locally.

```yaml
dependencies:
  time_dial_vivid:
    path: ../time_dial_vivid
```

After running `flutter pub get`, use the dial in a stateful widget. Store the value in the app and pass it back after each change.

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} min'),
  onChanged: (next) => setState(() => seconds = next),
)
```

Use `progress` for a countdown, or `CircularTimeDial.range` for a range. See the [API guide](doc/api.md) for styling, accessibility labels, and feedback callbacks.

See [validation](doc/validation.md) for test coverage and platform checks.
