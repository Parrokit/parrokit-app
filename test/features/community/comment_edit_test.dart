// 댓글을 고칠 수 있다(6차 반복 75, 사용자 요청).
//
// 글에는 '수정'이 있는데 댓글 옵션에는 지우기·차단·신고뿐이었다. 오타를
// 바로잡으려면 지우고 다시 써야 했는데, **댓글 지우기는 흔적을 남긴다**
// (status만 'deleted'로 바꾸고 '이 댓글은 삭제된 댓글입니다.'를 넣는다.
// 규칙도 delete를 막는다). 그래서 오타 하나에 그 자리가 영구히 남고
// 좋아요 수도 잃었다.
//
// 규칙(firestore.rules)은 처음부터 글쓴이에게
// ['status', 'content', 'updatedAt']을 열어 주고 있었다. 앱만 안 쓰고 있었다.
//
// 실행: flutter test test/features/community/comment_edit_test.dart
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shared/presentation/comment_edit_dialog.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

Future<String?> openDialog(
  WidgetTester tester, {
  required String content,
  bool reply = false,
}) async {
  String? result;
  var popped = false;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await showCommentEditDialog(context,
                content: content, reply: reply);
            popped = true;
          },
          child: const Text('열기'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
  return popped ? result : null;
}

void main() {
  group('고치는 창', () {
    testWidgets('글을 고치면 고친 글을 돌려준다', (tester) async {
      await openDialog(tester, content: '좋은 글이네오');
      await tester.enterText(
          find.byKey(const ValueKey('comment-edit-input')), '좋은 글이네요');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('comment-edit-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('comment-edit-dialog')), findsNothing);
    });

    testWidgets('바뀐 것이 없으면 막고 까닭을 적는다', (tester) async {
      await openDialog(tester, content: '그대로');
      expect(
          tester
              .widget<FilledButton>(
                  find.byKey(const ValueKey('comment-edit-save')))
              .onPressed,
          isNull);
      expect(find.text('바뀐 것이 없어요.'), findsOneWidget);
    });

    testWidgets('비우면 막고 까닭을 적는다', (tester) async {
      await openDialog(tester, content: '무언가');
      await tester.enterText(
          find.byKey(const ValueKey('comment-edit-input')), '   ');
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<FilledButton>(
                  find.byKey(const ValueKey('comment-edit-save')))
              .onPressed,
          isNull);
      expect(find.text('댓글을 적어야 고칠 수 있어요.'), findsOneWidget);
    });

    testWidgets('답글이면 답글이라고 부른다', (tester) async {
      await openDialog(tester, content: '무언가', reply: true);
      expect(find.text('답글 수정'), findsOneWidget);
      await tester.enterText(
          find.byKey(const ValueKey('comment-edit-input')), '');
      await tester.pumpAndSettle();
      expect(find.text('답글을 적어야 고칠 수 있어요.'), findsOneWidget);
    });
  });

  group('서버에 쓰는 것', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    Future<void> seed() => firestore
        .collection('posts')
        .doc('post_1')
        .collection('comments')
        .doc('c1')
        .set({
          'authorId': 'user_1',
          'content': '좋은 글이네오',
          'status': 'active',
          'likeCount': 3,
          'createdAt': '2026-11-30T00:00:00.000',
          'updatedAt': '2026-11-30T00:00:00.000',
        });

    // 규칙이 열어 준 칸만 건드려야 한다. 다른 칸이 섞이면 서버가 거절한다.
    test('content와 updatedAt만 바꾼다', () async {
      await seed();

      await repository.updateComment('post_1', 'c1', '좋은 글이네요');

      final data = (await firestore
              .collection('posts')
              .doc('post_1')
              .collection('comments')
              .doc('c1')
              .get())
          .data()!;
      expect(data['content'], '좋은 글이네요');
      expect(data['updatedAt'], isNot('2026-11-30T00:00:00.000'));
      // 지우고 다시 쓰면 잃는 것들이다. 고치기는 건드리지 않는다.
      expect(data['likeCount'], 3);
      expect(data['status'], 'active');
      expect(data['createdAt'], '2026-11-30T00:00:00.000');
      expect(data['authorId'], 'user_1');
    });

    // 글에는 editHistory가 있지만 규칙이 댓글에는 그 칸을 열어 주지 않는다.
    // 몰래 끼워 넣으면 서버가 수정을 통째로 거절한다.
    test('editHistory를 쓰지 않는다', () async {
      await seed();
      await repository.updateComment('post_1', 'c1', '고침');
      final data = (await firestore
              .collection('posts')
              .doc('post_1')
              .collection('comments')
              .doc('c1')
              .get())
          .data()!;
      expect(data.containsKey('editHistory'), isFalse);
    });
  });

  group('규칙과 화면', () {
    String source(String path) =>
        File(path).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');

    // 규칙이 허용하는 칸과 앱이 쓰는 칸이 같아야 한다. 규칙을 좁히면 수정이
    // 조용히 permission-denied가 된다.
    test('규칙이 글쓴이의 content 수정을 허용한다', () {
      final rules = source('firestore.rules');
      expect(
          rules,
          contains(
              "isCommentAuthor() && changesOnly(['status', 'content', 'updatedAt'])"));
      // 댓글은 지우지 않고 status만 바꾼다. 그래서 고치기가 필요했다.
      expect(rules, contains('allow delete: if false'));
    });

    // 셋 중 하나만 넣으면 또 갈라진다. 지우기 확인이 게시판에만 있던 것이
    // 5차 399·400이다.
    test('게시판·투표·질문 셋 다 댓글 옵션에 수정을 띄운다', () {
      // **댓글 시트 안만 본다.** 세 파일에는 글(게시글·투표·질문) 쪽
      // '수정'도 들어 있어서, 파일 전체에서 찾으면 댓글 쪽을 지워도
      // 통과한다(이 테스트를 처음 쓸 때 일부러 망가뜨려 보고 알았다).
      final handler = source(
          'lib/features/community/board/presentation/handlers/board_options_handler.dart');
      final commentSheet = handler.substring(
          handler.indexOf('showCommentOptionsSheet('),
          handler.indexOf('showPostOptionsSheet('));
      expect(commentSheet, contains("label: '수정'"));
      expect(commentSheet, contains('onTap: onEdit'));

      for (final path in [
        'lib/features/community/vote/presentation/vote_view_screen.dart',
        'lib/features/community/question/presentation/question_view_screen.dart',
      ]) {
        final screen = source(path);
        final at = screen.indexOf('showCommentEditDialog(');
        expect(at, greaterThan(0), reason: path);
        // 그 창을 여는 단추까지 거꾸로 본다.
        final from = screen.lastIndexOf('CommunityOptionAction(', at);
        expect(screen.substring(from, at), contains("label: '수정'"),
            reason: path);
      }

      for (final path in [
        'lib/features/community/board/presentation/board_view_screen.dart',
        'lib/features/community/vote/presentation/vote_view_screen.dart',
        'lib/features/community/question/presentation/question_view_screen.dart',
      ]) {
        expect(source(path), contains('showCommentEditDialog('), reason: path);
        expect(source(path), contains('provider.updateComment('), reason: path);
      }
    });

    // 지운 댓글을 고치면 '삭제된 댓글입니다' 자리에 글이 되살아난다.
    // 화면 셋이 다 막지만, 한 곳만 잊어도 새므로 provider가 또 막는다.
    test('지운 댓글은 provider가 막는다', () {
      final provider = source(
          'lib/features/community/shell/presentation/providers/community_provider_comment.dart');
      final at = provider.indexOf('Future<bool> updateComment(');
      expect(at, greaterThan(0));
      final body = provider.substring(
          at, provider.indexOf('Future<bool> deleteComment(', at));
      expect(body, contains("status == 'deleted'"));
      expect(body, contains('return false;'));
      // 화면 셋도 옵션 시트를 열기 전에 막는다.
      for (final path in [
        'lib/features/community/board/presentation/board_view_screen.dart',
        'lib/features/community/vote/presentation/vote_view_screen.dart',
        'lib/features/community/question/presentation/question_view_screen.dart',
      ]) {
        expect(source(path), contains("status == 'deleted'"), reason: path);
      }
    });
  });
}
