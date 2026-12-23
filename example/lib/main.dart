import 'package:flutter/material.dart';
import 'package:time_dial_vivid/time_dial_vivid.dart';

void main() => runApp(const TimeDialExampleApp());

/// 示例与站点使用同一套真实 Flutter 表盘。
class TimeDialExampleApp extends StatelessWidget {
  const TimeDialExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 站点嵌入时已有页面标题，独立打开示例仍提供标题栏。
    final embedded = Uri.base.queryParameters['embed'] == '1';
    return MaterialApp(
      title: '圆形时间表盘演示',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'TimeDialDemoSans',
        colorSchemeSeed: const Color(0xFF087E6F),
        scaffoldBackgroundColor: const Color(0xFFF6F8F1),
      ),
      darkTheme: ThemeData(
        fontFamily: 'TimeDialDemoSans',
        colorSchemeSeed: const Color(0xFF087E6F),
        scaffoldBackgroundColor: const Color(0xFF142320),
        brightness: Brightness.dark,
      ),
      home: _DialExample(embedded: embedded),
    );
  }
}

class _DialExample extends StatefulWidget {
  const _DialExample({required this.embedded});

  final bool embedded;

  @override
  State<_DialExample> createState() => _DialExampleState();
}

class _DialExampleState extends State<_DialExample>
    with SingleTickerProviderStateMixin {
  static const _minute = Duration.secondsPerMinute;
  static const _hour = Duration.secondsPerHour;
  static const _day = Duration.secondsPerDay;
  static const _durationMarks = [
    CircularTimeDialMark(0, '0'),
    CircularTimeDialMark(.25, '15'),
    CircularTimeDialMark(.5, '30'),
    CircularTimeDialMark(.75, '45'),
  ];
  static const _rangeMarks = [
    CircularTimeDialMark(0, '0'),
    CircularTimeDialMark(.25, '6'),
    CircularTimeDialMark(.5, '12'),
    CircularTimeDialMark(.75, '18'),
  ];

  // 倒计时表示实际经过的时间，系统减少动效只影响表盘过渡。
  late final _timer = AnimationController(
    vsync: this,
    value: 1,
    animationBehavior: AnimationBehavior.preserve,
  );
  int _seconds = 25 * _minute;
  int _start = 22 * _hour;
  int _end = 6 * _hour + 30 * _minute;
  bool _showProgress = false;
  bool _rangeMode = false;
  bool _fullRange = false;

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  /// 调用方保存剩余进度，表盘只展示传入的比例。
  void _toggleTimer() {
    if (_timer.isAnimating) {
      _timer.stop();
    } else {
      _showProgress = true;
      _timer.duration = Duration(seconds: _seconds);
      _timer.reverse(from: _timer.isDismissed ? 1 : null);
    }
  }

  String _format(int seconds, {bool hours = false}) {
    String pad(int value) => value.toString().padLeft(2, '0');
    if (hours) {
      return '${pad(seconds ~/ _hour)}:${pad(seconds ~/ _minute % 60)}';
    }
    return '${pad(seconds ~/ _minute)}:${pad(seconds % _minute)}';
  }

  Widget _buildDuration(BuildContext context, double maxDiameter) =>
      ListenableBuilder(
        listenable: _timer,
        builder: (context, _) {
          final remaining = (_seconds * _timer.value).ceil();
          final time = _format(remaining);
          return Column(
            children: [
              CircularTimeDial(
                seconds: _seconds,
                revolutionSeconds: _hour,
                maxDiameter: maxDiameter,
                center: Text(
                  time,
                  style: CircularTimeDial.timeTextStyle(context, time),
                ),
                marks: _durationMarks,
                handleLabel: '时长',
                semanticValue: _format,
                progress: _showProgress ? _timer.value : null,
                onChanged: _showProgress
                    ? null
                    : (value) => setState(() => _seconds = value),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [
                  FilledButton(
                    onPressed: _seconds == 0
                        ? null
                        : () => setState(_toggleTimer),
                    child: Text(
                      _timer.isAnimating
                          ? '暂停'
                          : switch (_timer.status) {
                              AnimationStatus.dismissed => '重新开始',
                              AnimationStatus.reverse => '继续',
                              _ => '开始',
                            },
                    ),
                  ),
                  TextButton(
                    onPressed: !_showProgress
                        ? null
                        : () => setState(() {
                            _showProgress = false;
                            _timer.value = 1;
                          }),
                    child: const Text('重置'),
                  ),
                ],
              ),
            ],
          );
        },
      );

  Widget _buildRange(BuildContext context, double maxDiameter) {
    final time = _format(
      _fullRange ? _day : (_end - _start) % _day,
      hours: true,
    );
    return Column(
      children: [
        CircularTimeDial.range(
          startSeconds: _start,
          endSeconds: _end,
          maxDiameter: maxDiameter,
          fullRange: _fullRange,
          onFullRangeChanged: (value) => setState(() => _fullRange = value),
          onRangeChanged: (value) => setState(() {
            _start = value.startSeconds;
            _end = value.endSeconds;
          }),
          startHandleLabel: '开始时刻',
          endHandleLabel: '结束时刻',
          semanticValue: (value) => _format(value, hours: true),
          marks: _rangeMarks,
          center: Text(
            time,
            style: CircularTimeDial.timeTextStyle(context, time),
          ),
        ),
        Text('${_format(_start, hours: true)} – ${_format(_end, hours: true)}'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.embedded ? null : AppBar(title: const Text('圆形时间表盘演示')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 窄高的网页嵌入区优先让表盘和按钮同屏，极小高度仍可纵向滚动。
          final maxDiameter = (constraints.maxHeight - 150).clamp(
            140.0,
            CircularTimeDial.defaultDiameter,
          );
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('时长')),
                      ButtonSegment(value: true, label: Text('起止时段')),
                    ],
                    selected: {_rangeMode},
                    onSelectionChanged: (value) =>
                        setState(() => _rangeMode = value.single),
                  ),
                  const SizedBox(height: 16),
                  if (_rangeMode)
                    _buildRange(context, maxDiameter)
                  else
                    _buildDuration(context, maxDiameter),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
