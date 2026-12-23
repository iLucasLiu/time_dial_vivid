# API 与用法

从 `package:time_dial_vivid/time_dial_vivid.dart` 导入。调用方保存数据，组件通过回调通知下一次应传入的值。表盘使用 Flutter SDK，无需额外的生产依赖。

## 设置时长

| 属性 | 行为 |
| --- | --- |
| `seconds` | 非负时长。切换到较小档位时可以保留超出一圈的当前值，首次拖动才纳入该档位。 |
| `revolutionSeconds` | 一圈代表的秒数，例如 60、3,600 或 86,400。 |
| `stepSeconds` | 每次调整的秒数，默认 1，必须为正数且整除一圈。 |
| `onChanged` | 提供后可拖动把手。宿主可在回调中限制业务最短时长。 |
| `enableFineAdjustment` | 默认开启。一圈超过 60 秒时，长按可降低拖动灵敏度，仍使用 `stepSeconds`。 |
| `center`、`zeroControl` | 中心读数与零刻度内侧的自定义小控件。切档按钮可放在 `zeroControl`。 |
| `handleWrapper` | 为把手可见部分包裹引导等组件，保留原触控区。 |

从零点可拖出新时长。正向拖动至满圈时，表盘会在零刻度处留出一段卡点，继续超过卡点回到零，反向可立即减小时长。

## 展示剩余进度

在运行或暂停时传入 0–1 的 `progress`。把手与编辑短线消隐，中心内容由应用更新。

```dart
CircularTimeDial(
  seconds: originalSeconds,
  revolutionSeconds: Duration.secondsPerHour,
  progress: isEditing ? null : remainingFraction,
  runningProgress: isRunning ? readCurrentRemainingFraction : null,
  onChanged: isEditing ? onDurationChanged : null,
  center: Text(timeLabel),
)
```

- `progress` 是当前的剩余比例。暂停时保留该值并移除 `runningProgress`。
- `runningProgress` 可选，用于逐帧读取最新比例。保持读取函数轻量，避免在其中触发页面构建或 I/O。
- 编辑时传入 `progress: null`。开始、完成、暂停、继续、系统后台恢复和通知由应用管理。

## 设置循环时段

`CircularTimeDial.range` 默认一圈 86,400 秒、步长 60 秒。两个端点均须在 `[0, revolutionSeconds)`，终点早于起点时自动跨午夜。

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
  center: Text(rangeLengthLabel),
)
```

传入 `onRangeChanged` 可拖动整段，并在两端同时变化时一次接收新值。只变化一端时，有对应的 `onStartChanged` 或 `onEndChanged` 则调用该端回调，否则可由 `onRangeChanged` 接收。两端相同时，`fullRange` 区分零时长和整圈。希望保留整圈时需实现 `onFullRangeChanged` 并保存回调值。

## 外观、读屏与触感

- `CircularTimeDialStyle` 可覆盖进度、底轨、短线、把手、刻度的颜色和尺寸。默认值来自 Material `ColorScheme`。
- `marks` 接收比例坐标上的文字、图标和可选图标色。`maxDiameter` 默认 304 逻辑像素，在更窄约束下按可用尺寸布局。
- 用 `handleLabel`、`startHandleLabel` 或 `endHandleLabel` 设置读屏标签。用 `semanticValue` 将秒值转换成带本地化单位的时长或时刻。可编辑把手提供增加和减少动作。
- `onFeedback` 可覆盖默认触感。默认使用 Android 和 iOS 的 Flutter 系统触感，也可自定义为应用自身的轻刻度或微调反馈。传入空操作可关闭触感。
