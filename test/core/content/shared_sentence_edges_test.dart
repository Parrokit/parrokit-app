// 공유 문장: 수 바꾸기(copyWith)·서버 시각 없는 문장 차례·없는 문장 공개(정리 잡 반복 279).
//
// `shared_sentence_repository_test`가 목록·좋아요·한도·차단을 묶었다. 남은 갈래:
// - `copyWith`: 오늘의 문장 카드가 좋아요·가져간 수를 바로 바꿔 보일 때 쓴다. 나머지 칸은 그대로
// - 방금 올려 서버 시각(`createdAt`)이 아직 없는 문장은 **맨 위**, 둘 다 없으면 서로 그대로
// - 없는 문장을 공개하면 던지고 아무것도 안 쓴다(오늘 한도도 안 쓴다)
//
// 실행: flutter test test/core/content/shared_sentence_edges_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';

import '../../support/sentence_seed.dart';

void main() {
  late FakeFirebaseFirestore fs;
  late FirestoreSharedSentenceRepository repo;

  setUp(() {
    fs = FakeFirebaseFirestore();
    repo = FirestoreSharedSentenceRepository(firestore: fs);
  });

  test('copyWith는 수·좋아요만 바꾸고 나머지는 그대로', () {
    final base = SharedSentence(
      id: 's1',
      language: '영어',
      text: 'Hi',
      translation: '안녕',
      pronunciation: '하이',
      topic: '인사',
      authorId: 'a1',
      authorName: '앵무',
      likeCount: 1,
      importCount: 2,
      liked: false,
      createdAt: DateTime(2026, 12, 1),
    );
    final next = base.copyWith(likeCount: 5, liked: true);
    expect([next.likeCount, next.importCount, next.liked], [5, 2, true]);
    expect([
      next.id,
      next.language,
      next.text,
      next.translation,
      next.pronunciation,
      next.topic,
      next.authorId,
      next.authorName
    ], [
      's1',
      '영어',
      'Hi',
      '안녕',
      '하이',
      '인사',
      'a1',
      '앵무'
    ]);
    expect(next.createdAt, DateTime(2026, 12, 1));
    final imported = base.copyWith(importCount: 9);
    expect([imported.likeCount, imported.importCount, imported.liked],
        [1, 9, false]);
  });

  test('서버 시각이 아직 없는 문장은 맨 위', () async {
    await seedSentence(fs, 'old',
        visibility: 'public', createdAt: DateTime(2026, 11, 1));
    await seedSentence(fs, 'new',
        visibility: 'public', createdAt: DateTime(2026, 12, 1));
    await seedSentence(fs, 'pending', visibility: 'public');
    await fs.collection('sentences').doc('pending').update({'createdAt': null});
    final list = await repo.list(language: '영어', viewerId: 'v');
    expect(list.map((s) => s.id), ['pending', 'new', 'old']);
  });

  // 위 테스트는 시각 없는 문장을 **마지막에** 넣어서 정렬이 늘 그것을 오른쪽
  // 자리로만 비교했다. 왼쪽 자리 갈래는 아무도 돌리지 않았고, 거기를 뒤집어도
  // 통과했다(반복 557). 먼저 넣어 왼쪽 자리로도 비교되게 한다.
  test('서버 시각이 없는 문장을 먼저 읽어도 맨 위', () async {
    await seedSentence(fs, 'pending', visibility: 'public');
    await fs.collection('sentences').doc('pending').update({'createdAt': null});
    await seedSentence(fs, 'old',
        visibility: 'public', createdAt: DateTime(2026, 11, 1));
    await seedSentence(fs, 'new',
        visibility: 'public', createdAt: DateTime(2026, 12, 1));
    final list = await repo.list(language: '영어', viewerId: 'v');
    expect(list.map((s) => s.id), ['pending', 'new', 'old']);
  });

  // 공유 문장 탭은 기본 한도(30)로 부른다. 그 자르기를 없애도 이 저장소를
  // 부르는 테스트 열여섯 파일이 다 통과했다(정리 잡 반복 568).
  test('목록은 최신 것부터 한도만큼, 기본은 30개', () async {
    for (var i = 0; i < 32; i++) {
      await seedSentence(fs, 's$i',
          visibility: 'public',
          createdAt: DateTime(2026, 11, 1).add(Duration(hours: i)));
    }
    final all = await repo.list(language: '영어', viewerId: 'v');
    expect(all, hasLength(30));
    expect(all.first.id, 's31');
    expect(all.last.id, 's2', reason: '가장 오래된 둘(s0·s1)이 빠진다');

    final three = await repo.list(language: '영어', viewerId: 'v', limit: 3);
    expect(three.map((s) => s.id), ['s31', 's30', 's29']);
  });

  // 문장이 많아도 같은 규칙이다(정리 잡 반복 810, `==`·`!=` 바꾸기). 위
  // 테스트들은 문장이 셋 이하라 정렬이 한쪽 방향 비교만 해서
  // `left == null && right == null`을 `right != null`로 바꿔도 통과했다.
  // 33개를 넘으면 정렬 방식이 바뀌어 그 비교가 실제로 쓰이고, 뒤집히면 방금
  // 올린 문장이 맨 위로 안 오고 섞인다.
  // 지금 동작: 그 정렬은 같은 값끼리 차례를 지키지 않아서, 시각 없는 문장이
  // 많으면 **그들끼리의 차례는 바뀔 수 있다**(아래 '둘 다 없으면 차례를 안
  // 바꾼다'는 문장이 적을 때만 맞다). 몇 초 뒤 시각이 생기면 풀리는 일이라 둔다.
  test('문장이 많아도 서버 시각이 없는 문장이 모두 맨 위, 나머지는 최신순', () async {
    for (var i = 0; i < 40; i++) {
      final id = 's${i.toString().padLeft(2, '0')}';
      await seedSentence(fs, id,
          visibility: 'public',
          createdAt: DateTime(2026, 11, 1).add(Duration(hours: i)));
      if (i % 10 == 5) {
        await fs.collection('sentences').doc(id).update({'createdAt': null});
      }
    }
    final list = await repo.list(language: '영어', viewerId: 'v', limit: 40);
    final pending = ['s05', 's15', 's25', 's35'];
    expect(list.take(4).map((s) => s.id), unorderedEquals(pending));
    expect(list.skip(4).map((s) => s.id), [
      for (var i = 39; i >= 0; i--)
        if (i % 10 != 5) 's${i.toString().padLeft(2, '0')}'
    ]);
  });

  test('둘 다 서버 시각이 없으면 서로 차례를 안 바꾼다', () async {
    for (final id in ['a', 'b']) {
      await seedSentence(fs, id, visibility: 'public');
      await fs.collection('sentences').doc(id).update({'createdAt': null});
    }
    final list = await repo.list(language: '영어', viewerId: 'v');
    expect(list.map((s) => s.createdAt), [null, null]);
    expect(list.map((s) => s.id), ['a', 'b'], reason: '읽은 차례 그대로');
  });

  test('없는 문장을 공개하면 던지고 한도도 안 쓴다', () async {
    await expectLater(repo.publish(sentenceId: 'none', authorName: '앵무'),
        throwsA(isA<StateError>()));
    expect((await fs.collectionGroup('share_quota').get()).docs, isEmpty);
  });
}
