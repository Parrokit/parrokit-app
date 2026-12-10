// 커뮤니티 거르는 줄을 탭 이름으로 고르기(정리 잡 반복 287).
//
// 거르는 줄(`CommunityShellFiltersSection`)이 탭 번호를 따로 셈하고(게시판 0·질문 1·그 밖 투표), 화면이
// '문장 탭이 가운데 끼었으니 1을 뺀다'로 맞춰 넘겼다. 같은 차례를 두 곳에서 손으로 맞춘 것이다.
// 반복 287에서 `CommunityFilterRow`와 `filterRowForTab`(탭 이름으로 고름)으로 바꿨다 — 동작 같음.
//
// - 탭마다 고르는 줄이 전과 같다(전 계산식과 견준다)
// - 게시판 줄은 칩, 질문 줄은 상태 세그먼트, 투표 줄은 투표 세그먼트
// - 화면이 다시 '1을 뺀다'로 맞추지 않는다
//
// 실행: flutter test test/features/community/shell/community_filter_row_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/community/shell/domain/data/community_filters.dart';
import 'package:parrokit/features/community/shell/presentation/community_shell_screen.dart';
import 'package:parrokit/features/community/shell/presentation/sections/community_shell_filters_section.dart';

/// 바꾸기 전 계산: 화면이 넘기던 번호 → 줄이 고르던 것.
CommunityFilterRow _before(int tab) {
  final index = tab == CommunityShellScreen.boardTab ? 0 : tab - 1;
  if (index == 0) return CommunityFilterRow.board;
  if (index == 1) return CommunityFilterRow.question;
  return CommunityFilterRow.vote;
}

void main() {
  test('탭마다 고르는 줄', () {
    expect(filterRowForTab(CommunityShellScreen.boardTab),
        CommunityFilterRow.board);
    expect(filterRowForTab(CommunityShellScreen.questionTab),
        CommunityFilterRow.question);
    expect(
        filterRowForTab(CommunityShellScreen.voteTab), CommunityFilterRow.vote);
    // 문장 탭은 거르는 줄이 화면 안에 있어 여기 오지 않지만, 전처럼 게시판 줄.
    expect(filterRowForTab(CommunityShellScreen.sentenceTab),
        CommunityFilterRow.board);
  });

  test('네 탭 모두 전 계산과 같다', () {
    for (final tab in [
      CommunityShellScreen.boardTab,
      CommunityShellScreen.sentenceTab,
      CommunityShellScreen.questionTab,
      CommunityShellScreen.voteTab,
    ]) {
      expect(filterRowForTab(tab), _before(tab), reason: 'tab $tab');
    }
  });

  group('줄 모양', () {
    Future<void> pump(WidgetTester tester, CommunityFilterRow row) =>
        tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: CommunityShellFiltersSection(
              row: row,
              selectedBoardFilter: CommunityFilters.board.first,
              selectedQuestionStatus: CommunityFilters.questionStatus.first,
              selectedQuestionSort: CommunityFilters.questionSort.first,
              selectedVoteFilter: CommunityFilters.vote.first,
              onBoardFilterSelected: (_) {},
              onQuestionStatusSelected: (_) {},
              onQuestionSortSelected: (_) {},
              onVoteFilterSelected: (_) {},
            ),
          ),
        ));

    testWidgets('게시판 줄은 게시판 칩', (tester) async {
      await pump(tester, CommunityFilterRow.board);
      expect(find.text('자유'), findsOneWidget);
      expect(find.text('답변 대기'), findsNothing);
      // 반복 741: 펼침 화살표는 '최신' 칩에만 붙는다(`label == '최신'`).
      // 게시판 칩에는 '최신'이 없어 화살표가 하나도 없다.
      expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
    });

    testWidgets('질문 줄은 상태 세그먼트', (tester) async {
      await pump(tester, CommunityFilterRow.question);
      expect(find.text('답변 대기'), findsOneWidget);
      expect(find.text('자유'), findsNothing);
    });

    testWidgets('투표 줄은 투표 세그먼트', (tester) async {
      await pump(tester, CommunityFilterRow.vote);
      expect(find.text('참여함'), findsOneWidget);
      expect(find.text('답변 대기'), findsNothing);
    });
  });

  test("화면이 다시 '1을 뺀다'로 맞추지 않는다", () {
    final code = File(
            'lib/features/community/shell/presentation/community_shell_screen.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(code, isNot(contains('_tabController.index - 1')));
    expect(code, contains('filterRowForTab(_tabController.index)'));
  });
}
