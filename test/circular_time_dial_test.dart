import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_dial_vivid/src/material_compat.dart';
import 'package:time_dial_vivid/time_dial_vivid.dart';

/// 测试按表盘实际大小生成沿圆周移动的指针坐标。
Offset _point(WidgetTester tester, double degrees) {
  final dial = find.byType(CircularTimeDial);
  final center = tester.getCenter(dial);
  final radius = tester.getSize(dial).width * .42;
  final angle = degrees * math.pi / 180;
  return center + Offset(math.sin(angle), -math.cos(angle)) * radius;
}

Finder _handleCap(IconData icon) => find.ancestor(
  of: find.byIcon(icon),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
  ),
);

void main() {
  testWidgets('手柄跟随未取整的角度，松手吸附，预设切换平滑过渡', (tester) async {
    var seconds = 15;
    late StateSetter refresh;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, update) {
              refresh = update;
              return CircularTimeDial(
                center: Text('$seconds'),
                seconds: seconds,
                revolutionSeconds: 60,
                onChanged: (value) => update(() => seconds = value),
              );
            },
          ),
        ),
      ),
    );
    final handle = _handleCap(Icons.circle_rounded);
    final gesture = await tester.startGesture(_point(tester, 90));
    await gesture.moveTo(_point(tester, 98));
    await tester.pump();
    expect(seconds, 16);
    expect(tester.getCenter(handle), _point(tester, 98));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle), _point(tester, 96));
    refresh(() => seconds = 45);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final center = tester.getCenter(find.byType(CircularTimeDial));
    final position = tester.getCenter(handle) - center;
    expect(position.dy, greaterThan(0));
    expect(position.dx, lessThan(0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle), _point(tester, 270));
  });

  testWidgets('满圈在卡点停住，反拖减小时长，跨过卡点归零', (tester) async {
    var seconds = 50;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, update) => CircularTimeDial(
              seconds: seconds,
              revolutionSeconds: 60,
              center: Text('$seconds'),
              onChanged: (value) => update(() => seconds = value),
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(_point(tester, 300));
    await gesture.moveTo(_point(tester, 364));
    await tester.pump();
    expect(seconds, 60);
    await gesture.moveTo(_point(tester, 352));
    await tester.pump();
    expect(seconds, 58);
    await gesture.moveTo(_point(tester, 380));
    await tester.pump();
    expect(seconds, 0);
    final dial = find.byType(CircularTimeDial);
    final stroke =
        tester.getSize(dial).width *
        tester.widget<CircularTimeDial>(dial).style.strokeRatio;
    final zeroCap = tester.getRect(_handleCap(Icons.circle_rounded));
    expect(zeroCap.width, closeTo(stroke, .01));
    expect(zeroCap.center, _point(tester, 0));
    expect(
      tester.widget<Icon>(find.byIcon(Icons.circle_rounded)).size,
      closeTo(stroke * .79, .01),
    );
    await gesture.moveTo(_point(tester, 392));
    await tester.pump();
    expect(seconds, 2);
    await gesture.up();
  });

  testWidgets('时段首尾相切后能互推，零时长和满圈分别显示', (tester) async {
    var start = 35 * 60;
    var end = 75 * 60;
    var fullRange = false;
    late StateSetter refresh;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, update) {
              refresh = update;
              return CircularTimeDial.range(
                startSeconds: start,
                endSeconds: end,
                fullRange: fullRange,
                onFullRangeChanged: (full) => update(() => fullRange = full),
                center: const SizedBox.shrink(),
                onStartChanged: (seconds) => update(() => start = seconds),
                onEndChanged: (seconds) => update(() => end = seconds),
              );
            },
          ),
        ),
      ),
    );
    final dial = find.byType(CircularTimeDial);
    final startHandle = _handleCap(Icons.hotel_rounded);
    final endHandle = _handleCap(Icons.notifications_rounded);
    final size = tester.getSize(dial);
    final stroke =
        size.width * tester.widget<CircularTimeDial>(dial).style.strokeRatio;
    final dialCenter = tester.getCenter(dial);
    TestRecordingCanvas captureDial() {
      final painter = tester
          .widget<CustomPaint>(
            find.descendant(of: dial, matching: find.byType(CustomPaint)),
          )
          .painter!;
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, size);
      return canvas;
    }

    final canvas = captureDial();
    final arc = canvas.invocations.singleWhere(
      (entry) => entry.invocation.memberName == #drawArc,
    );
    final shortArc = arc.invocation.positionalArguments[4] as Paint;
    expect(shortArc.strokeWidth, closeTo(stroke, .01));
    expect(shortArc.color.a, 1);
    expect(
      (tester.getCenter(startHandle) - dialCenter).distance,
      closeTo(size.width * .42, .01),
    );
    expect(
      (tester.getCenter(endHandle) - dialCenter).distance,
      closeTo(size.width * .42, .01),
    );

    refresh(() => end = start);
    await tester.pump();
    void expectTouchingHandles() {
      expect(
        (tester.getCenter(startHandle) - tester.getCenter(endHandle)).distance,
        closeTo(stroke, .01),
      );
      expect(
        (tester.widget<Container>(startHandle).decoration as BoxDecoration)
            .border,
        isNull,
      );
      expect(
        (tester.widget<Container>(endHandle).decoration as BoxDecoration)
            .border,
        isNull,
      );
    }

    expectTouchingHandles();
    expect(
      captureDial().invocations.any(
        (entry) => entry.invocation.memberName == #drawArc,
      ),
      isTrue,
    );
    final startGesture = await tester.startGesture(
      tester.getCenter(startHandle),
    );
    await startGesture.moveTo(_point(tester, -26));
    await startGesture.up();
    await tester.pump();
    expect(start, isNot(35 * 60));
    expect(end, 35 * 60);

    refresh(() => start = end);
    await tester.pump();
    final endGesture = await tester.startGesture(tester.getCenter(endHandle));
    await endGesture.moveTo(_point(tester, 45));
    await endGesture.up();
    await tester.pump();
    expect(start, 35 * 60);
    expect(end, isNot(35 * 60));

    refresh(() {
      start = 5 * 3600 + 54 * 60;
      end = 6 * 3600 + 30 * 60;
    });
    await tester.pump();
    final startVector = tester.getCenter(startHandle) - dialCenter;
    final angle = math.atan2(startVector.dx, -startVector.dy) * 180 / math.pi;
    final crossing = await tester.startGesture(tester.getCenter(startHandle));
    await crossing.moveTo(_point(tester, angle + 9));
    await tester.pump();
    expect(start, end);
    await crossing.moveTo(_point(tester, angle + 11.25));
    await tester.pump();
    expect(start, 6 * 3600 + 39 * 60);
    expect(end, start);
    expect(fullRange, isFalse);
    expectTouchingHandles();
    await crossing.moveTo(_point(tester, angle + 8.75));
    await tester.pump();
    expect(start, 6 * 3600 + 29 * 60);
    expect(end, 6 * 3600 + 39 * 60);
    await crossing.up();

    refresh(() {
      start = 23 * 3600 + 50 * 60;
      end = 6 * 3600;
    });
    await tester.pump();
    final midnight = await tester.startGesture(tester.getCenter(startHandle));
    await midnight.moveTo(_point(tester, 2.5));
    await midnight.up();
    await tester.pump();
    expect(start, 10 * 60);
    expect(end, 6 * 3600);

    refresh(() {
      start = 3 * 3600 + 41 * 60;
      end = 3 * 3600;
    });
    await tester.pump();
    final endVector = tester.getCenter(endHandle) - dialCenter;
    final endAngle = math.atan2(endVector.dx, -endVector.dy) * 180 / math.pi;
    final fullGesture = await tester.startGesture(tester.getCenter(endHandle));
    await fullGesture.moveTo(_point(tester, endAngle + 10.25));
    await tester.pump();
    expect(start, end);
    expect(fullRange, isTrue);
    expectTouchingHandles();
    void expectFullRangeSeam() {
      final calls = captureDial().invocations.map((entry) => entry.invocation);
      final circles = calls.where(
        (call) =>
            call.memberName == #drawCircle &&
            (call.positionalArguments[2] as Paint).style ==
                PaintingStyle.stroke,
      );
      // 只有底轨是完整的圆，高亮弧接到两个把手的圆心。
      expect(circles, hasLength(1));
      final arc = calls.singleWhere((call) => call.memberName == #drawArc);
      final startAngle = arc.positionalArguments[1] as double;
      final sweep = arc.positionalArguments[2] as double;
      final radius = size.width * .42;
      expect(
        sweep,
        closeTo(2 * math.pi - 2 * math.asin(stroke / (2 * radius)), .001),
      );
      Offset at(double angle) =>
          dialCenter + Offset(math.cos(angle), math.sin(angle)) * radius;
      expect(
        (at(startAngle) - tester.getCenter(startHandle)).distance,
        lessThan(.01),
      );
      expect(
        (at(startAngle + sweep) - tester.getCenter(endHandle)).distance,
        lessThan(.01),
      );
    }

    expectFullRangeSeam();
    await fullGesture.moveTo(_point(tester, endAngle + 12.75));
    await tester.pump();
    expect(start, 3 * 3600 + 51 * 60);
    expect(end, start);
    expect(fullRange, isTrue);
    expectTouchingHandles();
    expectFullRangeSeam();
    await fullGesture.moveTo(_point(tester, endAngle + 11.5));
    await fullGesture.up();
    await tester.pump();
    expect(end, 3 * 3600 + 46 * 60);
    expect(start, 3 * 3600 + 51 * 60);
    expect(fullRange, isFalse);
  });

  testWidgets(
    '独立使用时通过 Flutter 发送默认触感',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      final feedback = <Object?>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          feedback.add(call.arguments);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      var seconds = 900;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: StatefulBuilder(
              builder: (context, update) => CircularTimeDial(
                seconds: seconds,
                revolutionSeconds: 3600,
                center: const SizedBox.shrink(),
                onChanged: (value) => update(() => seconds = value),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(_point(tester, 90));
      await tester.pump(const Duration(milliseconds: 550));
      await gesture.moveTo(_point(tester, 93));
      await gesture.up();
      await tester.pump();

      expect(seconds, 901);
      expect(feedback, [
        'HapticFeedbackType.heavyImpact',
        'HapticFeedbackType.selectionClick',
      ]);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
