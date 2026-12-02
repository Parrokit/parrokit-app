// 투표 저장소: 한 번만 투표하기와 내 투표 기록(정리 잡 반복 275).
//
// `community_repository_vote.dart`(53줄 중 14줄 안 돎)의 막는 길 — 없는 글, 이미 투표함, 항목 없음,
// 잘못된 번호 — 과 투표한 글 목록 읽기가 돌지 않았다. 틀리면 한 사람이 두 번 투표하거나
// 엉뚱한 항목 수가 오른다.
//
// 가짜 Firestore 위의 진짜 `CommunityRepository`로 돈다.
//
// - 투표: 고른 항목 수 +1, 글의 `voters/{나}`와 `users/{나}/voted_posts/{글}`에 고른 번호를 남긴다
// - 이미 투표했거나, 글이 없거나, 항목이 없거나, 번호가 범위 밖이면 아무것도 안 바꾸고 사람 말로 던진다
// - 내 투표: 글 id 10개씩 나눠 묻고, 고른 번호가 없는 기록은 뺀다 / 못 읽으면 빈 것
// - 투표한 글 목록: 문서 id들 / 못 읽으면 빈 목록
//
// 실행: flutter test test/features/community/vote/community_vote_repository_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

class _Broken extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      throw StateError('offline');
}

void main() {
  late FakeFirebaseFirestore fs;
  late CommunityRepository repo;

  setUp(() async {
    fs = FakeFirebaseFirestore();
    repo = CommunityRepository(firestore: fs);
    await fs.collection('posts').doc('v1').set({
      'voteOptions': [
        {'id': 'o0', 'text': '가', 'count': 2},
        {'id': 'o1', 'text': '나'},
      ],
    });
  });

  Future<List<int>> counts() async {
    final data = (await fs.collection('posts').doc('v1').get()).data()!;
    return [
      for (final o in data['voteOptions'] as List)
        (o as Map)['count'] as int? ?? 0
    ];
  }

  Future<void> expectRejected(Future<void> call, String reason) => expectLater(
      call,
      throwsA(predicate(
          (e) => '$e'.contains('투표 처리에 실패했습니다') && '$e'.contains(reason))));

  group('투표', () {
    test('고른 항목 수 +1, 두 곳에 고른 번호를 남긴다', () async {
      await repo.votePost('v1', 'me', 1);
      expect(await counts(), [2, 1]);
      final voter =
          (await fs.collection('posts/v1/voters').doc('me').get()).data()!;
      expect(voter['userId'], 'me');
      final mine =
          (await fs.collection('users/me/voted_posts').doc('v1').get()).data()!;
      expect(mine['postId'], 'v1');
      expect(voter.values, contains(1));
      expect(mine.values, contains(1));
    });

    test('이미 투표했으면 막고 수를 안 바꾼다', () async {
      await repo.votePost('v1', 'me', 0);
      await expectRejected(repo.votePost('v1', 'me', 1), '이미 투표한 게시글입니다');
      expect(await counts(), [3, 0]);
    });

    test('글이 없으면 막는다', () async {
      await expectRejected(repo.votePost('none', 'me', 0), '게시글을 찾을 수 없습니다');
      expect((await fs.collection('users/me/voted_posts').get()).docs, isEmpty);
    });

    test('항목이 없으면 막는다', () async {
      await fs.collection('posts').doc('board').set({'title': 'x'});
      await expectRejected(repo.votePost('board', 'me', 0), '투표 항목이 존재하지 않습니다');
    });

    test('번호가 범위 밖이면 막고 기록을 안 남긴다', () async {
      await expectRejected(repo.votePost('v1', 'me', 2), '유효하지 않은 투표 항목입니다');
      await expectRejected(repo.votePost('v1', 'me', -1), '유효하지 않은 투표 항목입니다');
      expect(await counts(), [2, 0]);
      expect((await fs.collection('posts/v1/voters').get()).docs, isEmpty);
    });
  });

  group('내 투표', () {
    test('10개씩 나눠 묻고, 고른 번호가 없는 기록은 뺀다', () async {
      final mine = fs.collection('users/me/voted_posts');
      final ids = [for (var i = 0; i < 12; i++) 'p$i'];
      for (var i = 0; i < 12; i++) {
        await mine.doc(ids[i]).set({'selectedOption': i % 3});
      }
      await mine.doc('broken').set({'postId': 'broken'});
      final votes = await repo.getMyVotes('me', [...ids, 'broken', 'other']);
      expect(votes, hasLength(12));
      expect(votes['p11'], 2);
      expect(votes.containsKey('broken'), isFalse);
    });

    test('글이 없거나 못 읽으면 빈 것', () async {
      expect(await repo.getMyVotes('me', const []), isEmpty);
      final broken = CommunityRepository(firestore: _Broken());
      expect(await broken.getMyVotes('me', ['p1']), isEmpty);
    });
  });

  test('투표한 글 목록: 문서 id들, 못 읽으면 빈 목록', () async {
    await fs.collection('users/me/voted_posts').doc('a').set({});
    await fs.collection('users/me/voted_posts').doc('b').set({});
    expect(await repo.getVotedPostIds('me'), unorderedEquals(['a', 'b']));
    expect(
        await CommunityRepository(firestore: _Broken()).getVotedPostIds('me'),
        isEmpty);
  });
}
