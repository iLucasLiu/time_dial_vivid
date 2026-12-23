import 'package:flutter_test/flutter_test.dart';
import 'package:time_dial_vivid/time_dial_vivid.dart';
import 'package:time_dial_vivid_example/main.dart';
import 'package:time_dial_vivid_example/src/material_compat.dart';

void main() {
  testWidgets('倒计时可开始、暂停及重置', (tester) async {
    await tester.pumpWidget(const TimeDialExampleApp());
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('开始'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('24:58'), findsOneWidget);
    await tester.tap(find.text('暂停'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('24:58'), findsOneWidget);
    expect(find.text('继续'), findsOneWidget);

    await tester.tap(find.text('重置'));
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('开始'), findsOneWidget);
  });

  testWidgets('紧凑布局可切换跨午夜的起止时段', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const TimeDialExampleApp());
    await tester.tap(find.text('起止时段'));
    await tester.pumpAndSettle();

    final dial = tester.widget<CircularTimeDial>(find.byType(CircularTimeDial));
    expect(dial.startSeconds, 22 * Duration.secondsPerHour);
    expect(dial.seconds, 6 * Duration.secondsPerHour + 30 * 60);
    expect(find.text('08:30'), findsOneWidget);
    expect(dial.maxDiameter, lessThan(CircularTimeDial.defaultDiameter));
    expect(tester.takeException(), isNull);
  });

  testWidgets('英文试用显示英文控件并使用苹果绿动作色', (tester) async {
    await tester.pumpWidget(const TimeDialExampleApp(english: true));
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('Time range'));
    await tester.pumpAndSettle();

    final dial = find.byType(CircularTimeDial);
    final context = tester.element(dial);
    expect(Theme.of(context).colorScheme.primary, const Color(0xFFB9EA00));
    expect(
      tester.widget<CircularTimeDial>(dial).startHandleLabel,
      'Start time',
    );
    expect(find.text('08:30'), findsOneWidget);
  });
}
