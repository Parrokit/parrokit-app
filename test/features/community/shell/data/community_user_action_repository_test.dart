// 글 조회수·추천·스크랩을 Firestore에 쓰는 자리(정리 잡 반복 240).
//
// `community_repository_user_action.dart`는 47줄 중 27줄이 안 돌았다(추천·스크랩 끄기, 조회수,
// 내 추천·스크랩 읽기, 실패). 화면 쪽 되돌리기는 `community_provider_rollback_test.dart`가 묶었다.
//
// 묶는 약속:
// - 조회수 +1
// - 추천·스크랩 켜기는 내 기록 문서를 만들고 글 수 +1, 끄기는 문서를 지우고 -1 — 한 트랜잭션
// - 내 추천·스크랩 여부는 기록 문서가 있는지로, 못 읽으면 둘 다 false
// - 쓰기가 실패하면 무엇을 못 했는지 적어 던진다
//
// 실행: flutter test test/features/community/shell/data/community_user_action_repository_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/community_collections.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

class _Broken extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      throw StateError('unavailable');
}

void main() {
  late FakeFirebaseFirestore firestore;
  late CommunityRepository repo;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repo = CommunityRepository(firestore: firestore);
    await firestore
        .collection('posts')
        .doc('p1')
        .set({'viewCount': 3, 'likeCount': 5, 'scrapCount': 2, 'title': 't'});
  });

  Future<Map<String, dynamic>> post() async =>
      (await firestore.collection('posts').doc('p1').get()).data()!;
  Future<bool> exists(String sub) async => (await firestore
          .collection('users')
          .doc('me')
          .collection(sub)
          .doc('p1')
          .get())
      .exists;

  test('조회수 +1', () async {
    await repo.incrementViewCount('p1');
    await repo.incrementViewCount('p1');
    expect((await post())['viewCount'], 5);
  });

  test('추천 켜면 기록을 만들고 +1, 끄면 지우고 -1', () async {
    await repo.toggleLike('p1', 'me', true);
    expect(await exists(likesCollection), isTrue);
    expect((await post())['likeCount'], 6);
    await repo.toggleLike('p1', 'me', false);
    expect(await exists(likesCollection), isFalse);
    expect((await post())['likeCount'], 5);
  });

  test('스크랩 켜면 기록을 만들고 +1, 끄면 지우고 -1', () async {
    await repo.toggleScrap('p1', 'me', true);
    expect(await exists(scrapsCollection), isTrue);
    expect((await post())['scrapCount'], 3);
    await repo.toggleScrap('p1', 'me', false);
    expect(await exists(scrapsCollection), isFalse);
    expect((await post())['scrapCount'], 2);
  });

  test('내 추천·스크랩 여부는 기록 문서로 읽는다', () async {
    expect(await repo.getUserPostActions('p1', 'me'),
        {'isLiked': false, 'isScrapped': false});
    await repo.toggleLike('p1', 'me', true);
    expect(await repo.getUserPostActions('p1', 'me'),
        {'isLiked': true, 'isScrapped': false});
    await repo.toggleScrap('p1', 'me', true);
    expect(await repo.getUserPostActions('p1', 'me'),
        {'isLiked': true, 'isScrapped': true});
    expect(await repo.getUserPostActions('p1', 'other'),
        {'isLiked': false, 'isScrapped': false},
        reason: '남의 기록은 내 것이 아니다');
  });

  group('저장소가 넘어지면', () {
    setUp(() => repo = CommunityRepository(firestore: _Broken()));

    test('쓰기는 무엇을 못 했는지 적어 던진다', () async {
      await expectLater(repo.incrementViewCount('p1'),
          throwsA(predicate((e) => '$e'.contains('조회수 증가에 실패했습니다'))));
      await expectLater(repo.toggleLike('p1', 'me', true),
          throwsA(predicate((e) => '$e'.contains('추천 처리에 실패했습니다'))));
      await expectLater(repo.toggleScrap('p1', 'me', false),
          throwsA(predicate((e) => '$e'.contains('스크랩 처리에 실패했습니다'))));
    });

    test('읽기는 둘 다 false', () async {
      expect(await repo.getUserPostActions('p1', 'me'),
          {'isLiked': false, 'isScrapped': false});
    });
  });
}
