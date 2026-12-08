// 활동 목록: 참여한 투표·쓴 댓글·공감한 댓글의 '더 있음'과 갈래(반복 706).
//
// `==`↔`!=`를 바꿔도 통과한 자리:
// - 세 갈래의 `hasMore = snap.docs.length == limit` — 스크랩·공감한 글은
//   `activity_scraps_paging_test.dart`가 묶었지만 이 셋은 아무도 안 봤다.
//   뒤집으면 꽉 찬 쪽에서 '더 없음', 덜 찬 쪽에서 '더 있음'이 된다
// - 일반 게시판에서 '답글' 갈래는 늘 비고 '댓글' 갈래는 내 댓글을 보인다
//   (`commentedReplyActivity && boardType != question`이면 건너뛰기).
//   뒤집으면 일반 게시판의 내 댓글이 통째로 사라진다
// - 공감한 댓글의 제목은 '좋아요한 댓글', 쓴 댓글은 '댓글 작성'
//
// 실행: flutter test test/features/community/activity/data/repositories/activity_has_more_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/activity/data/repositories/activity_repository_impl.dart';
import 'package:parrokit/features/community/activity/domain/entities/activity_item.dart';
import 'package:parrokit/features/community/activity/domain/entities/activity_page.dart';
import 'package:parrokit/features/community/shell/data/community_collections.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ActivityRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = ActivityRepositoryImpl(firestore: firestore);
  });

  Future<void> post(String id, String type) =>
      firestore.collection('posts').doc(id).set({
        'postType': type,
        'category': 'free',
        'title': 'title $id',
        'content': 'content $id',
        'authorId': 'someone',
        'authorNickname': 'someone',
        'snippet': 's',
        'createdAt': DateTime(2026, 1, 1),
        'likeCount': 0,
        'commentCount': 0,
        'viewCount': 0,
      });

  Future<void> comment(String postId, String id, int day,
          {String author = 'me', String type = 'board'}) =>
      firestore
          .collection('posts')
          .doc(postId)
          .collection(commentsCollection)
          .doc(id)
          .set({
        'authorId': author,
        'authorNickname': 'writer',
        'content': 'comment $id',
        'postType': type,
        'parentId': null,
        'createdAt': DateTime(2026, 6, day),
        'updatedAt': DateTime(2026, 6, day),
        'likeCount': 0,
      });

  CollectionReference mine(String collection) =>
      firestore.collection('users').doc('me').collection(collection);

  Future<ActivityPage> page(String board, String activity, int limit) =>
      repo.getActivities(
          userId: 'me', boardType: board, activityType: activity, limit: limit);

  group('참여한 투표', () {
    setUp(() async {
      for (var day = 1; day <= 3; day++) {
        await post('v$day', 'vote');
        await mine(votedPostsCollection).doc('v$day').set(
            {selectedOptionField: 0, votedAtField: DateTime(2026, 6, day)});
      }
    });

    test('꽉 찬 쪽이면 더 있다고 한다', () async {
      final first = await page('vote', writtenActivity, 2);
      expect(first.items.length, 2);
      expect(first.hasMore, isTrue);
    });

    test('덜 찬 쪽이면 더 없다고 한다', () async {
      final all = await page('vote', writtenActivity, 5);
      expect(all.items.length, 3);
      expect(all.hasMore, isFalse);
    });
  });

  group('쓴 댓글', () {
    setUp(() async {
      await post('b1', 'board');
      for (var day = 1; day <= 3; day++) {
        await comment('b1', 'c$day', day);
      }
    });

    test('일반 게시판의 내 댓글을 최근부터 보이고, 제목은 댓글 작성', () async {
      final all = await page('board', commentedActivity, 5);
      expect([for (final i in all.items) i.id], ['c3', 'c2', 'c1']);
      expect(all.items.first.title, '댓글 작성');
      expect(all.hasMore, isFalse);
    });

    test('꽉 찬 쪽이면 더 있다고 한다', () async {
      final first = await page('board', commentedActivity, 2);
      expect(first.items.length, 2);
      expect(first.hasMore, isTrue);
    });

    test('일반 게시판엔 답글 갈래가 없어 늘 빈다', () async {
      final replies = await page('board', commentedReplyActivity, 5);
      expect(replies.items, isEmpty);
    });
  });

  group('공감한 댓글', () {
    setUp(() async {
      await post('b1', 'board');
      for (var day = 1; day <= 3; day++) {
        await comment('b1', 'c$day', day, author: 'other');
        await mine(commentLikesCollection).doc('b1_c$day').set({
          'postId': 'b1',
          'commentId': 'c$day',
          'createdAt': DateTime(2026, 7, day),
        });
      }
    });

    test('제목은 좋아요한 댓글, 덜 찬 쪽이면 더 없다', () async {
      final all = await page('board', likedCommentActivity, 5);
      expect(all.items.length, 3);
      expect(all.items.first.title, '좋아요한 댓글');
      expect(all.hasMore, isFalse);
    });

    test('꽉 찬 쪽이면 더 있다고 한다', () async {
      final first = await page('board', likedCommentActivity, 2);
      expect(first.items.length, 2);
      expect(first.hasMore, isTrue);
    });
  });
}
