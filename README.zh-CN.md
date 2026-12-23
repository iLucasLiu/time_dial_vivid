# Time Dial Vivid

[English](README.md) · [组件文档](doc/README.md) · [运行示例](example/README.md) · [预览主页](site/README.md)

Flutter 圆形时间表盘，支持拖动设置时长、显示倒计时进度，以及选取可跨午夜的起止时段。

![Flutter Web 示例中的 25 分钟表盘](doc/screenshots/duration.webp)

## 快速接入

使用 Flutter 3.41+ 和 Dart 3.11+。本地联调时，将组件与应用仓库放在同一级目录。

```yaml
dependencies:
  time_dial_vivid:
    path: ../time_dial_vivid
```

执行 `flutter pub get`。在有状态组件里保存当前时长，收到回调后把新值传回表盘。

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} 分钟'),
  onChanged: (next) => setState(() => seconds = next),
)
```

使用 `progress` 显示倒计时，用 `CircularTimeDial.range` 设置起止时段。配色、读屏文案和触感接入见 [API 指南](doc/api.md)。

实际测试和平台覆盖见 [验收记录](doc/validation.md)。
