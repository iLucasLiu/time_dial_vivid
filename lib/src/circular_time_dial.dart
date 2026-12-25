import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'material_compat.dart';

/// 内圈按一圈中的比例放置数字，可在数字朝圆心一侧附加图标。
class CircularTimeDialMark {
  const CircularTimeDialMark(
    this.turn,
    this.label, {
    this.icon,
    this.iconColor,
  });

  final double turn;
  final String label;
  final IconData? icon;
  final Color? iconColor;
}

/// 线宽和短线尺寸按直径计算，使同一表盘可用于不同窗口尺寸。
class CircularTimeDialStyle {
  const CircularTimeDialStyle({
    this.progressColor,
    this.trackColor,
    this.handleColor,
    this.stripeColor,
    this.markColor,
    this.strokeRatio = _defaultStrokeRatio,
    this.stripeLengthRatio = .024,
    this.stripeWidth = 1.2,
    this.stripeCount = 144,
    this.innerTickCount = 24,
    this.innerDotsPerTick = 3,
  }) : assert(strokeRatio > 0 && strokeRatio <= .15),
       assert(stripeLengthRatio >= 0),
       assert(stripeWidth > 0),
       assert(stripeCount >= 0),
       assert(innerTickCount >= 0),
       assert(innerDotsPerTick >= 0);

  static const _defaultStrokeRatio = .095;

  final Color? progressColor;
  final Color? trackColor;
  final Color? handleColor;
  final Color? stripeColor;
  final Color? markColor;
  final double strokeRatio;
  final double stripeLengthRatio;
  final double stripeWidth;
  final int stripeCount;
  final int innerTickCount;
  final int innerDotsPerTick;
}

/// 刻度变化与进入微调使用不同的触感。
enum CircularTimeDialFeedback { selection, fineAdjustment }

/// 受控时长表盘或循环时段表盘。调用者持有当前值及计时状态。
class CircularTimeDial extends StatefulWidget {
  /// 空间充足时使用的表盘直径。
  static const defaultDiameter = 304.0;

  /// 默认弧带内径与表盘直径的比例，供叠放在表盘内的内容使用。
  static const defaultInnerDiameterRatio =
      2 * _trackRadiusRatio - CircularTimeDialStyle._defaultStrokeRatio;

  /// 中心内容所占直径的比例，供需要对齐中心内容的调用方使用。
  static const centerWidthRatio = .55;

  /// 带小时的时间稍小，短时间保持原字号，数字仍使用等宽字形。
  static TextStyle timeTextStyle(BuildContext context, String time) =>
      TextStyle(
        fontSize: time.length > 5 ? 42 : 48,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
        letterSpacing: -2,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  const CircularTimeDial({
    super.key,
    required this.seconds,
    required this.revolutionSeconds,
    required this.center,
    this.onChanged,
    this.handleLabel,
    this.handleIcon = Icons.circle_rounded,
    this.handleWrapper,
    this.progress,
    this.runningProgress,
    this.zeroControl,
    this.stepSeconds = 1,
    this.enableFineAdjustment = true,
    this.marks = const [],
    this.style = const CircularTimeDialStyle(),
    this.semanticValue,
    this.onFeedback,
    this.maxDiameter = defaultDiameter,
  }) : assert(seconds >= 0),
       assert(stepSeconds > 0 && revolutionSeconds > 0),
       assert(revolutionSeconds % stepSeconds == 0),
       assert(progress == null || (progress >= 0 && progress <= 1)),
       assert(maxDiameter > 0),
       startSeconds = null,
       onStartChanged = null,
       onRangeChanged = null,
       fullRange = false,
       onFullRangeChanged = null,
       startHandleLabel = null,
       startHandleIcon = Icons.play_arrow_rounded;

  const CircularTimeDial.range({
    super.key,
    required int this.startSeconds,
    required int endSeconds,
    required this.center,
    this.onStartChanged,
    ValueChanged<int>? onEndChanged,
    this.onRangeChanged,
    this.fullRange = false,
    this.onFullRangeChanged,
    this.startHandleLabel,
    String? endHandleLabel,
    this.startHandleIcon = Icons.hotel_rounded,
    IconData endHandleIcon = Icons.notifications_rounded,
    this.revolutionSeconds = Duration.secondsPerDay,
    this.stepSeconds = Duration.secondsPerMinute,
    this.marks = const [],
    this.style = const CircularTimeDialStyle(),
    this.semanticValue,
    this.onFeedback,
    this.maxDiameter = defaultDiameter,
  }) : assert(stepSeconds > 0 && revolutionSeconds > 0),
       assert(revolutionSeconds % stepSeconds == 0),
       assert(startSeconds >= 0 && startSeconds < revolutionSeconds),
       assert(endSeconds >= 0 && endSeconds < revolutionSeconds),
       assert(!fullRange || startSeconds == endSeconds),
       assert(maxDiameter > 0),
       seconds = endSeconds,
       onChanged = onEndChanged,
       handleLabel = endHandleLabel,
       handleIcon = endHandleIcon,
       handleWrapper = null,
       progress = null,
       runningProgress = null,
       enableFineAdjustment = false,
       zeroControl = null;

  /// 时长可超过当前档位上限，开始拖动时才进入当前档位的取值范围。
  final int seconds;
  final int? startSeconds;
  final int revolutionSeconds;
  final int stepSeconds;
  final bool enableFineAdjustment;
  final ValueChanged<int>? onChanged;
  final ValueChanged<int>? onStartChanged;

  /// 提供回调时可拖动高亮段，原子更新首尾以保持时段长度。
  final ValueChanged<({int startSeconds, int endSeconds})>? onRangeChanged;

  /// 首尾同一时刻时，用独立标记区分零时长和完整的一圈。
  final bool fullRange;
  final ValueChanged<bool>? onFullRangeChanged;
  final String? handleLabel;
  final String? startHandleLabel;
  final IconData handleIcon;
  final IconData startHandleIcon;

  /// 可在不改变触控区的情况下，为时长把手的可见部分添加引导。
  final Widget Function(Widget handle)? handleWrapper;

  /// 有剩余比例时切换为进度展示，暂停时传入相同的比例。
  final double? progress;

  /// 运行时逐帧取真实剩余比例，只刷新圆弧的绘制。
  final double Function()? runningProgress;

  /// 编辑时可在零刻度朝圆心的一侧放入表盘单位操作。
  final Widget? zeroControl;
  final List<CircularTimeDialMark> marks;
  final CircularTimeDialStyle style;
  final Widget center;
  final String Function(int seconds)? semanticValue;
  final double maxDiameter;

  /// 覆盖 Flutter 默认触感，可接入宿主的触感通道或传入空操作关闭。
  final Future<void> Function(CircularTimeDialFeedback feedback)? onFeedback;

  @override
  State<CircularTimeDial> createState() => _CircularTimeDialState();
}

const _fullTurn = 2 * math.pi;
const _trackRadiusRatio = .42;
const _wrapDetent = 12 / 360;

Offset _dialPoint(Offset center, double radius, double turn) =>
    center +
    Offset(math.sin(turn * _fullTurn), -math.cos(turn * _fullTurn)) * radius;

double _innerTickOuterRadius(double diameter, double strokeRatio) =>
    diameter * (_trackRadiusRatio - strokeRatio / 2 - .012);

double _handleHitSize(double diameter) => math.min(44, diameter * .16);

double _dialAngle(Offset vector) => math.atan2(vector.dx, -vector.dy);

enum _DialTarget { start, end, range }

typedef _DialRange = ({int startSeconds, int endSeconds, bool fullRange});

/// 保留另一端的展开角度，推过午夜时也能在同一方向继续拖动。
class _DialRangeDrag {
  _DialRangeDrag(this.initial, this.other) : selected = initial;

  final _DialRange initial;
  _DialRange selected;
  int? other;
}

/// 数字沿各自的径向对齐，整圈共用同一个缩放比例。
class _DialLabel {
  const _DialLabel(this.mark, this.style, this.size, this.anchor, this.radial);

  final CircularTimeDialMark mark;
  final TextStyle style;
  final Size size;
  final Offset anchor;
  final Offset radial;

  Rect rectAt(double scale) {
    final halfExtent =
        (radial.dx.abs() * size.width + radial.dy.abs() * size.height) / 2;
    return Rect.fromCenter(
      center: anchor - radial * (halfExtent * scale),
      width: size.width * scale,
      height: size.height * scale,
    );
  }
}

/// 一次手势保留未吸附的原始值，避免快速滑动和反向时累积舍入误差。
class _DialDrag {
  _DialDrag({
    required this.target,
    required this.pointer,
    required this.center,
    required int initial,
    required this.angle,
    required this.position,
    this.range,
    int? unwrapped,
  }) : original = initial,
       selected = initial,
       raw = (unwrapped ?? initial).toDouble();

  final _DialTarget target;
  final int pointer;
  final Offset center;
  final int original;
  final _DialRangeDrag? range;
  int selected;
  double raw;
  double? angle;
  final Offset position;
  double overtravel = 0;
  bool moved = false;
  bool fine = false;
}

class _CircularTimeDialState extends State<CircularTimeDial>
    with SingleTickerProviderStateMixin {
  final _surfaceKey = GlobalKey();
  // 密集刻度共用同一节奏，避免快速拖动时积累触感。
  static const _minimumTickIntervalMs = 24;
  final _feedbackClock = Stopwatch()..start();
  int? _lastSelectionTick;
  _DialDrag? _drag;
  Timer? _hold;
  double? _lastProgress;
  final _frameProgress = ValueNotifier<double>(0);
  late final Ticker _progressTicker = createTicker((_) => _sampleProgress());

  bool get _isRange => widget.startSeconds != null;

  _DialRange get _range => (
    startSeconds: widget.startSeconds!,
    endSeconds: widget.seconds,
    fullRange: widget.fullRange,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncProgressTicker();
  }

  @override
  void didUpdateWidget(covariant CircularTimeDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    _lastProgress = oldWidget.progress ?? _lastProgress;
    if (oldWidget.revolutionSeconds != widget.revolutionSeconds ||
        oldWidget.stepSeconds != widget.stepSeconds ||
        oldWidget.enableFineAdjustment != widget.enableFineAdjustment ||
        (oldWidget.startSeconds == null) != (widget.startSeconds == null) ||
        widget.progress != null) {
      _clearDrag();
    }
    _syncProgressTicker();
  }

  void _syncProgressTicker() {
    if (!_animateProgress) {
      _progressTicker.stop();
      return;
    }
    if (!_progressTicker.isActive) {
      _sampleProgress();
      if (_frameProgress.value > 0) _progressTicker.start();
    }
  }

  bool get _animateProgress =>
      widget.progress != null &&
      widget.runningProgress != null &&
      !MediaQuery.disableAnimationsOf(context);

  void _sampleProgress() {
    final progress = widget.runningProgress!().clamp(0.0, 1.0);
    _frameProgress.value = progress;
    if (progress == 0) _progressTicker.stop();
  }

  @override
  void dispose() {
    _clearDrag();
    _progressTicker.dispose();
    _frameProgress.dispose();
    super.dispose();
  }

  void _clearDrag() {
    _hold?.cancel();
    _hold = null;
    _drag = null;
  }

  int _secondsFor(_DialTarget target) => switch (target) {
    _DialTarget.start => widget.startSeconds!,
    _DialTarget.end => widget.seconds,
    _DialTarget.range => 0,
  };

  ValueChanged<int>? _callbackFor(_DialTarget target) =>
      target == _DialTarget.start ? widget.onStartChanged : widget.onChanged;

  Offset _localPosition(PointerEvent event) =>
      (_surfaceKey.currentContext!.findRenderObject()! as RenderBox)
          .globalToLocal(event.position);

  /// 把活动端展开到另一端附近，区分同一时刻的零圈和满圈。
  ({int value, int other}) _rangeEndpoint(_DialTarget target) {
    final isStart = target == _DialTarget.start;
    final fixed = isStart ? widget.seconds : widget.startSeconds!;
    final period = widget.revolutionSeconds;
    final length = widget.fullRange
        ? period
        : (widget.seconds - widget.startSeconds!) % period;
    return (value: fixed + (isStart ? -length : length), other: fixed);
  }

  ({_DialRange selection, int other, int active}) _moveRangeEndpoint(
    _DialTarget target,
    int active,
    int other,
  ) {
    final isStart = target == _DialTarget.start;
    final period = widget.revolutionSeconds;
    final maximumLength = widget.onFullRangeChanged != null || widget.fullRange
        ? period
        : period - widget.stepSeconds;
    final otherTarget = isStart ? _DialTarget.end : _DialTarget.start;
    if (widget.onRangeChanged != null || _callbackFor(otherTarget) != null) {
      // 到零圈或满圈以后继续移动时，超出的距离交给另一端一起移动。
      other = isStart
          ? other.clamp(active, active + maximumLength)
          : other.clamp(active - maximumLength, active);
    } else {
      active = isStart
          ? active.clamp(other - maximumLength, other)
          : active.clamp(other, other + maximumLength);
    }
    final start = isStart ? active : other;
    final end = isStart ? other : active;
    return (
      selection: (
        startSeconds: start % period,
        endSeconds: end % period,
        fullRange: end - start == period,
      ),
      other: other,
      active: active,
    );
  }

  void _begin(PointerDownEvent event, _DialTarget target, Offset center) {
    if (_drag != null || event.buttons != kPrimaryButton) return;
    final position = _localPosition(event);
    final initial = _secondsFor(target);
    final endpoint = _isRange && target != _DialTarget.range
        ? _rangeEndpoint(target)
        : null;
    final drag = _DialDrag(
      target: target,
      pointer: event.pointer,
      center: center,
      initial: initial,
      angle: _dialAngle(position - center),
      position: position,
      range: _isRange ? _DialRangeDrag(_range, endpoint?.other) : null,
      unwrapped: endpoint?.value,
    );
    _drag = drag;
    if (!widget.enableFineAdjustment ||
        widget.revolutionSeconds <= Duration.secondsPerMinute) {
      return;
    }
    _hold = Timer(kLongPressTimeout, () {
      setState(() => drag.fine = true);
      unawaited(_playFeedback(CircularTimeDialFeedback.fineAdjustment));
    });
  }

  void _move(PointerMoveEvent event, double diameter) {
    final drag = _drag;
    if (drag == null || drag.pointer != event.pointer) return;
    final position = _localPosition(event);
    if (!drag.moved) {
      if ((position - drag.position).distance < (drag.fine ? 1 : 5)) return;
      // 切换到小档位后，首次真正移动才将超出范围的旧时长纳入新档。
      if (!_isRange) {
        drag.raw = drag.raw.clamp(0, widget.revolutionSeconds).toDouble();
      }
      drag.moved = true;
      _hold?.cancel();
    }
    final vector = position - drag.center;
    if (vector.distance < diameter * .16) {
      // 穿过圆心时角度不稳定，回到表盘外侧后再继续累计。
      drag.angle = null;
      return;
    }
    final previous = drag.angle;
    final angle = _dialAngle(vector);
    drag.angle = angle;
    if (previous == null) return;
    final turns = ((angle - previous) / _fullTurn + .5) % 1 - .5;
    if (turns == 0) return;
    final sensitivity = drag.fine
        ? diameter * _trackRadiusRatio * _fullTurn / 6 * widget.stepSeconds
        : widget.revolutionSeconds.toDouble();
    final next = drag.raw + turns * sensitivity;
    if (_isRange) {
      drag.raw = next;
    } else {
      _moveDuration(drag, next, sensitivity);
    }
    final snapped =
        (drag.raw / widget.stepSeconds).round() * widget.stepSeconds;
    // 数字与触感按刻度更新，弧带和把手保留指针的连续位置。
    if (!_isRange) setState(() {});
    _updateDrag(drag, snapped);
  }

  void _updateDrag(_DialDrag drag, int seconds) {
    final range = drag.range;
    if (range == null) {
      if (seconds == drag.selected) return;
      drag.selected = seconds;
      _callbackFor(drag.target)?.call(seconds);
    } else {
      final limit = widget.revolutionSeconds;
      final _DialRange selection;
      if (drag.target == _DialTarget.range) {
        // 整段平移时共享一个偏移量，保持跨午夜和满圈的时长。
        selection = (
          startSeconds: (range.initial.startSeconds + seconds) % limit,
          endSeconds: (range.initial.endSeconds + seconds) % limit,
          fullRange: range.initial.fullRange,
        );
      } else {
        final update = _moveRangeEndpoint(drag.target, seconds, range.other!);
        range.other = update.other;
        if (seconds != update.active) drag.raw = update.active.toDouble();
        selection = update.selection;
      }
      if (selection == range.selected) return;
      _emitRange(range.selected, selection);
      range.selected = selection;
    }
    unawaited(_playFeedback(CircularTimeDialFeedback.selection));
  }

  void _emitRange(_DialRange previous, _DialRange next) {
    if (next.fullRange != previous.fullRange) {
      widget.onFullRangeChanged?.call(next.fullRange);
    }
    final startChanged = next.startSeconds != previous.startSeconds;
    final endChanged = next.endSeconds != previous.endSeconds;
    if (!startChanged && !endChanged) return;
    final changeBoth = widget.onRangeChanged;
    if (changeBoth != null &&
        (startChanged && endChanged ||
            startChanged && widget.onStartChanged == null ||
            endChanged && widget.onChanged == null)) {
      changeBoth((
        startSeconds: next.startSeconds,
        endSeconds: next.endSeconds,
      ));
      return;
    }
    if (startChanged) widget.onStartChanged?.call(next.startSeconds);
    if (endChanged) widget.onChanged?.call(next.endSeconds);
  }

  /// 满圈保留一段角度作为卡点；反向移动时立即退出卡点。
  void _moveDuration(_DialDrag drag, double next, double sensitivity) {
    final maximum = widget.revolutionSeconds;
    if (next <= maximum) {
      drag.overtravel = 0;
      drag.raw = math.max(0, next);
      return;
    }
    drag.raw = maximum.toDouble();
    drag.overtravel += (next - maximum) / sensitivity;
    if (drag.overtravel >= _wrapDetent) {
      drag.raw = 0;
      drag.overtravel = 0;
    }
  }

  void _end(PointerEvent event, {bool cancelled = false}) {
    final drag = _drag;
    if (drag == null || drag.pointer != event.pointer) return;
    _clearDrag();
    if (drag.fine || drag.moved) setState(() {});
    if (!cancelled) return;
    final range = drag.range;
    if (range != null && range.selected != range.initial) {
      _emitRange(range.selected, range.initial);
    } else if (range == null && drag.original != drag.selected) {
      _callbackFor(drag.target)?.call(drag.original);
    }
  }

  /// 读屏的增减动作使用与拖动相同的步长和循环范围。
  int _adjustedSeconds(int current, int direction) {
    final limit = widget.revolutionSeconds;
    final next = current.clamp(0, limit) + direction * widget.stepSeconds;
    return next.clamp(0, limit);
  }

  _DialRange _adjustedRange(_DialTarget target, int direction) {
    final endpoint = _rangeEndpoint(target);
    return _moveRangeEndpoint(
      target,
      endpoint.value + direction * widget.stepSeconds,
      endpoint.other,
    ).selection;
  }

  void _adjust(_DialTarget handle, int seconds, _DialRange? range) {
    if (range == null) {
      _callbackFor(handle)?.call(seconds);
    } else {
      _emitRange(_range, range);
    }
    unawaited(_playFeedback(CircularTimeDialFeedback.selection));
  }

  /// 触感服务不可用时，继续更新表盘和读屏值。
  Future<void> _playFeedback(CircularTimeDialFeedback feedback) async {
    if (feedback == CircularTimeDialFeedback.selection) {
      final now = _feedbackClock.elapsedMilliseconds;
      final last = _lastSelectionTick;
      if (last != null && now - last < _minimumTickIntervalMs) return;
      _lastSelectionTick = now;
    }
    try {
      final callback = widget.onFeedback;
      if (callback != null) {
        await callback(feedback);
      } else if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        await switch (feedback) {
          CircularTimeDialFeedback.selection => HapticFeedback.selectionClick(),
          CircularTimeDialFeedback.fineAdjustment =>
            HapticFeedback.heavyImpact(),
        };
      }
    } on PlatformException {
      // 触感服务失败时仍可操作表盘。
    } on MissingPluginException {
      // 没有注册触感通道时保持静默。
    }
  }

  String _describeSeconds(int seconds) =>
      widget.semanticValue?.call(seconds) ?? '$seconds';

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final diameter = math.min(
        widget.maxDiameter,
        math.min(constraints.maxWidth, constraints.maxHeight),
      );
      if (diameter <= 0) return const SizedBox.shrink();
      return SizedBox.square(
        key: _surfaceKey,
        dimension: diameter,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.progress == null ? 1.0 : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          builder: (context, editOpacity, center) {
            // 区间双把手沿用原来的跨午夜约束。单把手在选值时从当前画面平滑过渡。
            if (_isRange) {
              return _dial(context, diameter, editOpacity, center!, 0);
            }
            final limit = widget.revolutionSeconds;
            final dragging = _drag?.moved == true;
            final turn =
                (dragging ? _drag!.raw : widget.seconds).clamp(0, limit) /
                limit;
            return TweenAnimationBuilder<double>(
              tween: Tween(end: turn),
              duration:
                  dragging ||
                      widget.progress != null ||
                      MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (context, position, _) => _dial(
                context,
                diameter,
                editOpacity,
                center!,
                dragging ? turn : position,
              ),
            );
          },
          child: SizedBox(
            width: diameter * CircularTimeDial.centerWidthRatio,
            height: diameter * .40,
            child: FittedBox(fit: BoxFit.scaleDown, child: widget.center),
          ),
        ),
      );
    },
  );

  Widget _dial(
    BuildContext context,
    double diameter,
    double editOpacity,
    Widget centerContent,
    double turn,
  ) {
    final colors = Theme.of(context).colorScheme;
    final style = widget.style;
    final arcColor = style.progressColor ?? colors.primary;
    final stripeBaseColor = style.stripeColor ?? colors.onPrimary;
    final stripeColor = stripeBaseColor.withValues(
      alpha: stripeBaseColor.a * .09,
    );
    final handleColor =
        style.handleColor ??
        stripeBaseColor.withValues(alpha: stripeBaseColor.a * .40);
    final markColor = style.markColor ?? colors.onSurfaceVariant;
    final center = Offset(diameter / 2, diameter / 2);
    final labels = editOpacity > 0
        ? [
            for (final mark in widget.marks)
              _measureLabel(mark, center, diameter, markColor),
          ]
        : const <_DialLabel>[];
    final labelScale = _fitLabels(labels, diameter);
    final radius = diameter * _trackRadiusRatio;
    final limit = widget.revolutionSeconds;
    final start = (widget.startSeconds ?? 0) / limit;
    final end = _isRange ? widget.seconds.clamp(0, limit) / limit : turn;
    final length = widget.fullRange
        ? 1.0
        : (_isRange ? (end - start) % 1 : end);
    final handleWidth = diameter * style.strokeRatio;
    final touchingGap = 2 * math.asin(handleWidth / (2 * radius)) / _fullTurn;
    final gap = math.min(length, 1 - length);
    // 圆形把手的中心距离至少等于直径，弧带接到显示位置以保持连续。
    final shift = _isRange && gap < touchingGap
        ? (touchingGap - gap) / 2 * (length > .5 ? -1 : 1)
        : 0.0;
    final displayStart = start - shift;
    // 满圈也在把手中心收尾，由两个相切的圆头画出接缝。
    final displayLength = length + 2 * shift;
    final startPoint = _dialPoint(center, radius, displayStart);
    final endPoint = _dialPoint(center, radius, end + shift);
    final remaining = widget.progress ?? _lastProgress ?? displayLength;
    final rangeDraggable = widget.onRangeChanged != null && displayLength > 0;
    final animatedProgress = _animateProgress ? _frameProgress : null;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: _dragSurface(
            _DialTarget.range,
            diameter,
            enabled: rangeDraggable,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _DialPainter(
                  start: displayStart,
                  length: lerpDouble(remaining, displayLength, editOpacity)!,
                  editLength: displayLength,
                  animatedProgress: animatedProgress,
                  editOpacity: editOpacity,
                  style: style,
                  trackColor:
                      style.trackColor ?? arcColor.withValues(alpha: .18),
                  arcColor: arcColor,
                  stripeColor: stripeColor,
                  markColor: markColor,
                  marks: widget.marks,
                  rangeDraggable: rangeDraggable,
                  diameter: diameter,
                ),
              ),
            ),
          ),
        ),
        if (labels.isNotEmpty)
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Opacity(
                  opacity: editOpacity,
                  child: Stack(
                    children: [
                      for (final label in labels)
                        ..._mark(label, labelScale, diameter, markColor),
                    ],
                  ),
                ),
              ),
            ),
          ),
        centerContent,
        if (editOpacity > 0 && widget.zeroControl != null)
          Positioned(
            top: diameter * .154,
            left: diameter * .36,
            width: diameter * .28,
            height: math.min(44.0, diameter * .18),
            child: IgnorePointer(
              ignoring: widget.progress != null,
              child: ExcludeSemantics(
                excluding: widget.progress != null,
                child: Opacity(
                  opacity: editOpacity,
                  child: widget.zeroControl!,
                ),
              ),
            ),
          ),
        if (editOpacity > 0) ...[
          if (_isRange)
            _handle(
              _DialTarget.start,
              startPoint,
              diameter,
              arcColor,
              handleColor,
              editOpacity,
            ),
          _handle(
            _DialTarget.end,
            endPoint,
            diameter,
            arcColor,
            handleColor,
            editOpacity,
          ),
        ],
      ],
    );
  }

  _DialLabel _measureLabel(
    CircularTimeDialMark mark,
    Offset center,
    double diameter,
    Color color,
  ) {
    final radius = _innerTickOuterRadius(diameter, widget.style.strokeRatio);
    final quarter = mark.turn * 4;
    final isCardinal = (quarter - quarter.round()).abs() < .001;
    final primaryColor =
        widget.style.markColor ?? Theme.of(context).colorScheme.onSurface;
    final labelColor = isCardinal
        ? primaryColor.withValues(alpha: primaryColor.a * .80)
        : color.withValues(alpha: color.a * .60);
    final labelStyle = TextStyle(
      color: labelColor,
      fontWeight: isCardinal ? FontWeight.w600 : FontWeight.w400,
      fontSize: diameter * .043,
    );
    final text = TextPainter(
      text: TextSpan(
        text: mark.label,
        style: DefaultTextStyle.of(context).style.merge(labelStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = text.size;
    text.dispose();
    final radial = _dialPoint(Offset.zero, 1, mark.turn);
    // 字形上下留白比左右多，略回补后让可见外缘和圆点同圆。
    final opticalOffset =
        diameter * (.0065 * radial.dx.abs() + .015 * radial.dy.abs());
    final anchor = center + radial * (radius + opticalOffset);
    return _DialLabel(mark, labelStyle, size, anchor, radial);
  }

  double _fitLabels(List<_DialLabel> labels, double diameter) {
    var scale = 1.0;
    for (final label in labels) {
      scale = math.min(scale, diameter * .075 / label.size.width);
      scale = math.min(scale, diameter * .056 / label.size.height);
    }
    return scale;
  }

  Iterable<Widget> _mark(
    _DialLabel label,
    double scale,
    double diameter,
    Color color,
  ) sync* {
    final mark = label.mark;
    final rect = label.rectAt(scale);
    yield Positioned.fromRect(
      rect: rect,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(mark.label, maxLines: 1, style: label.style),
      ),
    );
    if (mark.icon == null) return;
    // 图标始终朝向圆心，底部的太阳因此位于 12 的上方。
    final iconPosition = _dialPoint(rect.center, -diameter * .061, mark.turn);
    final iconSize = diameter * .044;
    yield Positioned(
      left: iconPosition.dx - iconSize / 2,
      top: iconPosition.dy - iconSize / 2,
      child: Icon(mark.icon, size: iconSize, color: mark.iconColor ?? color),
    );
  }

  Widget _dragSurface(
    _DialTarget target,
    double diameter, {
    required bool enabled,
    required Widget child,
  }) {
    if (!enabled) return child;
    return RawGestureDetector(
      // 只在把手或高亮弧段抢先识别，空白区域仍可滚动外层页面。
      gestures: {
        EagerGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
              EagerGestureRecognizer.new,
              (_) {},
            ),
      },
      child: Listener(
        behavior: target == _DialTarget.range
            ? HitTestBehavior.deferToChild
            : HitTestBehavior.opaque,
        onPointerDown: (event) =>
            _begin(event, target, Offset(diameter / 2, diameter / 2)),
        onPointerMove: (event) => _move(event, diameter),
        onPointerUp: _end,
        onPointerCancel: (event) => _end(event, cancelled: true),
        child: child,
      ),
    );
  }

  Widget _handle(
    _DialTarget handle,
    Offset position,
    double diameter,
    Color arcColor,
    Color iconColor,
    double opacity,
  ) {
    final isStart = handle == _DialTarget.start;
    final enabled =
        widget.progress == null &&
        (_callbackFor(handle) != null || widget.onRangeChanged != null);
    final seconds = _secondsFor(handle);
    final rangeUp = _isRange ? _adjustedRange(handle, 1) : null;
    final rangeDown = _isRange ? _adjustedRange(handle, -1) : null;
    final increased = rangeUp == null
        ? _adjustedSeconds(seconds, 1)
        : (isStart ? rangeUp.startSeconds : rangeUp.endSeconds);
    final decreased = rangeDown == null
        ? _adjustedSeconds(seconds, -1)
        : (isStart ? rangeDown.startSeconds : rangeDown.endSeconds);
    final canIncrease =
        enabled && (rangeUp == null ? increased != seconds : rangeUp != _range);
    final canDecrease =
        enabled &&
        (rangeDown == null ? decreased != seconds : rangeDown != _range);
    final visualSize = diameter * widget.style.strokeRatio;
    final hitSize = _isRange
        ? math.min(_handleHitSize(diameter), visualSize * 1.75)
        : _handleHitSize(diameter);
    final fine = _drag?.target == handle && _drag!.fine;
    final icon = isStart ? widget.startHandleIcon : widget.handleIcon;
    final iconScale = icon == Icons.circle_rounded ? .79 : .61;
    final cap = Container(
      width: visualSize,
      height: visualSize,
      decoration: BoxDecoration(shape: BoxShape.circle, color: arcColor),
      child: Icon(
        icon,
        color: iconColor,
        size: visualSize * (fine ? iconScale + .06 : iconScale),
      ),
    );
    return Positioned(
      key: ValueKey(handle),
      left: position.dx - hitSize / 2,
      top: position.dy - hitSize / 2,
      width: hitSize,
      height: hitSize,
      child: IgnorePointer(
        ignoring: !enabled,
        child: Semantics(
          excludeSemantics: !enabled,
          slider: enabled,
          label: isStart ? widget.startHandleLabel : widget.handleLabel,
          value: enabled ? _describeSeconds(seconds) : null,
          increasedValue: canIncrease ? _describeSeconds(increased) : null,
          decreasedValue: canDecrease ? _describeSeconds(decreased) : null,
          onIncrease: canIncrease
              ? () => _adjust(handle, increased, rangeUp)
              : null,
          onDecrease: canDecrease
              ? () => _adjust(handle, decreased, rangeDown)
              : null,
          // 圆形点击区让相切的把手中心可以分别抓住，斜向相贴也不会截走对方的手势。
          child: ClipOval(
            child: _dragSurface(
              handle,
              diameter,
              enabled: enabled,
              child: Center(
                child: Opacity(
                  opacity: opacity,
                  child: enabled ? widget.handleWrapper?.call(cap) ?? cap : cap,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.start,
    required this.length,
    required this.editLength,
    required this.animatedProgress,
    required this.editOpacity,
    required this.style,
    required this.trackColor,
    required this.arcColor,
    required this.stripeColor,
    required this.markColor,
    required this.marks,
    required this.rangeDraggable,
    required this.diameter,
  }) : super(repaint: animatedProgress);

  final double start;
  final double length;
  final double editLength;
  final ValueNotifier<double>? animatedProgress;
  final double editOpacity;
  final CircularTimeDialStyle style;
  final Color trackColor;
  final Color arcColor;
  final Color stripeColor;
  final Color markColor;
  final List<CircularTimeDialMark> marks;
  final bool rangeDraggable;
  final double diameter;

  @override
  bool hitTest(Offset position) {
    if (!rangeDraggable) return false;
    final vector = position - Offset(diameter / 2, diameter / 2);
    if ((vector.distance - diameter * _trackRadiusRatio).abs() >
        diameter * style.strokeRatio / 2) {
      return false;
    }
    return (_dialAngle(vector) / _fullTurn - start) % 1 <= length;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animatedProgress?.value;
    final length = progress == null
        ? this.length
        : lerpDouble(progress, editLength, editOpacity)!;
    final center = size.center(Offset.zero);
    final radius = size.width * _trackRadiusRatio;
    final stroke = size.width * style.strokeRatio;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawCircle(center, radius, paint);
    if (length > 0) {
      paint.color = arcColor;
      if (length >= 1) {
        canvas.drawCircle(center, radius, paint);
      } else {
        canvas.drawArc(
          rect,
          (start - .25) * _fullTurn,
          length * _fullTurn,
          false,
          paint,
        );
      }
    }
    if (editOpacity == 0) return;
    paint
      ..strokeCap = StrokeCap.round
      ..strokeWidth = style.stripeWidth
      ..color = stripeColor.withValues(alpha: stripeColor.a * editOpacity);
    final halfStripe =
        math.min(size.width * style.stripeLengthRatio, stroke * .8) / 2;
    final handleClearance = stroke / (2 * radius * _fullTurn);
    for (var i = 0; i < style.stripeCount; i++) {
      final turn = (i + .5) / style.stripeCount;
      // 短线相对十二点固定，移动首尾时只露出或收起经过的短线。
      final offsetInArc = (turn - start) % 1;
      if (offsetInArc < handleClearance ||
          offsetInArc > length - handleClearance) {
        continue;
      }
      canvas.drawLine(
        _dialPoint(center, radius - halfStripe, turn),
        _dialPoint(center, radius + halfStripe, turn),
        paint,
      );
    }
    _paintInnerScale(canvas, size.width, center);
  }

  void _paintInnerScale(Canvas canvas, double diameter, Offset center) {
    final count = style.innerTickCount;
    if (count == 0) return;
    final dotRadius = diameter * .0025;
    final labeled = <int>{};
    for (final mark in marks) {
      final index = (mark.turn % 1) * count;
      if ((index - index.round()).abs() < .001) {
        labeled.add(index.round() % count);
      }
    }
    final tickPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1
      ..color = markColor.withValues(alpha: markColor.a * .43 * editOpacity);
    final dotPaint = Paint()
      ..color = markColor.withValues(alpha: markColor.a * .32 * editOpacity);
    final outerRadius = _innerTickOuterRadius(diameter, style.strokeRatio);
    final innerRadius = outerRadius - diameter * .017;
    for (var i = 0; i < count; i++) {
      final turn = i / count;
      if (!labeled.contains(i)) {
        canvas.drawLine(
          _dialPoint(center, innerRadius, turn),
          _dialPoint(center, outerRadius, turn),
          tickPaint,
        );
      }
      // 只在数字旁留出一点空隙，三个点仍等分剩余的小弧段。
      final first = labeled.contains(i) ? .235 : 0.0;
      final last = labeled.contains((i + 1) % count) ? .765 : 1.0;
      for (var dot = 1; dot <= style.innerDotsPerTick; dot++) {
        final fraction =
            first + (last - first) * dot / (style.innerDotsPerTick + 1);
        canvas.drawCircle(
          _dialPoint(center, outerRadius, (i + fraction) / count),
          dotRadius,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) =>
      start != oldDelegate.start ||
      length != oldDelegate.length ||
      editLength != oldDelegate.editLength ||
      animatedProgress != oldDelegate.animatedProgress ||
      editOpacity != oldDelegate.editOpacity ||
      // 宿主重建时可能重新传入相同样式，只在实际绘制参数变化时重画。
      style.strokeRatio != oldDelegate.style.strokeRatio ||
      style.stripeLengthRatio != oldDelegate.style.stripeLengthRatio ||
      style.stripeWidth != oldDelegate.style.stripeWidth ||
      style.stripeCount != oldDelegate.style.stripeCount ||
      style.innerTickCount != oldDelegate.style.innerTickCount ||
      style.innerDotsPerTick != oldDelegate.style.innerDotsPerTick ||
      trackColor != oldDelegate.trackColor ||
      arcColor != oldDelegate.arcColor ||
      stripeColor != oldDelegate.stripeColor ||
      markColor != oldDelegate.markColor ||
      marks != oldDelegate.marks;
}
