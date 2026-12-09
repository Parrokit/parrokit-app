// 로그인한 사람의 '내 문장'을 서버에 두는 곳(5차 359).
//
// 내 문장과 공개 문장은 같은 문서이고 visibility로만 갈린다. 그 규칙이 조용히
// 어긋나면 남의 문장이 보이거나 공개가 풀릴 수 있어 테스트로 묶어 둔다.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/cloud_owner_field.dart';
import 'package:parrokit/core/content/sentence_cloud_store.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SentenceCloudStore store;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    store = SentenceCloudStore(firestore: firestore);
  });

  Future<Map<String, dynamic>> docOf(String id) async =>
      (await firestore.collection('sentences').doc(id).get()).data()!;

  Future<String> firstId(String ownerId) async =>
      (await store.load(ownerId)).first.id;

  test('추가한 문장은 내 것이고 비공개로 시작한다', () async {
    expect(
        await store.add('me',
            language: '영어', text: 'Hello there!', translation: '안녕하세요!'),
        isTrue);

    final saved = (await store.load('me')).single;
    expect(saved.text, 'Hello there!');
    expect(saved.id.startsWith('my-'), isTrue, reason: '앱이 내 문장인지 id로 안다');

    final raw = await docOf(saved.id);
    expect(raw['visibility'], SentenceCloudStore.private);
    expect(raw['ownerId'], 'me');
    expect(raw['authorId'], 'me', reason: '내가 만든 문장은 원작자도 나다');
  });

  test('같은 언어에 같은 문장은 또 넣지 않는다. 다른 언어면 넣는다', () async {
    await store.add('me', language: '영어', text: 'Hello there!');

    expect(await store.add('me', language: '영어', text: '  Hello there!  '),
        isFalse);
    expect(
        await store.add('me', language: '일본어', text: 'Hello there!'), isTrue);
    expect((await store.load('me')).length, 2);
  });

  test('빈 문장은 넣지 않는다', () async {
    expect(await store.add('me', language: '영어', text: '   '), isFalse);
    expect(await store.load('me'), isEmpty);
  });

  test('남의 문장을 저장한 사본은 원작자를 지킨다', () async {
    await store.add('me',
        language: '영어',
        text: 'Where were we?',
        author: '봄배',
        authorId: 'mina',
        sourceSharedId: 'shared-1');

    final raw = await docOf(await firstId('me'));
    expect(raw['ownerId'], 'me');
    expect(raw['authorId'], 'mina');
    expect(raw['authorName'], '봄배');
    expect(raw['sourceSharedId'], 'shared-1');
  });

  test('다른 사람 문장은 내 목록에 오지 않는다', () async {
    await store.add('me', language: '영어', text: '내 것');
    await store.add('other', language: '영어', text: '남의 것');

    expect((await store.load('me')).map((s) => s.text), ['내 것']);
  });

  // 칸이 빠진 옛 문서(정리 잡 반복 845). 위 테스트들은 늘 `add`로 넣어 모든 칸이
  // 차 있어서, 빈 칸의 `?? ''`을 `?? 'x'`로 바꿔도 통과했다 - 그러면 옛 문장마다
  // 뜻·발음·원작자 칸에 엉뚱한 글이 붙고, 'x'라는 문장은 중복이라며 안 들어간다.
  test('칸이 빠진 옛 문서는 빈 글로 읽고, 글 없는 문서를 같은 문장으로 보지 않는다', () async {
    await firestore.collection('sentences').doc('my-old').set({
      ownerIdField: 'me',
      SentenceCloudStore.languageField: '영어',
    });
    await firestore.collection('sentences').doc('my-bare').set({
      ownerIdField: 'me',
    });

    final loaded = {for (final s in await store.load('me')) s.id: s};
    final old = loaded['my-old']!;
    expect(old.language, '영어');
    expect(old.text, '');
    expect(old.translation, '');
    expect(old.pronunciation, '');
    expect(old.topic, '내 문장');
    expect(old.author, '');
    expect(old.authorId, '');
    expect(old.sourceSharedId, '');
    expect(loaded['my-bare']!.language, '');

    // 글 칸이 없는 옛 문서가 있어도 'x'는 새 문장이다.
    expect(await store.add('me', language: '영어', text: 'x'), isTrue);
  });

  test('고치면 글만 바뀌고 공개 여부·좋아요는 그대로다', () async {
    await store.add('me', language: '영어', text: 'Helo', translation: '안녕');
    final id = await firstId('me');
    await firestore.collection('sentences').doc(id).update({
      'visibility': SentenceCloudStore.public,
      'likeCount': 7,
    });

    await store.update(id,
        text: 'Hello',
        language: '영어',
        pronunciation: '헬로',
        translation: '안녕하세요');

    final raw = await docOf(id);
    expect(raw['text'], 'Hello');
    expect(raw['pronunciation'], '헬로');
    expect(raw['translation'], '안녕하세요');
    // 언어도 같이 올린다(6차 반복 71). 규칙은 공개 여부·좋아요·주인만
    // 묶어 두므로 language는 고칠 수 있다.
    expect(raw['language'], '영어');
    expect(raw['visibility'], SentenceCloudStore.public, reason: '공개는 그대로');
    expect(raw['likeCount'], 7);
  });

  test('공개 중인 내 문장 id만 돌려준다', () async {
    await store.add('me', language: '영어', text: '공개할 것');
    await store.add('me', language: '영어', text: '비공개');
    await store.add('other', language: '영어', text: '남의 공개 문장');

    final mine = await store.load('me');
    final openId = mine.firstWhere((s) => s.text == '공개할 것').id;
    await firestore
        .collection('sentences')
        .doc(openId)
        .update({'visibility': SentenceCloudStore.public});
    final othersId = (await store.load('other')).single.id;
    await firestore
        .collection('sentences')
        .doc(othersId)
        .update({'visibility': SentenceCloudStore.public});

    expect(await store.publishedIds('me'), {openId});
  });

  test('지우면 목록에서 사라진다', () async {
    await store.add('me', language: '영어', text: 'Bye');
    await store.remove(await firstId('me'));
    expect(await store.load('me'), isEmpty);
  });

  // 내 문장 목록은 오래된 순이다. 정렬을 거꾸로 뒤집어도 전체 테스트 5080개가
  // 다 통과했다(정리 잡 반복 560). 서버가 돌려주는 차례는 정해져 있지 않아서,
  // 앱이 정렬하지 않으면 내 문장 차례가 열 때마다 바뀔 수 있다.
  test('오래된 순으로 돌려주고 서버 시각이 아직 없는 것은 맨 뒤', () async {
    Future<void> seed(String id, DateTime? at) =>
        firestore.collection('sentences').doc(id).set({
          'ownerId': 'me',
          'language': '영어',
          'text': id,
          if (at != null) 'createdAt': Timestamp.fromDate(at),
        });
    await seed('my-b', DateTime(2026, 12, 2));
    await seed('my-pending', null); // 방금 만들어 서버 시각이 아직 없다
    await seed('my-a', DateTime(2026, 12, 1));
    await seed('my-c', DateTime(2026, 12, 3));

    expect((await store.load('me')).map((s) => s.id),
        ['my-a', 'my-b', 'my-c', 'my-pending']);
  });

  // 서버에 적는 글은 앞뒤 공백을 뗀다. 그 `trim` 일곱 곳을 하나씩 빼도
  // 이 저장소를 부르는 테스트 여덟 파일이 다 통과했다(정리 잡 반복 570).
  // 빠지면 공백 붙은 글이 서버에 남아 둘러보기·같은 문장 찾기가 어긋난다.
  group('적는 글은 앞뒤 공백을 뗀다', () {
    test('넣을 때: 문장·뜻·발음·원작자 이름', () async {
      expect(
          await store.add('me',
              language: '영어',
              text: '  Hello  ',
              translation: ' 안녕 ',
              pronunciation: ' 헬로 ',
              author: ' 앵무 '),
          isTrue);
      final raw = await docOf(await firstId('me'));
      expect([raw['text'], raw['translation'], raw['pronunciation']],
          ['Hello', '안녕', '헬로']);
      expect(raw['authorName'], '앵무');
    });

    test('고칠 때: 문장·뜻·발음', () async {
      await store.add('me', language: '영어', text: 'Hi');
      final id = await firstId('me');
      await store.update(id,
          text: ' Hey ',
          language: '영어',
          pronunciation: ' 헤이 ',
          translation: ' 이봐 ');
      final raw = await docOf(id);
      expect([raw['text'], raw['translation'], raw['pronunciation']],
          ['Hey', '이봐', '헤이']);
    });

    test('같은 문장 찾기는 서버에 공백 붙은 옛 글도 같다고 본다', () async {
      await firestore.collection('sentences').doc('my-old').set({
        'ownerId': 'me',
        'language': '영어',
        'text': ' Hello ',
      });
      expect(await store.add('me', language: '영어', text: 'Hello'), isFalse);
    });
  });
}
