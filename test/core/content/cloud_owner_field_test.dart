// 서버에 둔 문장·단어 문서의 주인 칸(정리 잡 반복 156).
//
// 이 칸을 **보안 규칙이 이 이름으로** 막고 연다(`resource.data.ownerId ==
// request.auth.uid`). 앱이 다른 이름으로 쓰면 저장이 규칙에 막히고, 다른 이름으로
// 조회하면 규칙이 조회를 거절한다 - 다른 기기에서 내 문장·단어가 통째로 안
// 보인다. 그래서 **서버에 쌓이는 글자**와 **규칙의 글자**를 함께 본다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/cloud_owner_field.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_cloud_store.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';
import 'package:parrokit/core/content/word_cloud_store.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('값은 서버에 쌓인 글자 그대로다', () {
    expect(ownerIdField, 'ownerId');
  });

  group('쓰면 그 칸에 주인이 담긴다', () {
    test('단어', () async {
      final firestore = FakeFirebaseFirestore();
      final cloud = FirestoreWordCloud(firestore: firestore);
      await cloud.add(
          'u1', MyWord(id: 'w', language: 'en', word: 'nuance', meaning: '뜻'));

      final docs =
          (await firestore.collection(FirestoreWordCloud.collection).get()).docs;
      // 규칙이 보는 글자 그대로다.
      expect(docs.single.data()['ownerId'], 'u1');
    });

    test('문장', () async {
      final firestore = FakeFirebaseFirestore();
      final cloud = SentenceCloudStore(firestore: firestore);
      await cloud.add('u1', language: 'en', text: 'Hello there.');

      final docs =
          (await firestore.collection(SentenceCloudStore.collection).get()).docs;
      expect(docs.single.data()['ownerId'], 'u1');
    });
  });

  test('내 것만 불러온다', () async {
    final firestore = FakeFirebaseFirestore();
    final words = FirestoreWordCloud(firestore: firestore);
    await words.add('u1', MyWord(id: 'a', language: 'en', word: 'mine'));
    await words.add('u2', MyWord(id: 'b', language: 'en', word: 'theirs'));
    expect((await words.load('u1')).map((w) => w.word), ['mine']);

    final sentences = SentenceCloudStore(firestore: firestore);
    await sentences.add('u1', language: 'en', text: 'Mine.');
    await sentences.add('u2', language: 'en', text: 'Theirs.');
    expect((await sentences.load('u1')).map((s) => s.text), ['Mine.']);
  });

  // 공개하기는 **문서 주인의** 하루 공유 몫을 깎는다. 남의 공개 문장을 저장한
  // 사본은 원작자(`authorId`)와 주인(`ownerId`)이 다르다 - 원작자 칸을 읽으면
  // 남의 몫을 깎으려다 규칙에 막힌다. 처음엔 둘이 같은 글로만 시험해서 이
  // 차이가 안 보였다(반복 156에서 변이가 살아남아 알았다).
  test('공개하면 원작자가 아니라 주인의 몫을 쓴다', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection(SentenceCloudStore.collection).doc('copy').set({
      'ownerId': 'me',
      'authorId': 'someone-else',
      'visibility': SentenceCloudStore.private,
      'text': 'Hi.',
    });

    await FirestoreSharedSentenceRepository(firestore: firestore)
        .publish(sentenceId: 'copy', authorName: '나');

    final mine = await firestore
        .collection('users')
        .doc('me')
        .collection('share_quota')
        .get();
    final theirs = await firestore
        .collection('users')
        .doc('someone-else')
        .collection('share_quota')
        .get();
    expect(mine.docs.single.data()['count'], 1);
    expect(theirs.docs, isEmpty);
  });

  test('규칙이 같은 이름으로 막고 연다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('request.resource.data.$ownerIdField == request.auth.uid'),
        reason: '만들 때 주인이 나인지');
    expect(rules, contains('resource.data.$ownerIdField == request.auth.uid'),
        reason: '읽기·지우기 때 주인이 나인지');
  });

  group('손으로 적은 이름이 없다', () {
    test('lib 어디에도', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.path != 'lib/core/content/cloud_owner_field.dart')
          .where((file) => code(file.path).contains("'ownerId'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty, reason: 'ownerIdField를 쓴다');
    });

    // 반복 154에서 가드를 고치다 꺼 버린 일이 있다. 찾는 꼴과 code()가 살아
    // 있는지 같이 본다.
    test('위 검사의 꼴이 살아 있다', () {
      expect(code('lib/core/content/cloud_owner_field.dart'),
          contains("'ownerId'"));
    });
  });
}
