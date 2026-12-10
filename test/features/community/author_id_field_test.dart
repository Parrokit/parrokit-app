// 글·댓글을 쓴 사람 칸(정리 잡 반복 158).
//
// **보안 규칙이 이 이름으로 막는다.** 글·댓글을 만들 때
// `request.resource.data.authorId == request.auth.uid`. 앱이 다른 이름으로 쓰면
// 글쓰기 자체가 막힌다. 활동의 '내가 쓴 글·댓글'도 이 칸으로 거른다(그 조회는
// `activity_repository_impl_test`가 글자 그대로 심어 시험한다).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/data/models/post.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('값은 서버에 쌓인 글자 그대로다', () {
    expect(authorIdField, 'authorId');
  });

  test('글과 댓글이 규칙이 보는 글자로 쓴다', () {
    final post = Post(
      id: 'p1',
      postType: boardPostType,
      category: '자유',
      title: '제목',
      content: '내용',
      snippet: '내용',
      authorId: 'u1',
      authorNickname: '나',
      createdAt: DateTime(2026, 1, 1),
    ).toJson();
    expect(post['authorId'], 'u1');
    expect(Post.fromJson({...post, 'id': 'p1'}).authorId, 'u1');

    final comment = Comment(
      id: 'c1',
      postId: 'p1',
      authorId: 'u1',
      authorNickname: '나',
      content: '댓글',
      createdAt: DateTime(2026, 1, 1),
    ).toJson();
    expect(comment['authorId'], 'u1');
    expect(Comment.fromJson({...comment, 'id': 'c1'}).authorId, 'u1');
  });

  test('규칙이 같은 이름으로 막는다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(
        'request.resource.data.$authorIdField == request.auth.uid'
            .allMatches(rules)
            .length,
        greaterThanOrEqualTo(2),
        reason: '글과 댓글을 만들 때');
    expect(rules, contains('resource.data.$authorIdField == request.auth.uid'),
        reason: '고치고 지울 때');
  });

  group('손으로 적은 이름이 없다', () {
    // 공개 문장 문서에도 같은 이름의 칸이 있지만 다른 문서라 여기서는 커뮤니티와
    // 모델만 본다(공개 문장 쪽은 다음 조각).
    test('커뮤니티와 모델 어디에도', () {
      final offenders = [
        for (final root in ['lib/features/community', 'lib/data/models'])
          ...Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .where((file) => file.path != 'lib/data/models/post.dart')
              .where((file) => code(file.path).contains("'authorId'"))
              .map((file) => file.path),
      ];
      expect(offenders, isEmpty, reason: 'authorIdField를 쓴다');
    });

    test('선언한 파일 안에서도 한 번만 적는다', () {
      expect("'authorId'".allMatches(code('lib/data/models/post.dart')).length, 1);
    });
  });
}
