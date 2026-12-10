// 글이 어느 게시판 것인지 적는 칸(정리 잡 반복 144).
//
// 이 칸 하나가 목록을 가른다. 쓰는 쪽은 글·댓글 모델이고, 읽는 쪽은
// **조회**다 - 게시판 목록(`community_repository_post`)과 활동 목록
// (`activity_repository_impl`)이 `.where(postTypeField, ...)`로 거른다.
//
// 어긋나면 조용하다. Firestore의 `where`는 그 칸이 없는 문서를 **안
// 돌려준다** - 쓰는 쪽 이름이 바뀌면 **목록이 통째로 빈다**. 글은 멀쩡히
// 올라갔는데 어디에도 안 보인다. 거꾸로 읽는 쪽만 어긋나도 같다.
//
// 읽을 때 칸이 없으면 `'board'`로 보므로, **투표·질문이 전부 게시판 글로**
// 보이는 쪽으로도 틀린다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

void main() {
  String read(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .where((line) => !line.trimLeft().startsWith('///'))
      .join('\n');

  group('쓴 자리에서 거른다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    /// 모델이 쓰는 대로 담는다(손으로 적지 않는다 - 모델이 바뀌면 따라간다).
    Future<void> seed(String id, String type) => firestore
        .collection('posts')
        .doc(id)
        .set(Post(
          id: id,
          postType: type,
          category: '자유',
          title: '제목',
          content: '내용',
          snippet: '내용',
          authorId: 'u1',
          authorNickname: '나',
          createdAt: DateTime(2026, 1, 1),
        ).toJson());

    test('투표 글만 골라 온다', () async {
      await seed('p1', 'vote');
      await seed('p2', 'board');

      final votes = await repository.getPosts(postType: 'vote');

      expect(votes.posts.map((p) => p.id), ['p1']);
    });

    test('게시판 글만 골라 온다', () async {
      await seed('p1', 'vote');
      await seed('p2', 'board');

      final board = await repository.getPosts(postType: 'board');

      expect(board.posts.map((p) => p.id), ['p2']);
    });

    test('모델이 그 칸으로 쓰고 그 칸으로 읽는다', () {
      final written = Post(
        id: 'p1',
        postType: 'question',
        category: '자유',
        title: '제목',
        content: '내용',
        snippet: '내용',
        authorId: 'u1',
        authorNickname: '나',
        createdAt: DateTime(2026, 1, 1),
      ).toJson();

      expect(written[postTypeField], 'question');
      expect(Post.fromJson({...written, 'id': 'p1'}).postType, 'question');
    });

    test('칸이 없으면 게시판 글로 본다', () {
      // 기울기를 못 박는다. 반대로 기울면 옛 글이 목록에서 사라진다.
      expect(Post.fromJson(const {'id': 'p1'}).postType, 'board');
      expect(Comment.fromJson(const {'id': 'c1'}).postType, 'board');
    });

    test('댓글도 같은 칸을 쓴다', () {
      final written = Comment(
        id: 'c1',
        postId: 'p1',
        authorId: 'u1',
        authorNickname: '나',
        content: '내용',
        postType: 'vote',
        createdAt: DateTime(2026, 1, 1),
      ).toJson();

      expect(written[postTypeField], 'vote');
      expect(Comment.fromJson({...written, 'id': 'c1'}).postType, 'vote');
    });
  });

  // 반복 122·129·131·133·135·143에서 **목록으로 적은 가드가 여섯 번 놓쳤다.**
  // 그래서 `lib/` 전체를 범위로 본다.
  group('손으로 적은 이름이 없다', () {
    const declaration = 'lib/data/models/post.dart';

    test('칸 이름을 손으로 적지 않는다', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !file.path.endsWith('.g.dart'))
          .where((file) => file.path != declaration)
          .where((file) => read(file.path).contains("'postType'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty, reason: 'postTypeField를 쓴다');
    });

    test('선언한 파일 안에서도 한 번만 적는다', () {
      // 위 가드는 **선언 파일을 뺀다**. 그래서 그 파일 안에서 손으로 적어도
      // 지나갔다(반복 144에서 변이가 살아남아 알았다). 오늘은 값이 같아서
      // 아무 일도 안 나지만, 이름을 바꾸는 날 **그 한 줄만 안 따라온다**.
      final declared = read(declaration);
      expect(RegExp("'postType'").allMatches(declared).length, 1,
          reason: '선언 한 줄 말고는 postTypeField를 쓴다');
    });

    test('거르는 쪽이 공용 값을 쓴다', () {
      for (final path in [
        'lib/features/community/board/data/repositories/community_repository_post.dart',
        'lib/features/community/activity/data/repositories/activity_repository_impl.dart',
      ]) {
        expect(read(path), contains('.where(postTypeField'), reason: path);
      }
    });

    test('알림의 boardType과 섞지 않는다', () {
      // 같은 뜻을 알림 문서만 다른 이름으로 적는다. 공용 값으로 바꾸면
      // 알림 문서를 못 읽는다(서버가 boardType으로 쓴다).
      final notification = read(
          'lib/features/community/notification/data/models/community_notification_model.dart');
      expect(notification, contains("json['boardType']"));
      expect(notification.contains('postTypeField'), isFalse);
    });

    test('공용 값이 서버에 쌓인 글자와 같다', () {
      expect(postTypeField, 'postType');
    });
  });
}
