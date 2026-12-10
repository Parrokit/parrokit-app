// 학습 캘린더의 달 넘기기와 날짜 칸(정리 잡 반복 659).
//
// 두 조건을 `&&`↔`||`로 바꿔도 테스트가 다 통과했다.
// - '다음 달'은 이번 달(해와 달이 다 같을 때)에만 막는다. `||`면 같은 해의 지난
//   달이나 작년 같은 달에서도 막혀 이번 달로 돌아올 수 없다
// - 그 달에 없는 칸(1일 앞·말일 뒤)은 비운다. `&&`면 앞뒤 달 날짜가 칸에 섞인다
//
// 실행: flutter test test/features/home/study_garden_month_nav_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/home/dashboard/presentation/widgets/study_garden_preview.dart';

void main() {
  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StudyGardenPreview(
            practiceCounts: const {},
            practiceGoals: const {},
            dailyGoal: 5,
            now: DateTime(2026, 11, 17, 9),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  bool nextEnabled(WidgetTester tester) =>
      tester
          .widget<IconButton>(find.ancestor(
              of: find.byTooltip('다음 달'), matching: find.byType(IconButton)))
          .onPressed !=
      null;

  Future<void> previous(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.byTooltip('이전 달'));
      await tester.pumpAndSettle();
    }
  }

  List<String> dayLabels(WidgetTester tester) => [
        for (final s in tester.widgetList<Semantics>(find.byType(Semantics)))
          if (RegExp(r'^\d+월 \d+일').hasMatch(s.properties.label ?? ''))
            s.properties.label!,
      ];

  testWidgets('다음 달은 이번 달에서만 막는다', (tester) async {
    await show(tester);
    expect(find.text('2026년 11월'), findsOneWidget);
    expect(nextEnabled(tester), isFalse);

    await previous(tester, 1);
    expect(find.text('2026년 10월'), findsOneWidget);
    expect(nextEnabled(tester), isTrue, reason: '같은 해 지난 달');

    await previous(tester, 11);
    expect(find.text('2025년 11월'), findsOneWidget);
    expect(nextEnabled(tester), isTrue, reason: '작년 같은 달');
  });

  testWidgets('그 달에 없는 칸은 비우고 그 달 날짜만 그린다', (tester) async {
    await show(tester);
    final labels = dayLabels(tester);
    expect(labels, hasLength(30));
    expect(labels.every((l) => l.startsWith('11월 ')), isTrue,
        reason: labels.where((l) => !l.startsWith('11월 ')).join(', '));
  });

  // 반복 723: 아래 둘은 `==`↔`!=`를 바꿔도 통과했다. 누른 날만 골랐다고
  // 알리고(`date == selected`), 단어 복습이 없는 날 요약에 단어 칸을 붙이지
  // 않는 자리(`selectedWordLabel == null`)다.
  testWidgets('누른 날만 골랐다고 알리고, 복습 없는 날 요약엔 단어 칸이 없다', (tester) async {
    await show(tester);
    String labelOf(int day) =>
        dayLabels(tester).firstWhere((l) => l.startsWith('11월 $day일,'));
    bool selectedOf(int day) => tester
        .widget<Semantics>(find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == labelOf(day)))
        .properties
        .selected!;

    await tester.tap(find.byTooltip(labelOf(10)));
    await tester.pumpAndSettle();

    expect(selectedOf(10), isTrue);
    expect(selectedOf(9), isFalse);
    expect(find.textContaining('11월 10일 · '), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
  });

  // 반복 723: 오늘 칸에만 테두리를 두른다(`date == today`). `!=`로 바꿔도
  // 통과했다. 그러면 오늘만 빼고 모든 날에 테두리가 둘린다.
  testWidgets('고른 날이 없으면 오늘 칸에만 테두리가 있다', (tester) async {
    await show(tester);
    Color borderOf(int day) {
      final label =
          dayLabels(tester).firstWhere((l) => l.startsWith('11월 $day일,'));
      final material = tester.widget<Material>(find
          .descendant(
              of: find.byTooltip(label), matching: find.byType(Material))
          .first);
      return (material.shape! as RoundedRectangleBorder).side.color;
    }

    expect(borderOf(17), isNot(Colors.transparent));
    expect(borderOf(16), Colors.transparent);
  });
}
