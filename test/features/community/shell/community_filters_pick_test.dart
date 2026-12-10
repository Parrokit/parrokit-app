// 커뮤니티 거르는 줄에서 고르기(정리 잡 반복 523).
//
// 탭마다 어떤 줄이 뜨는지는 `community_filter_row_test`가 본다. 남은 것은
// 고르기: 게시판 칩·질문 상태·투표 칸을 누르면 그 이름을 알리고, 고른 것이
// 골라져 보인다. 투표 칸은 칸마다 정해진 그림이 있다. 목록에 없는 투표
// 이름이 오면 첫 칸(랜덤)을 고른 것으로 보인다.
//
// 실행: flutter test test/features/community/shell/community_filters_pick_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/widgets/app_segmented_tabs.dart';
import 'package:parrokit/features/community/shell/domain/data/community_filters.dart';
import 'package:parrokit/features/community/shell/presentation/sections/community_shell_filters_section.dart';

void main() {
  late List<String> picked;

  Future<void> pump(WidgetTester tester, CommunityFilterRow row,
      {String board = '전체', String status = '전체', String vote = '랜덤'}) async {
    picked = [];
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: CommunityShellFiltersSection(
          row: row,
          selectedBoardFilter: board,
          selectedQuestionStatus: status,
          selectedQuestionSort: CommunityFilters.questionSort.first,
          selectedVoteFilter: vote,
          onBoardFilterSelected: (v) => picked.add('board $v'),
          onQuestionStatusSelected: (v) => picked.add('status $v'),
          onQuestionSortSelected: (v) => picked.add('sort $v'),
          onVoteFilterSelected: (v) => picked.add('vote $v'),
        ),
      ),
    ));
  }

  int selected(WidgetTester tester) => tester
      .widget<AppSegmentedTabs>(find.byType(AppSegmentedTabs))
      .selectedIndex;

  testWidgets('게시판 칩을 누르면 그 이름을 알리고, 고른 칩만 진하다', (tester) async {
    await pump(tester, CommunityFilterRow.board, board: '꿀팁');
    final cs = AppTheme.light.colorScheme;
    Color? color(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;
    expect(color('꿀팁'), cs.onPrimary);
    expect(color('자유'), cs.onSurface);

    await tester.tap(find.text('자유'));
    expect(picked, ['board 자유']);
  });

  testWidgets('질문 상태 칸을 누르면 그 상태를 알린다', (tester) async {
    await pump(tester, CommunityFilterRow.question, status: '채택 완료');
    expect(selected(tester), 2);
    await tester.tap(find.text('답변 대기'));
    expect(picked, ['status 답변 대기']);
  });

  testWidgets('투표 칸은 고른 것이 골라져 보이고, 누르면 그 이름을 알린다', (tester) async {
    await pump(tester, CommunityFilterRow.vote, vote: '참여함');
    expect(selected(tester), 2);
    await tester.tap(find.text('마감'));
    await tester.tap(find.text('랜덤'));
    expect(picked, ['vote 마감', 'vote 랜덤']);
  });

  testWidgets('투표 칸마다 정해진 그림이 있다', (tester) async {
    await pump(tester, CommunityFilterRow.vote);
    final segments =
        tester.widget<AppSegmentedTabs>(find.byType(AppSegmentedTabs)).segments;
    expect([for (final s in segments) s.label], CommunityFilters.vote);
    expect([
      for (final s in segments) s.icon
    ], [
      Icons.style_rounded,
      Icons.menu,
      Icons.how_to_vote_rounded,
      Icons.timer_off_rounded,
    ]);
  });

  testWidgets('목록에 없는 투표 이름이면 첫 칸을 고른 것으로 보인다', (tester) async {
    await pump(tester, CommunityFilterRow.vote, vote: '없는 이름');
    expect(selected(tester), 0);
  });
}
