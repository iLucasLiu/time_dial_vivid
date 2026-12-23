# Time Dial Vivid

[English](README.md) · [运行示例](example/README.md) · [预览主页](site/README.md) · [验证范围](doc/validation.md)

Flutter 圆形时间表盘。拖动设置时长、显示倒计时进度，或选择可跨午夜的起止时段。需要 Flutter 3.41+ 和 Dart 3.11+。

## 安装

本地联调时，将组件仓库与应用仓库放在同一级目录。在应用中添加依赖，并运行 `flutter pub get`。

```yaml
dependencies:
  time_dial_vivid:
    path: ../time_dial_vivid
```

## 设置时长

应用保存秒数并接收新值。下面用一小时表盘编辑 25 分钟，步长默认 1 秒。

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

// 在 State 中保存 seconds = 25 * 60。
CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} 分 ${seconds % 60} 秒'),
  onChanged: (next) => setState(() => seconds = next),
)
```

## 显示倒计时

仍使用 `CircularTimeDial`。运行或暂停时传入 0–1 的剩余比例 `progress`，例如 `remainingSeconds / originalSeconds`，圆心数字由应用提供。重新编辑时传入 `progress: null`。

需要逐帧更新圆弧时，在运行期间额外传入 `runningProgress`。暂停时保留当前 `progress`，移除读取回调。应用自行开始和管理计时。

## 选择起止时段

默认一圈 24 小时，步长一分钟。结束时刻早于开始时刻时跨午夜。通过 `onRangeChanged` 保存两端，可同时支持拖动高亮弧段平移。

```dart
// 在 State 中保存 start = 22 * 3600、end = 6 * 3600 + 30 * 60，
// 以及 fullRange = false。
CircularTimeDial.range(
  startSeconds: start,
  endSeconds: end,
  fullRange: fullRange,
  onFullRangeChanged: (value) => setState(() => fullRange = value),
  onRangeChanged: (range) => setState(() {
    start = range.startSeconds;
    end = range.endSeconds;
  }),
  center: const Text('起止时段'),
)
```

起止时刻范围为 `0 <= value < revolutionSeconds`。两端相同时用 `fullRange` 区分整圈和零时长。

## 常用配置

| 配置 | 用法 |
| --- | --- |
| `stepSeconds` | 步长必须整除一圈。按分钟调节可设为 60。 |
| `enableFineAdjustment` | 一圈超过 60 秒时，长按可降低拖动灵敏度。 |
| `style`、`marks`、`maxDiameter` | 自定义配色、刻度与尺寸上限。 |
| `zeroControl`、`handleWrapper` | 放置档位控件和把手引导。 |
| 把手标签、`semanticValue` | 提供本地化读屏标签与时间读法。 |
| `onFeedback` | 覆盖 Android 和 iOS 默认触感，也可传入空操作关闭。 |

[真机专注表盘截图](doc/screenshots/android-focus.webp) · [实现细节](doc/implementation.md) · [开发与发布](doc/publishing.md)

组件采用 [MIT 许可](LICENSE)。示例字体保留 [OFL 许可](example/assets/fonts/OFL-NotoSansSC.txt)。
