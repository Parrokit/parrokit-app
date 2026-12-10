// 공개 문장의 원작자 칸(정리 잡 반복 159).
//
// 남의 공개 문장을 저장한 **사본**은 원작자가 주인과 다르다. **규칙이 이
// 이름으로 가른다** - 공개로 바꾸려면 내가 원작자여야 하고, 원작자는 바꿀 수
// 없다. 앱은 이 칸으로 차단한 사람의 문장을 빼고, 내 문장을 내가 가져가면
// 세지 않는다.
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

  late FakeFirebaseFirestore firestore;
  late SentenceCloudStore mine;
  late FirestoreSharedSentenceRepository shared;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    mine = SentenceCloudStore(firestore: firestore);
    shared = FirestoreSharedSentenceRepository(firestore: firestore);
  });

  /// 규칙이 보는 글자 그대로 심는다(서버 쪽).
  Future<void> seedPublic(String id, {required String author}) => firestore
          .collection(SentenceCloudStore.collection)
          .doc(id)
          .set({
        'ownerId': author,
        'authorId': author,
        'visibility': SentenceCloudStore.public,
        'language': 'en',
        'text': 'Hi from $author.',
        'likeCount': 0,
      });

  test('값은 서버에 쌓인 글자 그대로다', () {
    expect(SentenceCloudStore.authorIdField, 'authorId');
  });

  test('직접 쓴 문장은 주인이 원작자, 사본은 원작자를 그대로 남긴다', () async {
    await mine.add('me', language: 'en', text: 'My own.');
    await mine.add('me', language: 'en', text: 'Copied.', authorId: 'original');

    final docs =
        (await firestore.collection(SentenceCloudStore.collection).get()).docs;
    final byText = {for (final d in docs) d.data()['text']: d.data()};
    expect(byText['My own.']!['authorId'], 'me');
    expect(byText['Copied.']!['authorId'], 'original');
    expect(byText['Copied.']!['ownerId'], 'me');
  });

  test('차단한 사람의 문장은 둘러보기에서 뺀다', () async {
    await seedPublic('a1', author: 'friend');
    await seedPublic('b1', author: 'blocked');
    await firestore.collection('users').doc('me').set({
      'blockedUserIds': ['blocked'],
    });

    final items = await shared.list(language: 'en', viewerId: 'me');

    expect(items.map((s) => s.id), ['a1']);
    expect(items.single.authorId, 'friend');
  });

  test('내 문장을 내가 가져가면 세지 않는다', () async {
    await seedPublic('s1', author: 'me');

    expect(await shared.recordImport(sharedId: 's1', viewerId: 'me'), isFalse);
    expect(await shared.recordImport(sharedId: 's1', viewerId: 'other'), isTrue);
  });

  test('규칙이 같은 이름으로 가른다', () {
    final rules = File('firestore.rules').readAsStringSync();
    const f = SentenceCloudStore.authorIdField;
    expect(rules, contains('request.resource.data.$f == resource.data.$f'),
        reason: '원작자는 바꿀 수 없다');
    expect(rules, contains('resource.data.$f == request.auth.uid'),
        reason: '공개로 바꾸려면 내가 원작자');
  });

  group('손으로 적은 이름이 없다', () {
    // 이 이름은 두 문서가 함께 쓴다 - 글·댓글(`post.dart`)과 문장. 각자 선언하고
    // 나머지는 꺼내 쓴다.
    const declarations = {
      'lib/data/models/post.dart',
      'lib/core/content/sentence_cloud_store.dart',
    };

    test('lib 어디에도', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !declarations.contains(file.path))
          .where((file) => code(file.path).contains("'authorId'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('선언한 파일 안에서도 한 번만 적는다', () {
      for (final path in declarations) {
        expect("'authorId'".allMatches(code(path)).length, 1, reason: path);
      }
    });
  });
}
