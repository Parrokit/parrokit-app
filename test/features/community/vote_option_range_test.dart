// 투표 선택지 번호의 범위 끝(정리 잡 반복 611).
//
// 번호가 0보다 작거나 선택지 수 이상이면 '유효하지 않은 투표 항목'으로 막는다.
// `optionIndex >= length`를 `>`로 바꿔도 다 통과했다 - 그러면 딱 선택지 수인
// 번호가 막히지 않고 목록 밖을 건드리다 엉뚱한 오류로 끝난다(무엇이 틀렸는지
// 말해 주지 않는다).
//
// 실행: flutter test test/features/community/vote_option_range_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late CommunityRepository repository;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repository = CommunityRepository(firestore: firestore);
    await firestore.collection('posts').doc('p1').set({
      'postType': 'vote',
      'voteOptions': [
        {'text': 'A', 'count': 0},
        {'text': 'B', 'count': 0},
      ],
    });
  });

  test('번호가 딱 선택지 수면 막고 까닭을 말한다, 아무것도 안 적는다', () async {
    await expectLater(
        repository.votePost('p1', 'u1', 2),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('유효하지 않은 투표 항목'))));
    final voters = await firestore
        .collection('posts')
        .doc('p1')
        .collection('voters')
        .get();
    expect(voters.docs, isEmpty);
  });

  test('마지막 선택지는 된다', () async {
    await repository.votePost('p1', 'u1', 1);
    final post = await firestore.collection('posts').doc('p1').get();
    final options = (post.data()!['voteOptions'] as List).cast<Map>();
    expect(options.map((o) => o['count']), [0, 1]);
  });

  test('첫 선택지(0번)도 된다', () async {
    await repository.votePost('p1', 'u2', 0);
    final post = await firestore.collection('posts').doc('p1').get();
    final options = (post.data()!['voteOptions'] as List).cast<Map>();
    expect(options.map((o) => o['count']), [1, 0]);
  });

  test('음수도 막는다', () async {
    await expectLater(
        repository.votePost('p1', 'u1', -1),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('유효하지 않은 투표 항목'))));
  });
}
