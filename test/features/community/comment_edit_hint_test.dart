// 댓글 고치는 창의 칸 안내 글(반복 736).
//
// 답글을 고칠 때만 '답글을 남겨 보세요'로 적는다(`kind == '답글'`). `!=`로
// 바꿔도 통과했다 - 있던 `comment_edit_test`는 제목과 비었을 때의 까닭만 봤다.
// 뒤집으면 댓글을 고칠 때 '답글을…', 답글을 고칠 때 '댓글을…'이라 적는다.
//
// 실행: flutter test test/features/community/comment_edit_hint_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shared/presentation/comment_edit_dialog.dart';
import 'package:parrokit/features/community/shared/presentation/comment_input_text.dart';

void main() {
  Future<String?> hintWhenEditing(WidgetTester tester,
      {required bool reply}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showCommentEditDialog(context, content: '글', reply: reply),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    return tester
        .widget<TextField>(find.byKey(const ValueKey('comment-edit-input')))
        .decoration
        ?.hintText;
  }

  testWidgets('댓글을 고칠 땐 댓글 안내', (tester) async {
    expect(await hintWhenEditing(tester, reply: false),
        commentInputHint(replying: false));
  });

  testWidgets('답글을 고칠 땐 답글 안내', (tester) async {
    expect(await hintWhenEditing(tester, reply: true),
        commentInputHint(replying: true));
  });
}
