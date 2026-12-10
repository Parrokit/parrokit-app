// 홈 '오늘' 한 줄(5차). 목표가 무엇을 세는지 적는다.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/home/dashboard/presentation/widgets/today_start_bar.dart';

Widget _app({
  required int completed,
  required int goal,
  VoidCallback? onEditGoal,
  double? width,
}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: TodayStartBar(
              completed: completed,
              goal: goal,
              onStart: () {},
              onEditGoal: onEditGoal,
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('목표를 못 채웠으면 무엇을 세는지 적는다', (tester) async {
    await tester.pumpWidget(_app(completed: 2, goal: 5));
    // 옆의 '학습하기'(영상 학습)는 이 수를 올리지 않는다.
    expect(find.text('오늘 목표 · 따라 말하기'), findsOneWidget);
    // 숫자와 단위는 한 Text.rich라 합쳐진 글로 본다.
    expect(find.text('2 / 5번', findRichText: true), findsOneWidget);
  });

  testWidgets('다 채우면 완료라고만 적는다', (tester) async {
    await tester.pumpWidget(_app(completed: 5, goal: 5));
    expect(find.text('오늘 목표 완료'), findsOneWidget);
  });

  testWidgets('목표가 0이어도 나누기로 깨지지 않는다', (tester) async {
    await tester.pumpWidget(_app(completed: 0, goal: 0));
    expect(find.text('0 / 1번', findRichText: true), findsOneWidget);
  });

  testWidgets('목표 바꾸기를 누르면 알려 준다', (tester) async {
    // 새 홈으로 옮기면서 목표를 바꾸는 길이 끊겨 5에 묶여 있었다(5차).
    var taps = 0;
    await tester.pumpWidget(
        _app(completed: 2, goal: 5, onEditGoal: () => taps++));
    await tester.tap(find.byKey(const ValueKey('edit-daily-goal')));
    expect(taps, 1);
  });

  testWidgets('바꿀 길을 주지 않으면 그 버튼은 없다', (tester) async {
    await tester.pumpWidget(_app(completed: 2, goal: 5));
    expect(find.byKey(const ValueKey('edit-daily-goal')), findsNothing);
  });

  // 다시 그린 목표 줄(사용자 요청 2026-12-03). 왼쪽 고리가 진행을 보여 주고,
  // 목표 바꾸기는 알약 단추다. 좁은 화면에서도 수와 바꾸기는 남아야 한다.
  group('다시 그린 모양', () {
    const ring = ValueKey('today-goal-ring');
    const edit = ValueKey('edit-daily-goal');

    // 테스트 기본 글꼴은 글자마다 네모 한 칸이라 실제보다 훨씬 넓다. 자리가
    // 모자란지 보는 테스트라 앱 글꼴을 실어 실제 너비로 잰다.
    setUpAll(() async {
      final loader = FontLoader('IBMPlexSansKR');
      for (final file in Directory('assets/fonts/IBMPlexSansKR')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.ttf'))) {
        loader.addFont(
            file.readAsBytes().then((bytes) => ByteData.view(bytes.buffer)));
      }
      await loader.load();
    });

    testWidgets('고리가 한 만큼 차고, 다 채우면 체크가 된다', (tester) async {
      await tester.pumpWidget(_app(completed: 2, goal: 5, width: 361));
      final half = tester.widget<CircularProgressIndicator>(find.descendant(
          of: find.byKey(ring),
          matching: find.byType(CircularProgressIndicator)));
      expect(half.value, closeTo(0.4, 0.001));
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      await tester.pumpWidget(_app(completed: 9, goal: 5, width: 361));
      final full = tester.widget<CircularProgressIndicator>(find.descendant(
          of: find.byKey(ring),
          matching: find.byType(CircularProgressIndicator)));
      expect(full.value, 1.0, reason: '넘겨도 고리는 한 바퀴까지만');
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('넓으면 목표 바꾸기 글이 보인다', (tester) async {
      await tester
          .pumpWidget(_app(completed: 2, goal: 5, width: 361, onEditGoal: () {}));
      expect(find.text('목표 바꾸기'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('수가 길어 자리가 모자라면 아이콘만 남기고 수는 다 보인다', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(
          completed: 12, goal: 30, width: 361, onEditGoal: () => taps++));
      expect(find.text('12 / 30번', findRichText: true), findsOneWidget);
      expect(find.text('목표 바꾸기'), findsNothing);
      expect(find.bySemanticsLabel('목표 바꾸기'), findsOneWidget);
      await tester.tap(find.byKey(edit));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('아주 좁으면 고리를 빼고도 넘치지 않는다', (tester) async {
      await tester.pumpWidget(_app(
          completed: 100, goal: 100, width: 288, onEditGoal: () {}));
      expect(find.byKey(ring), findsNothing);
      expect(find.text('100 / 100번', findRichText: true), findsOneWidget);
      expect(find.byKey(edit), findsOneWidget);
      expect(find.byKey(const ValueKey('today-start')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '가로로 넘치면 안 된다');
    });

    testWidgets('가로 360쯤에서도 무엇을 세는지 글이 잘리지 않는다', (tester) async {
      await tester
          .pumpWidget(_app(completed: 2, goal: 5, width: 328, onEditGoal: () {}));
      expect(find.byKey(ring), findsOneWidget);
      final label = tester.renderObject<RenderParagraph>(
          find.text('오늘 목표 · 따라 말하기'));
      expect(label.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
