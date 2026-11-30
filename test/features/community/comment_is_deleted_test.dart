// 지운 댓글인지 묻는 자리를 모델이 갖는다(정리 잡 반복 100).
//
// 전에는 화면 셋(게시판·투표·질문)이 저마다 `status == 'deleted'`를 손으로
// 적고 있었다. **5차 404가 바로 질문 화면만 그 검사를 빠뜨린 것이다** — 지운
// 답변에 이름·시간·메뉴가 그대로 뜨고 서버가 넣어 둔 글이 보였다.
//
// 실행: flutter test test/features/community/comment_is_deleted_test.dart
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

Comment comment({String? status}) => Comment(
      id: 'c1',
      authorId: 'user_1',
      authorNickname: '민',
      content: '글',
      status: status ?? 'active',
    );

void main() {
  // 이미 서버에 쌓여 있는 값이다. 바꾸면 옛 댓글이 안 지워진 것으로 보인다.
  test('값이 서버에 쌓인 그대로다', () {
    expect(deletedCommentStatus, 'deleted');
  });

  test('status가 그 값일 때만 지운 댓글이다', () {
    expect(comment(status: deletedCommentStatus).isDeleted, isTrue);
    expect(comment(status: 'active').isDeleted, isFalse);
    expect(comment().isDeleted, isFalse, reason: '기본값은 살아 있는 댓글이다');
    expect(comment(status: 'Deleted').isDeleted, isFalse,
        reason: '서버가 쓰는 값은 소문자다');
  });

  // 서버에 쓰는 값과 읽어서 판단하는 값이 어긋나면, 지웠는데 안 지워진 것으로
  // 보인다. 한쪽만 고칠 수 없게 묶는다.
  test('지우기가 쓴 것을 isDeleted가 지운 것으로 본다', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = CommunityRepository(firestore: firestore);
    final comments =
        firestore.collection('posts').doc('post_1').collection('comments');
    await comments.doc('c1').set({
      'authorId': 'user_1',
      'authorNickname': '민',
      'content': '지울 글',
      'status': 'active',
    });

    await repository.deleteComment('post_1', 'c1');

    final data = (await comments.doc('c1').get()).data()!;
    expect(Comment.fromJson(data).isDeleted, isTrue);
  });

  group('화면이 손으로 적어 두지 않는다', () {
    // 주석에는 남아 있다(5차 404의 까닭을 적어 둔 자리). 실행되는 줄만 본다.
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 댓글을 그려 주는 화면 셋이다. 하나만 손으로 적어도 또 빠뜨릴 수 있다.
    for (final path in [
      'lib/features/community/board/presentation/widgets/board_comment_item.dart',
      'lib/features/community/vote/presentation/vote_view_screen.dart',
      'lib/features/community/question/presentation/question_view_screen.dart',
    ]) {
      test(path.split('/').last, () {
        final source = code(path);
        expect(source, isNot(contains("status == '$deletedCommentStatus'")),
            reason: '$path가 그 검사를 손으로 적어 두고 있다');
        expect(source, contains('.isDeleted'), reason: path);
      });
    }

    // 상태 쪽도 그 값을 손으로 적지 않는다(정리 잡 반복 101). 화면과 달리
    // 서버에 쓰는 쪽이라 한 묶음으로 옮겼다.
    for (final path in [
      'lib/features/community/shell/data/repositories/community_repository_comment.dart',
      'lib/features/community/shell/presentation/providers/community_provider_comment.dart',
      'lib/features/community/shared/presentation/widgets/comment_options_sheet.dart',
      'lib/features/community/shell/data/debug_fake_community.dart',
    ]) {
      test(path.split('/').last, () {
        final source = code(path);
        expect(source, isNot(contains("'$deletedCommentStatus'")),
            reason: '$path가 그 값을 손으로 적어 두고 있다');
        expect(
            source,
            anyOf(contains('deletedCommentStatus'), contains('.isDeleted')),
            reason: path);
      });
    }

    // 자리를 하나씩 적어 두면 새 자리가 생길 때 놓친다. lib 전체를 본다.
    // `result['deleted']`(R2 응답의 맵 키)처럼 댓글과 무관한 것은 걸리지
    // 않도록 **댓글 status를 쓰는 세 꼴만** 본다.
    test('lib 어디에도 댓글 status를 손으로 적지 않는다', () {
      final handWritten = RegExp(
          "(status == '$deletedCommentStatus'"
          "|status: '$deletedCommentStatus'"
          "|'status': '$deletedCommentStatus')");
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => handWritten.hasMatch(code(file.path)))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('판단은 Comment 모델 쪽에 한 번만 있다', () {
      expect(code('lib/data/models/comment.dart'),
          contains('bool get isDeleted => status == deletedCommentStatus;'));
      final declarations = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) =>
              file.readAsStringSync().contains('bool get isDeleted'))
          .map((file) => file.path)
          .toList();
      expect(declarations, ['lib/data/models/comment.dart']);
    });
  });
}
