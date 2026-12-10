// 지우기 확인 창이 돌려주는 값(반복 732).
//
// `community_delete_confirm_test`는 이름이 '취소하면 false, 지우기를 누르면
// true'인데 창이 닫히는 것만 보고 돌려준 값은 안 봤다. 그래서
// `confirmed == true`를 `!=`로 바꿔도 통과했다 - 그러면 **취소하거나 바깥을
// 눌러 닫아도 지우고, '지우기'를 누르면 안 지운다.**
//
// 실행: flutter test test/features/community/community_delete_confirm_result_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shared/presentation/community_delete_confirm.dart';

void main() {
  late List<bool> answers;

  setUp(() => answers = []);

  Future<void> open(
      WidgetTester tester, Future<bool> Function(BuildContext) ask) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(await ask(context)),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  testWidgets('댓글: 취소는 false, 지우기는 true', (tester) async {
    await open(tester, confirmDeleteComment);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-comment-confirm-ok')));
    await tester.pumpAndSettle();

    expect(answers, [false, true]);
  });

  testWidgets('글: 바깥을 눌러 닫으면 지우지 않는다', (tester) async {
    await open(tester, (c) => confirmDeletePost(c, kind: '질문'));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('delete-post-confirm')), findsNothing);
    expect(answers, [false]);
  });
}
