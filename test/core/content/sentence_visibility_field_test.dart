// 문장의 공개 여부 칸(정리 잡 반복 157).
//
// **보안 규칙이 이 이름과 값으로** 누가 읽을지 가른다. 둘러보기 목록도 이
// 칸으로 걸러야 규칙이 연다. 이름이 어긋나면 공개한 문장이 둘러보기에 안
// 나오고(공개하기가 엉뚱한 칸만 고친다), 목록 조회는 규칙에 막힌다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_cloud_store.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('이름과 값이 서버에 쌓인 글자 그대로다', () {
    expect(SentenceCloudStore.visibilityField, 'visibility');
    expect(SentenceCloudStore.private, 'private');
    expect(SentenceCloudStore.public, 'public');
  });

  test('새 문장은 비공개, 공개하면 둘러보기에 나오고 내리면 빠진다', () async {
    final firestore = FakeFirebaseFirestore();
    final mine = SentenceCloudStore(firestore: firestore);
    final shared = FirestoreSharedSentenceRepository(firestore: firestore);

    await mine.add('me', language: 'en', text: 'Hello there.');
    final doc =
        (await firestore.collection(SentenceCloudStore.collection).get()).docs.single;
    // 규칙이 보는 글자 그대로.
    expect(doc.data()['visibility'], 'private');
    expect(await shared.list(language: 'en', viewerId: 'other'), isEmpty);

    await shared.publish(sentenceId: doc.id, authorName: '나');
    expect((await firestore.collection(SentenceCloudStore.collection).doc(doc.id).get())
        .data()!['visibility'], 'public');
    expect((await shared.list(language: 'en', viewerId: 'other')).map((s) => s.id),
        [doc.id]);
    expect(await mine.publishedIds('me'), {doc.id});
    expect(await shared.isPublished(sentenceId: doc.id), isTrue);

    await shared.unpublish(sentenceId: doc.id);
    expect(await shared.list(language: 'en', viewerId: 'other'), isEmpty);
    expect(await mine.publishedIds('me'), isEmpty);
  });

  test('규칙이 같은 이름과 값으로 가른다', () {
    final rules = File('firestore.rules').readAsStringSync();
    const f = SentenceCloudStore.visibilityField;
    expect(rules, contains("resource.data.$f == '${SentenceCloudStore.public}'"),
        reason: '공개 문장은 누구나 읽는다');
    expect(rules,
        contains("request.resource.data.$f == '${SentenceCloudStore.private}'"),
        reason: '새로 만들 때는 비공개');
  });

  group('손으로 적은 이름이 없다', () {
    test('lib 어디에도', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.path != 'lib/core/content/sentence_cloud_store.dart')
          .where((file) => code(file.path).contains("'visibility'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty, reason: 'SentenceCloudStore.visibilityField를 쓴다');
    });

    test('선언한 파일 안에서도 한 번만 적는다', () {
      // 반복 144: lib 전체 가드는 선언 파일을 빼서 그 안의 손글씨를 못 본다.
      expect(
          "'visibility'"
              .allMatches(code('lib/core/content/sentence_cloud_store.dart'))
              .length,
          1);
    });
  });
}
