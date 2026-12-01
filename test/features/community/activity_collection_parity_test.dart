// 공감·스크랩의 하위 컬렉션 이름을 **쓰는 쪽·읽는 쪽·규칙**이 같게 쓴다
// (정리 잡 반복 138).
//
// 어긋나면 조용하다.
// - 쓰는 쪽과 읽는 쪽이 다르면 **활동 목록이 빈다** — 누를 때는 멀쩡히 되고
//   목록만 비어서, 쓰기가 안 된 것처럼 보인다
// - 규칙과 다르면 **permission-denied**로 눌리지도 않는다
//
// 실행: flutter test test/features/community/activity_collection_parity_test.dart
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/community_collections.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/activity/data/repositories/activity_repository_impl.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

void main() {
  // 쓴 자리에서 그대로 읽히는지 **실제로** 해 본다. 이름이 어긋나면 여기서
  // 먼저 깨진다(가짜 Firestore라 규칙은 보지 않는다).
  group('쓴 것을 읽는다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    Future<void> seedPost() =>
        firestore.collection('posts').doc('p1').set({'likeCount': 0, 'scrapCount': 0});

    test('공감을 누르면 활동 목록이 읽는 자리에 담긴다', () async {
      await seedPost();
      await repository.toggleLike('p1', 'u1', true);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(likesCollection)
          .get();
      expect(written.docs.map((d) => d.id), ['p1']);
      // 활동 목록이 **이 칸으로 줄을 세운다**(`orderBy('createdAt')`).
      // Firestore의 줄 세우기는 그 칸이 없는 문서를 건너뛴다 - 빠지면 그
      // 줄이 조용히 사라진다(반복 140의 `votedAt`과 같은 꼴, 정리 잡 반복 163).
      expect(written.docs.single.data().containsKey('createdAt'), isTrue);
    });

    test('스크랩도 같은 자리에 담긴다', () async {
      await seedPost();
      await repository.toggleScrap('p1', 'u1', true);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(scrapsCollection)
          .get();
      expect(written.docs.map((d) => d.id), ['p1']);
      // 활동 목록이 **이 칸으로 줄을 세운다**(`orderBy('createdAt')`).
      // Firestore의 줄 세우기는 그 칸이 없는 문서를 건너뛴다 - 빠지면 그
      // 줄이 조용히 사라진다(반복 140의 `votedAt`과 같은 꼴, 정리 잡 반복 163).
      expect(written.docs.single.data().containsKey('createdAt'), isTrue);
    });
  });

  // 위 셋은 **쓴 자리**를 본다. 여기서는 한 바퀴 돈다 - 공감을 누르고, 활동
  // 목록(`orderBy('createdAt')`)에서 그 글이 실제로 나오는지(정리 잡 반복 163).
  //
  // **한계**: `fake_cloud_firestore`의 줄 세우기는 그 칸이 없는 문서를 **안
  // 건너뛴다**(진짜 Firestore는 건너뛴다). 그래서 줄 칸이 빠진 것은 이 검사가
  // 아니라 위 '쓴 자리' 검사가 잡는다. 이 검사는 이름·글 찾기·종류 거르기가
  // 한 줄로 이어지는지를 묶는다.
  test('공감한 글이 활동 목록에 실제로 나온다', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('posts').doc('p1').set(Post(
          id: 'p1',
          postType: boardPostType,
          category: '자유',
          title: '제목',
          content: '내용',
          snippet: '내용',
          authorId: 'u2',
          authorNickname: '남',
          createdAt: DateTime(2026, 1, 1),
        ).toJson());

    await CommunityRepository(firestore: firestore).toggleLike('p1', 'u1', true);
    final page = await ActivityRepositoryImpl(firestore: firestore).getActivities(
      userId: 'u1',
      boardType: boardPostType,
      activityType: 'liked',
    );

    expect(page.items.map((item) => item.sourcePostId), ['p1']);
  });

  // 댓글 공감도 같은 꼴이다(정리 잡 반복 139). 쓰는 쪽은 댓글 저장소,
  // 읽는 쪽은 활동 목록이다.
  group('댓글 공감도 쓴 자리에서 읽는다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    test('댓글 공감을 누르면 활동 목록이 읽는 자리에 담긴다', () async {
      // 댓글은 글 문서 아래에 있다.
      await firestore
          .collection('posts')
          .doc('p1')
          .collection(commentsCollection)
          .doc('c1')
          .set({'authorId': 'u2', 'content': '글', 'likeCount': 0});

      await repository.toggleCommentLike('p1', 'c1', 'u1', true);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(commentLikesCollection)
          .get();
      // 칸 이름은 `{postId}_{commentId}`다.
      expect(written.docs.map((d) => d.id), ['p1_c1']);

      // **읽는 쪽은 칸 이름을 쪼개지 않고 담아 둔 두 칸을 본다.** 쓰는 쪽이
      // 그 둘을 안 담으면 활동 목록이 그 줄을 조용히 건너뛴다(`continue`).
      final data = written.docs.single.data();
      expect(data['postId'], 'p1');
      expect(data['commentId'], 'c1');
      // 활동 목록이 **이 칸으로 줄을 세운다**(`orderBy('createdAt')`).
      // Firestore의 줄 세우기는 그 칸이 없는 문서를 건너뛴다 - 빠지면 그
      // 줄이 조용히 사라진다(반복 140의 `votedAt`과 같은 꼴, 정리 잡 반복 163).
      expect(data.containsKey('createdAt'), isTrue);
    });

    // 활동 목록은 공감한 댓글을 보여 주려고 **글 문서 아래**에서 댓글을 다시
    // 읽는다. 그 이름이 어긋나면 목록에 글만 있고 댓글은 비어 보인다.
    test('댓글은 글 문서 아래에서 읽는다', () async {
      await firestore
          .collection('posts')
          .doc('p1')
          .collection(commentsCollection)
          .doc('c1')
          .set({'authorId': 'u2', 'content': '글'});

      final read = await firestore
          .collection('posts')
          .doc('p1')
          .collection(commentsCollection)
          .doc('c1')
          .get();
      expect(read.exists, isTrue);
      expect(read.data()!['content'], '글');
    });
  });

  // 투표 기록도 같은 꼴이다(정리 잡 반복 140). 여기는 **칸 이름 둘**까지
  // 걸려 있다.
  group('투표 기록도 쓴 자리에서 읽는다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    Future<void> seedVote() => firestore.collection('posts').doc('p1').set({
          'voteOptions': [
            {'text': '가', 'count': 0},
            {'text': '나', 'count': 0},
          ],
        });

    test('투표하면 활동 목록이 읽는 자리에 담긴다', () async {
      await seedVote();
      await repository.votePost('p1', 'u1', 1);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(votedPostsCollection)
          .get();
      expect(written.docs.map((d) => d.id), ['p1']);

      final data = written.docs.single.data();
      // 활동 목록이 **이 칸으로 줄을 세운다.** 없으면 그 줄이 아예 안 나온다.
      expect(data.containsKey(votedAtField), isTrue);
      // '내 투표 다시 보기'가 이 칸을 읽는다. 없으면 투표한 티가 안 난다.
      expect(data[selectedOptionField], 1);
    });

    test('내 투표 다시 보기가 고른 항목을 읽는다', () async {
      await seedVote();
      await repository.votePost('p1', 'u1', 1);

      final votes = await repository.getMyVotes('u1', ['p1']);
      expect(votes['p1'], 1);
    });
  });

  // 규칙이 그 이름으로 길을 열어 둔다. 앱이 다른 이름을 쓰면 눌리지 않는다.
  test('규칙이 같은 이름으로 길을 열어 둔다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('match /$likesCollection/{postId}'));
    expect(rules, contains('match /$scrapsCollection/{postId}'));
    expect(rules, contains('match /$commentLikesCollection/{commentId}'));
    expect(rules, contains('match /$commentsCollection/{commentId}'));
    expect(rules, contains('match /$votedPostsCollection/{postId}'));
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). 커뮤니티 전체와
    // 활동 쪽을 훑는다.
    test('커뮤니티 어디에도 그 이름을 손으로 적지 않는다', () {
      final offenders = <String>[];
      for (final entity in Directory('lib/features/community')
          .listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        // 이름을 **담은** 자리는 뺀다.
        if (entity.path ==
            'lib/features/community/shell/data/community_collections.dart') {
          continue;
        }
        final source = code(entity.path);
        for (final name in [
          'likes',
          'scraps',
          'comment_likes',
          'comments',
          'voted_posts',
        ]) {
          // `collectionGroup('...')`도 본다(반복 154). 처음엔 `collection('...')`
          // 만 봐서, 활동의 '내가 쓴 댓글'이 손으로 적은 `collectionGroup('comments')`
          // 가 지나갔다 - 글자가 `collectionGroup(`이라 안 걸렸다.
          //
          // `\$name`으로 쓰면 끼워 넣기가 아니라 **글자 그대로** `$name`을
          // 찾는다 - 처음 넓힐 때 그렇게 써서 다섯 이름을 전부 못 잡게 됐었다
          // (변이가 살아남아 알았다).
          if (RegExp("collection(Group)?\\('$name'\\)").hasMatch(source)) {
            offenders.add('${entity.path}: $name');
          }
        }
      }
      expect(offenders, isEmpty);
    });

    // 활동의 '내가 쓴 댓글'은 글마다 따로 있는 `comments`를 **한꺼번에**
    // 묶어 읽는다. 규칙에 묶음 길(`{path=**}`)이 따로 열려 있어야 한다 -
    // 이름이 어긋나면 그 목록만 permission-denied로 빈다(반복 154).
    test('댓글 묶어 읽기가 공용 이름을 쓰고 규칙도 그 이름으로 열려 있다', () {
      final reader = code(
          'lib/features/community/activity/data/repositories/activity_repository_impl.dart');
      expect(reader, contains('collectionGroup(commentsCollection)'));

      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('match /{path=**}/$commentsCollection/{commentId}'));
    });

    test('쓰는 쪽과 읽는 쪽이 공용 이름을 쓴다', () {
      final writer = code(
          'lib/features/community/shell/data/repositories/community_repository_user_action.dart');
      expect(writer, contains('collection(likesCollection)'));
      expect(writer, contains('collection(scrapsCollection)'));

      // 댓글 쪽 쓰는 자리(반복 139).
      final commentWriter = code(
          'lib/features/community/shell/data/repositories/community_repository_comment.dart');
      expect(commentWriter, contains('collection(commentLikesCollection)'));
      expect(commentWriter, contains('collection(commentsCollection)'));

      final reader = code(
          'lib/features/community/activity/data/repositories/activity_repository_impl.dart');
      expect(reader, contains('collection(likesCollection)'));
      expect(reader, contains('collection(scrapsCollection)'));
      expect(reader, contains('collection(commentLikesCollection)'));
      expect(reader, contains('collection(commentsCollection)'));

      // 투표 쪽(반복 140). 칸 이름 둘도 함께 본다.
      final voteWriter = code(
          'lib/features/community/vote/data/repositories/community_repository_vote.dart');
      expect(voteWriter, contains('collection(votedPostsCollection)'));
      expect(voteWriter, contains('votedAtField: FieldValue.serverTimestamp()'));
      expect(voteWriter, contains('selectedOptionField: optionIndex'));

      expect(reader, contains('collection(votedPostsCollection)'));
      expect(reader, contains('orderBy(votedAtField'));
    });

    // 담은 곳이 하나여야 한다. 둘이 되면 또 갈라진다.
    test('이름을 담은 곳이 하나다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) =>
              code(file.path).contains("const String likesCollection ="))
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/features/community/shell/data/community_collections.dart',
      ]);
    });
  });
}
