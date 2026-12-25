# Time Dial Vivid

[在线演示](https://ilucasliu.github.io/time_dial_vivid/?lang=zh-CN) · [pub.dev](https://pub.dev/packages/time_dial_vivid) · [English](README.md)

Flutter 圆形时间表盘，支持拖动设置时长、显示倒计时进度，以及选择可跨午夜的起止时段。
只依赖 Flutter SDK，要求 Flutter 3.41+、Dart 3.11+。

![Android 演示：拖动设置时长，开始并暂停倒计时](https://raw.githubusercontent.com/iLucasLiu/time_dial_vivid/main/doc/screenshots/demo.gif)

[时长表盘原图](doc/screenshots/android-countdown.webp) · [专注表盘原图](doc/screenshots/android-focus.webp) · [暂停状态原图](doc/screenshots/android-paused.webp)

## 接入

在应用的 `pubspec.yaml` 添加预览版本，然后执行 `flutter pub get`。

```yaml
dependencies:
  time_dial_vivid:
    git:
      url: https://github.com/iLucasLiu/time_dial_vivid.git
      ref: v0.1.0-dev.3
```

本地联调时，可将 Git 依赖替换为 `path: ../time_dial_vivid`。

### 设置时长

导入组件后放入有限尺寸的区域。应用保存 `seconds`，并在 `onChanged` 回调中更新时长。

```dart
import 'package:time_dial_vivid/time_dial_vivid.dart';

CircularTimeDial(
  seconds: seconds,
  revolutionSeconds: Duration.secondsPerHour,
  center: Text('${seconds ~/ 60} 分 ${seconds % 60} 秒'),
  onChanged: (next) => setState(() => seconds = next),
)
```

倒计时运行或暂停时，将 0–1 的剩余比例传给 `progress`。应用管理计时并更新圆心数字，
传入 `progress: null` 可恢复编辑。运行期间可选传 `runningProgress` 逐帧更新圆弧，
暂停时保留当前 `progress` 并移除回调。

### 选择起止时段

起止时刻使用秒。默认一圈 24 小时，步长一分钟。结束时刻早于开始时刻时跨午夜。
通过 `onRangeChanged` 更新两端，并支持拖动高亮弧段整体平移。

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
  center: const Text('起止时段'),
)
```

起止时刻均须大于等于 0、严格小于 `revolutionSeconds`。两端相同时，
`fullRange` 区分整圈和零时长。

## 常用配置

| 参数 | 用途 |
| --- | --- |
| `stepSeconds` | 调节步长，必须整除一圈。按分钟调节可设为 60。 |
| `enableFineAdjustment` | 一圈超过 60 秒时，长按可降低拖动灵敏度。 |
| `style`、`marks`、`maxDiameter` | 自定义配色、刻度和尺寸上限。 |
| `zeroControl`、`handleWrapper` | 放置档位控件和把手引导。 |
| 把手标签、`semanticValue` | 提供本地化读屏标签和时间读法。 |
| `onFeedback` | 覆盖 Android 和 iOS 默认触感，也可传入空操作关闭。 |

## 测试与性能

- [Flutter 3.41.0 和 stable](https://github.com/iLucasLiu/time_dial_vivid/actions/runs/51268132185) 的分析、4 项组件测试、3 项示例测试及 Web Release 构建均通过。
- `runningProgress` 可独立于应用页面构建更新圆弧。浏览器与真机检查见 [验收范围](doc/validation.md)。

更多内容见 [文档导航](doc/README.md)、[运行示例](example/README.md)及 [开发与发布](doc/publishing.md)。

采用 [MIT 许可证](LICENSE)。示例字体保留 [OFL 许可](example/assets/fonts/OFL-NotoSansSC.txt)。
