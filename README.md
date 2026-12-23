# Time Dial Vivid

Flutter 圆形时间表盘，支持拖动设置时长、展示倒计时进度，以及调整可跨午夜的起止时段。

## 接入

组件处于本地联调阶段。可以把这个仓库和应用仓库放在同一级目录。

```yaml
dependencies:
  time_dial_vivid:
    path: ../time_dial_vivid
```

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

// 由宿主的 build 方法传入当前时长，并在 onChanged 中保存新值。
CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} 分 ${seconds % 60} 秒'),
  onChanged: onDurationChanged,
)
```

- **时长**通过 `revolutionSeconds` 定义每圈范围。`stepSeconds` 必须整除每圈秒数。`enableFineAdjustment` 控制长按后的精细调节。
- **倒计时**由宿主计时并传入 0–1 的剩余比例 `progress`。可用 `runningProgress` 逐帧读取剩余比例。暂停时仅传入当前 `progress`，重置后传入 `null` 恢复编辑。
- **起止时段**使用 `CircularTimeDial.range`。以秒传入起止时刻，默认一圈 24 小时，步长一分钟。使用 `onRangeChanged` 同时接收两端更新，并通过 `onFullRangeChanged` 保存满圈标记。两端一致时，`fullRange` 用于区分零时长和满圈。
- **外观与读屏**可通过 `style`、`marks` 和 `maxDiameter` 调整。时长模式可在 `zeroControl` 放切档控件。使用把手标签和 `semanticValue` 提供本地化读屏内容。
- **触感**默认在 Android 和 iOS 使用 Flutter 反馈。传入 `onFeedback` 可接入宿主的触感实现，也可传入空操作关闭反馈。

## 演示与检查

示例包含单把手计时和双把手跨午夜两种模式。

```bash
cd example
flutter pub get
flutter run -d chrome
```

在仓库根目录运行 `flutter pub get`、`flutter analyze --no-pub` 和 `flutter test --no-pub`。
