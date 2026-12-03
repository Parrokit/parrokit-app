// 음성 설정의 미끄럼 막대(속도·높낮이·안정성 …)(정리 잡 반복 389).
//
// 손가락 자리를 값으로 바꿔 음성 만들기 설정에 넣는다. 음성 화면이 다섯 군데서
// 쓰는데 화면 테스트가 없었다. 틀리면 막대는 오른쪽 끝인데 값은 절반이거나,
// 막대 밖으로 끌었을 때 범위를 넘는 값이 서버로 간다.
//
// 실행: flutter test test/features/content_studio/tts_slider_preview_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/tts/presentation/widgets/tts_slider_preview.dart';

void main() {
  const width = 300.0;

  Future<List<double>> open(
    WidgetTester tester, {
    double value = 1.0,
    double min = 0.5,
    double max = 2.0,
    Color? activeColor,
    bool listen = true,
  }) async {
    final changed = <double>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: TtsSliderPreview(
              label: '속도',
              valueText: '1.0x',
              value: value,
              min: min,
              max: max,
              activeColor: activeColor,
              onChanged: listen ? changed.add : null,
            ),
          ),
        ),
      ),
    ));
    return changed;
  }

  /// 막대(손이 닿는 줄)의 자리.
  Rect track(WidgetTester tester) =>
      tester.getRect(find.byType(GestureDetector));

  /// 막대의 왼쪽에서 [fraction]만큼 간 자리를 누른다.
  Future<void> tapAt(WidgetTester tester, double fraction) async {
    final rect = track(tester);
    await tester
        .tapAt(Offset(rect.left + rect.width * fraction, rect.center.dy));
  }

  double filled(WidgetTester tester) => tester
      .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
      .widthFactor!;

  double knobLeft(WidgetTester tester) => tester
      .widget<Positioned>(find.descendant(
          of: find.byType(GestureDetector), matching: find.byType(Positioned)))
      .left!;

  testWidgets('이름과 지금 값을 적고, 막대는 값만큼 차 있다', (tester) async {
    // 0.5 ~ 2.0에서 1.0은 3분의 1 자리다.
    await open(tester);

    expect(find.text('속도'), findsOneWidget);
    expect(find.text('1.0x'), findsOneWidget);
    expect(track(tester).width, width);
    expect(filled(tester), closeTo(1 / 3, 1e-9));
    // 손잡이(지름 16)는 그 자리에 가운데를 맞춘다.
    expect(knobLeft(tester), closeTo(width / 3 - 8, 1e-9));
  });

  testWidgets('값이 범위 밖이면 막대는 끝에서 멈춘다', (tester) async {
    await open(tester, value: 9);
    expect(filled(tester), 1.0);

    await open(tester, value: -3);
    expect(filled(tester), 0.0);
  });

  testWidgets('누른 자리가 값이 된다: 왼쪽 끝은 가장 작은 값, 오른쪽 끝은 가장 큰 값', (tester) async {
    final changed = await open(tester);

    await tapAt(tester, 0);
    await tapAt(tester, 0.5);
    await tapAt(tester, 1 - 1e-9);

    expect(changed, hasLength(3));
    expect(changed[0], closeTo(0.5, 1e-6));
    expect(changed[1], closeTo(1.25, 1e-6));
    expect(changed[2], closeTo(2.0, 1e-6));
  });

  testWidgets('끌면 손가락을 따라 값이 바뀌고, 막대 밖으로 나가도 범위를 넘지 않는다', (tester) async {
    final changed = await open(tester);
    final rect = track(tester);

    final gesture = await tester
        .startGesture(Offset(rect.left + rect.width * 0.2, rect.center.dy));
    for (final fraction in [0.4, 0.6, 0.8]) {
      await gesture
          .moveTo(Offset(rect.left + rect.width * fraction, rect.center.dy));
    }
    final inside = List.of(changed);
    // 오른쪽 밖, 그다음 왼쪽 밖으로.
    await gesture.moveTo(Offset(rect.right + 200, rect.center.dy));
    await gesture.moveTo(Offset(rect.left - 200, rect.center.dy));
    await gesture.up();

    // 끌기로 알아챈 뒤부터 손가락 자리가 값이 된다.
    expect(inside, isNotEmpty);
    expect(inside.last, closeTo(0.5 + 1.5 * 0.8, 1e-6));
    expect(inside, orderedEquals(List.of(inside)..sort()),
        reason: '오른쪽으로 끌면 커진다');
    expect(changed[changed.length - 2], 2.0);
    expect(changed.last, 0.5);
    expect(changed.every((v) => v >= 0.5 && v <= 2.0), isTrue);
  });

  testWidgets('범위가 없으면(최대가 최소보다 크지 않으면) 막대는 비고 값은 최소다', (tester) async {
    final changed = await open(tester, value: 1, min: 1, max: 1);

    expect(filled(tester), 0.0);
    await tapAt(tester, 0.7);
    expect(changed, [1.0]);
  });

  testWidgets('듣는 곳이 없으면 눌러도 아무 일이 없다', (tester) async {
    final changed = await open(tester, listen: false);
    await tapAt(tester, 0.5);

    expect(changed, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('찬 부분은 준 색으로, 안 주면 테마의 주 색으로 칠한다', (tester) async {
    Color fillColor() => (tester
            .widget<Container>(find.descendant(
                of: find.byType(FractionallySizedBox),
                matching: find.byType(Container)))
            .decoration! as BoxDecoration)
        .color!;

    await open(tester);
    expect(
        fillColor(),
        Theme.of(tester.element(find.byType(TtsSliderPreview)))
            .colorScheme
            .primary);

    await open(tester, activeColor: Colors.teal);
    expect(fillColor(), Colors.teal);
  });
}
