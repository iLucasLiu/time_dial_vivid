# 独立演示

在本目录执行以下命令，在 Chrome 中打开可操作的圆形表盘。

```bash
flutter pub get
flutter run -d chrome
```

拖动默认的 25 分钟把手，开始计时并尝试暂停和重置。切换到「起止时段」可编辑默认的 22:00–06:30，也可拖动中间的高亮弧。放大字体或缩窄窗口后，控件和表盘仍按可用空间布局。

`flutter test --no-pub` 检查倒计时和窄宽度时段显示。[展示页](../site/README.md)加载的是该示例的 Web Release。公开示例使用通用包名与标题。
