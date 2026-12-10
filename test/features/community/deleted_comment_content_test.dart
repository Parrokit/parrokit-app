// 지운 댓글 자리에 서버에 적는 글은 **한 곳에서 꺼낸다**(정리 잡 반복 99).
//
// 전에는 그 글이 세 곳에 손으로 적혀 있었다. 서버에 쓰는 자리
// (`community_repository_comment.dart`), 지운 직후 목록을 고치는 자리
// (`community_provider_comment.dart`), 가짜 글(`debug_fake_community.dart`).
// 한 곳만 다듬으면 **지운 직후에 보이는 것과 다시 읽은 뒤가 달라진다.**
//
// 실행: flutter test test/features/community/deleted_comment_content_test.dart
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/features/community/shell/data/debug_fake_community.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

void main() {
  // 이미 서버에 쌓여 있는 값이다. 바꾸면 옛 댓글과 어긋난다.
  test('값이 서버에 쌓인 그대로다', () {
    expect(deletedCommentContent, '이 댓글은 삭제된 댓글입니다.');
  });

  test('서버에 쓰는 자리가 그 값을 쓴다', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = CommunityRepository(firestore: firestore);
    final comments =
        firestore.collection('posts').doc('post_1').collection('comments');
    await comments.doc('c1').set({
      'authorId': 'user_1',
      'content': '지울 글',
      'status': 'active',
    });

    await repository.deleteComment('post_1', 'c1');

    final data = (await comments.doc('c1').get()).data()!;
    expect(data['content'], deletedCommentContent);
    // 지우지 않고 status만 바꾼다(규칙이 delete를 막는다).
    expect(data['status'], 'deleted');
  });

  test('가짜 글의 지운 댓글도 그 값을 쓴다', () {
    final deleted = fakeCommunityComments('${fakePostPrefix}board-1')
        .where((c) => c.status == 'deleted');
    expect(deleted, isNotEmpty);
    for (final comment in deleted) {
      expect(comment.content, deletedCommentContent);
    }
  });

  group('손으로 적어 둔 곳이 없다', () {
    // 주석에는 남아 있다(까닭을 적어 둔 자리). 실행되는 줄만 본다.
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 이 셋이 그 글을 다루는 전부다. 하나만 손으로 적어도 어긋난다.
    for (final path in [
      'lib/features/community/shell/data/repositories/community_repository_comment.dart',
      'lib/features/community/shell/presentation/providers/community_provider_comment.dart',
      'lib/features/community/shell/data/debug_fake_community.dart',
    ]) {
      test(path.split('/').last, () {
        final source = code(path);
        expect(source, isNot(contains("'$deletedCommentContent'")),
            reason: '$path가 그 글을 손으로 적어 두고 있다');
        expect(source, contains('deletedCommentContent'), reason: path);
      });
    }

    // 선언한 자리는 당연히 값을 갖는다. 그 자리가 모델 쪽이어야 세 곳이 다
    // 가져다 쓸 수 있다(둘은 part 파일이라 부모의 import를 쓴다).
    test('선언은 Comment 모델 쪽에 한 번만 있다', () {
      expect(code('lib/data/models/comment.dart'),
          contains("const String deletedCommentContent ="));
      final declarations = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file
              .readAsStringSync()
              .contains('const String deletedCommentContent'))
          .map((file) => file.path)
          .toList();
      expect(declarations, ['lib/data/models/comment.dart']);
    });
  });

  // 화면에 보이는 글은 이것이 아니다. 둘을 섞으면 지운 댓글 자리에 서버에
  // 적는 문장이 그대로 뜬다(5차 404에서 질문 화면이 그랬다).
  test('화면에 쓰는 말과 다른 것이다', () {
    expect(deletedCommentContent, isNot('지운 댓글이에요.'));
  });
}
