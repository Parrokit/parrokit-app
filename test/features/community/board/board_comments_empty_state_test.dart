// 게시판 글에 댓글이 없을 때의 자리(정리 잡 반복 437).
//
// 첫 댓글을 남기라는 말과 '댓글 쓰기' 단추를 둔다. 단추는 아래 입력칸으로
// 손을 보낸다(board_comments_section이 입력칸에 초점을 준다). 테스트 파일이 없었다.
//
// 지금 동작(글 맞추기 - 사용자 몫, 반복 437): 게시판은 '첫 댓글을 남겨 보세요'
// (마침표 없음), 투표는 '첫 댓글을 남겨 보세요.'다.
//
// 실행: flutter test test/features/community/board/board_comments_empty_state_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/community/board/presentation/widgets/board_comments_empty_state.dart';

void main() {
  late int taps;
  setUp(() => taps = 0);

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BoardCommentsEmptyState(onTap: () => taps++),
          ),
        ),
      ));

  testWidgets('첫 댓글을 남기라는 말과 댓글 쓰기 단추', (tester) async {
    await pump(tester);
    expect(find.text('첫 댓글을 남겨 보세요'), findsOneWidget);
    expect(find.text('댓글 쓰기'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(tester.getTopLeft(find.text('첫 댓글을 남겨 보세요')).dy,
        lessThan(tester.getTopLeft(find.text('댓글 쓰기')).dy));
  });

  testWidgets('단추를 누르면 입력칸으로 보내라고 알린다', (tester) async {
    await pump(tester);
    await tester.tap(find.text('댓글 쓰기'));
    expect(taps, 1);
  });
}
