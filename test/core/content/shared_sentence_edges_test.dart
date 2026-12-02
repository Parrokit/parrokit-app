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
