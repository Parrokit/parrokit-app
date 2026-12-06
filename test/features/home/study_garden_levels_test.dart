// 학습 정원 칸의 색 단계와 '목표 완료' - 딱 문턱에서(정리 잡 반복 606).
//
// 그날 목표에 견준 비율이 1 이상이면 4단계, 0.66 이상 3, 0.33 이상 2,
// 그 밑은 1이다. `>=`를 `>`로 바꿔도 정원을 부르는 테스트가 다 통과했다 -
// 그러면 딱 목표를 채운 날이 한 단계 옅게, '목표 완료' 표시 없이 보인다.
//
// 실행: flutter test test/features/home/study_garden_levels_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_calendar.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';
import 'package:parrokit/features/home/dashboard/presentation/widgets/study_garden_preview.dart';

void main() {
  final now = DateTime(2026, 12, 20);
  String key(int day) => PracticeCalendar.dateKey(DateTime(2026, 12, day));

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StudyGardenPreview(
            now: now,
            dailyGoal: 100,
            practiceGoals: const {},
            practiceCounts: {
              key(1): 100, // 딱 목표
              key(2): 99,
              key(3): 66, // 딱 0.66
              key(4): 65,
              key(5): 33, // 딱 0.33
              key(6): 32,
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder cell(int day) => find.byWidgetPredicate(
      (w) => w is Tooltip && (w.message ?? '').startsWith('12월 $day일,'));

  Color? colorOf(WidgetTester tester, int day) => tester
      .widget<Material>(
          find.descendant(of: cell(day), matching: find.byType(Material)).first)
      .color;

  testWidgets('비율이 딱 문턱이면 그 단계 색', (tester) async {
    await pump(tester);
    final garden = HomeTokens.of(tester.element(cell(1))).garden;
    for (final (day, level) in [
      (1, 4),
      (2, 3),
      (3, 3),
      (4, 2),
      (5, 2),
      (6, 1),
    ]) {
      expect(colorOf(tester, day), garden[level], reason: '12월 $day일');
    }
  });

  testWidgets('딱 목표만큼이면 목표 완료로 적고 체크를 단다', (tester) async {
    await pump(tester);
    final done = tester.widget<Tooltip>(cell(1)).message!;
    expect(done, endsWith(', 목표 완료'));
    expect(
        find.descendant(
            of: cell(1), matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget);
    expect(tester.widget<Tooltip>(cell(2)).message, isNot(contains('목표 완료')));
  });
}
